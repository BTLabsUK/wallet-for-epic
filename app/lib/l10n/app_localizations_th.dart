// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'BT Wallet';

  @override
  String get commonCancel => 'ยกเลิก';

  @override
  String get commonClose => 'ปิด';

  @override
  String get noticeLevelInfo => 'ข้อมูล';

  @override
  String get noticeLevelSuccess => 'เสร็จแล้ว';

  @override
  String get noticeLevelWarning => 'คำเตือน';

  @override
  String get noticeLevelError => 'ข้อผิดพลาด';

  @override
  String get commonContinue => 'ดำเนินการต่อ';

  @override
  String get commonCopy => 'คัดลอก';

  @override
  String get commonDelete => 'ลบ';

  @override
  String get commonDone => 'เสร็จสิ้น';

  @override
  String get commonError => 'ข้อผิดพลาด';

  @override
  String get commonOk => 'ตกลง';

  @override
  String get commonPaste => 'วาง';

  @override
  String get commonRetry => 'ลองอีกครั้ง';

  @override
  String get commonSave => 'บันทึก';

  @override
  String get commonShare => 'แชร์';

  @override
  String get commonUnknown => 'ไม่ทราบ';

  @override
  String get passwordShow => 'แสดงรหัสผ่าน';

  @override
  String get passwordHide => 'ซ่อนรหัสผ่าน';

  @override
  String get slateCopyTooltip => 'คัดลอกข้อความการชำระเงิน';

  @override
  String get slatePastedTitle => 'การชำระเงินที่วาง';

  @override
  String get slateCopyReply => 'คัดลอกการตอบกลับ';

  @override
  String get biometricPromptTitle => 'ปลดล็อกกระเป๋าเงิน';

  @override
  String get biometricPromptSubtitle => 'ยืนยันด้วยลายนิ้วมือหรือใบหน้า';

  @override
  String get biometricPromptUsePin => 'ใช้ PIN';

  @override
  String get amountEnterExample => 'ใส่จำนวน เช่น 1.5';

  @override
  String amountTooManyDecimals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ทศนิยมได้ไม่เกิน $count ตำแหน่ง',
      zero: 'ใส่ได้เฉพาะจำนวนเต็ม',
    );
    return '$_temp0';
  }

  @override
  String dateWithTime(String date, String time) {
    return '$date, $time';
  }

  @override
  String get dateToday => 'วันนี้';

  @override
  String get dateYesterday => 'เมื่อวาน';

  @override
  String get txMiningReward => 'รางวัลการขุด';

  @override
  String get txRestoredFunds => 'กู้คืนแล้ว';

  @override
  String txSpokenLabelled(String label, String row) {
    return '$label, $row';
  }

  @override
  String get txLabel => 'ป้ายกำกับ';

  @override
  String get txLabelAdd => 'เพิ่มป้ายกำกับ';

  @override
  String get txLabelEdit => 'แก้ไขป้ายกำกับ';

  @override
  String get txLabelHint => 'เพิ่มป้ายกำกับ';

  @override
  String get txLabelAddedNotice => 'เพิ่มป้ายกำกับแล้ว';

  @override
  String get txLabelSavedNotice => 'บันทึกป้ายกำกับแล้ว';

  @override
  String get txLabelRemovedNotice => 'ลบป้ายกำกับแล้ว';

  @override
  String get txEditAdd => 'เพิ่มรายละเอียด';

  @override
  String get txEditEdit => 'แก้ไขรายละเอียด';

  @override
  String get txEditFrom => 'จาก';

  @override
  String get txEditFromHint => 'ที่อยู่';

  @override
  String get txEditFromHelper => 'ยังไม่ได้ตรวจสอบ ไว้เป็นบันทึกเท่านั้น';

  @override
  String get txMethodUnknown => 'ไม่ทราบ';

  @override
  String get txManualTag => 'คุณเพิ่มเอง';

  @override
  String txManualTip(String date) {
    return 'คุณเพิ่มเมื่อ $date ไม่ได้มาจากบล็อกเชน';
  }

  @override
  String get txManualTipNoDate => 'คุณเพิ่มเอง ไม่ได้มาจากบล็อกเชน';

  @override
  String txManualTipFrom(String date) {
    return 'คุณเพิ่มเมื่อ $date ไม่ได้มาจากบล็อกเชน ยังไม่ได้ตรวจสอบ';
  }

  @override
  String get txManualTipFromNoDate =>
      'คุณเพิ่มเอง ไม่ได้มาจากบล็อกเชน ยังไม่ได้ตรวจสอบ';

  @override
  String get txEditAddedNotice => 'เพิ่มรายละเอียดแล้ว';

  @override
  String get txEditSavedNotice => 'บันทึกรายละเอียดแล้ว';

  @override
  String get txEditRemovedNotice => 'ลบรายละเอียดแล้ว';

  @override
  String get histConflictTitle => 'รายละเอียดไม่ตรงกัน';

  @override
  String histConflictLead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'ไฟล์มีรายละเอียดต่างออกไปสำหรับการชำระเงิน $n รายการ รายละเอียดปัจจุบันจะคงไว้ เลือกของไฟล์เพื่อแทนที่',
    );
    return '$_temp0';
  }

  @override
  String get histConflictMine => 'ปัจจุบัน';

  @override
  String get histConflictBackup => 'ไฟล์';

  @override
  String get histConflictKeepAll => 'เก็บของปัจจุบันทั้งหมด';

  @override
  String get histConflictImport => 'นำเข้า';

  @override
  String get histConflictEmpty => 'ว่าง';

  @override
  String histImportedReplaced(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'แทนที่ $n รายละเอียด ที่เหลือคงไว้',
    );
    return '$_temp0';
  }

  @override
  String get txOutgoingPayment => 'การชำระเงินขาออก';

  @override
  String get txIncomingPayment => 'การชำระเงินขาเข้า';

  @override
  String get txStatusWaitingRecipient => 'รอผู้รับ';

  @override
  String get txStatusWaitingSender => 'รอผู้ส่ง';

  @override
  String get txStatusSenderPosted => 'ผู้ส่งแจ้งว่าส่งเข้าเครือข่ายแล้ว';

  @override
  String get txStatusRequesterPosted => 'ผู้ขอแจ้งว่าส่งเข้าเครือข่ายแล้ว';

  @override
  String txStatusConfirming(int count, int target) {
    return 'กำลังยืนยัน $count/$target';
  }

  @override
  String get txStatusCompleted => 'สำเร็จ';

  @override
  String get txStatusCancelled => 'ยกเลิกแล้ว';

  @override
  String get txStatusFromBackup => 'นำเข้าแล้ว';

  @override
  String get txIconCancelled => 'ยกเลิกแล้ว';

  @override
  String get txIconIncoming => 'ขาเข้า';

  @override
  String get txIconOutgoing => 'ขาออก';

  @override
  String get txSpokenHiddenAmount => 'จำนวนที่ซ่อนไว้';

  @override
  String txSpokenMiningReward(String amount) {
    return 'รางวัลการขุด $amount';
  }

  @override
  String txSpokenRestoredFunds(String amount) {
    return 'กู้คืนแล้ว $amount';
  }

  @override
  String txSpokenCancelledSend(String amount) {
    return 'ยกเลิกการส่ง $amount แล้ว';
  }

  @override
  String txSpokenCancelledSendTo(String amount, String who) {
    return 'ยกเลิกการส่ง $amount ถึง $who แล้ว';
  }

  @override
  String txSpokenCancelledReceive(String amount) {
    return 'ยกเลิกการรับ $amount แล้ว';
  }

  @override
  String txSpokenCancelledReceiveFrom(String amount, String who) {
    return 'ยกเลิกการรับ $amount จาก $who แล้ว';
  }

  @override
  String txSpokenSending(String amount) {
    return 'กำลังส่ง $amount';
  }

  @override
  String txSpokenSendingTo(String amount, String who) {
    return 'กำลังส่ง $amount ถึง $who';
  }

  @override
  String txSpokenReceiving(String amount) {
    return 'กำลังรับ $amount';
  }

  @override
  String txSpokenReceivingFrom(String amount, String who) {
    return 'กำลังรับ $amount จาก $who';
  }

  @override
  String txSpokenSent(String amount) {
    return 'ส่ง $amount แล้ว';
  }

  @override
  String txSpokenSentTo(String amount, String who) {
    return 'ส่ง $amount ถึง $who แล้ว';
  }

  @override
  String txSpokenReceived(String amount) {
    return 'ได้รับ $amount';
  }

  @override
  String txSpokenReceivedFrom(String amount, String who) {
    return 'ได้รับ $amount จาก $who';
  }

  @override
  String txSpokenRow(String what, String status, String date) {
    return '$what, $status, $date';
  }

  @override
  String get errorInvalidMnemonic =>
      'วลีกู้คืนไม่ถูกต้อง ตรวจสอบแต่ละคำและลำดับคำ';

  @override
  String get errorWrongPassword => 'รหัสผ่านไม่ถูกต้อง';

  @override
  String get errorWalletAlreadyExists =>
      'มีกระเป๋าเงินสำหรับเครือข่ายนี้อยู่แล้ว';

  @override
  String get errorWalletNotFound => 'ไม่พบกระเป๋าเงินสำหรับเครือข่ายนี้';

  @override
  String get errorNodeUnreachable =>
      'เชื่อมต่อโหนดไม่ได้ ตรวจสอบ URL ของโหนดและการเชื่อมต่ออินเทอร์เน็ต';

  @override
  String get errorNotEnoughFunds =>
      'EPIC ที่ใช้ได้ไม่พอสำหรับจำนวนนี้รวมค่าธรรมเนียม';

  @override
  String get errorInvalidSlate =>
      'ข้อความการชำระเงินนี้ใช้กับขั้นตอนนี้ไม่ได้ ตรวจสอบว่าวางครบทั้งหมด';

  @override
  String get errorInvalidInput => 'ข้อมูลไม่ถูกต้อง';

  @override
  String get errorTransportFailed => 'ติดต่อผู้รับไม่ได้';

  @override
  String get errorTorNotRunning => 'Tor ไม่ได้เชื่อมต่อ';

  @override
  String get errorOnionUnreachable =>
      'ติดต่อกระเป๋าเงินของผู้รับผ่าน Tor ไม่ได้';

  @override
  String get errorChainBusy =>
      'กระเป๋าเงินยังทำงานอยู่บนอีกเครือข่าย รอสักครู่แล้วลองอีกครั้ง หรือปิดแล้วเปิดแอปใหม่';

  @override
  String get errorWalletBusy =>
      'กระเป๋าเงินยังทำงานค้างอยู่ ลองอีกครั้งในอีกสักครู่';

  @override
  String get errorPaymentExpired =>
      'คำตอบของการชำระเงินนี้มาช้าเกินไป การชำระเงินจึงถูกยกเลิก ไม่ได้ส่งสิ่งใด';

  @override
  String get errorIo => 'อ่านหรือเขียนไฟล์กระเป๋าเงินไม่ได้';

  @override
  String get errorOther => 'ข้อผิดพลาดของกระเป๋าเงิน';

  @override
  String get errorScanFailed => 'การสแกนไม่สำเร็จ';

  @override
  String get errorUnexpected => 'เกิดข้อผิดพลาดที่ไม่คาดคิด ลองอีกครั้ง';

  @override
  String get errorHistoryNotOurs =>
      'ไฟล์นี้ไม่ใช่ไฟล์ข้อมูลกระเป๋าเงินจากแอปนี้';

  @override
  String get errorHistoryNewer =>
      'ไฟล์ข้อมูลกระเป๋าเงินนี้สร้างจากแอปเวอร์ชันที่ใหม่กว่า';

  @override
  String get errorHistoryDamaged => 'ไฟล์ข้อมูลกระเป๋าเงินนี้เสียหาย';

  @override
  String get errorHistoryOtherWallet =>
      'ไฟล์นี้เป็นของกระเป๋าเงินอื่น เปิดได้เฉพาะกระเป๋าเงินที่กู้คืนจากวลีกู้คืนเดียวกัน';

  @override
  String get errorHistoryOtherNetwork =>
      'ไฟล์ข้อมูลกระเป๋าเงินนี้มาจากเครือข่ายอื่น';

  @override
  String get autoLockNever => 'ไม่ล็อก';

  @override
  String get autoLockImmediately => 'ทันที';

  @override
  String autoLockAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'หลัง $minutes นาที',
    );
    return '$_temp0';
  }

  @override
  String get scanStarting => 'กำลังเริ่มสแกน';

  @override
  String scanProgress(int percent) {
    return 'กำลังสแกนบล็อกเชน ($percent%)';
  }

  @override
  String get scanComplete => 'สแกนเสร็จแล้ว';

  @override
  String get scanResuming => 'กำลังสแกนต่อ';

  @override
  String get scanResumedNotice =>
      'การสแกนหยุดชั่วคราวขณะที่แอปอยู่เบื้องหลัง และจะสแกนต่อจากจุดที่หยุดไว้';

  @override
  String get languageSetting => 'ภาษา';

  @override
  String get languageSystem => 'ระบบ';

  @override
  String get currencySearchHint => 'ชื่อหรือรหัส';

  @override
  String get currencyPerEpic => '1 EPIC';

  @override
  String get currencyFavourites => 'รายการโปรด';

  @override
  String get currencyPopular => 'ยอดนิยม';

  @override
  String get currencyAll => 'สกุลเงินทั้งหมด';

  @override
  String get currencyCrypto => 'คริปโทเคอร์เรนซี';

  @override
  String get currencyMetals => 'โลหะมีค่า';

  @override
  String currencyFavAdd(String name) {
    return 'เพิ่ม $name ในรายการโปรด';
  }

  @override
  String currencyFavRemove(String name) {
    return 'นำ $name ออกจากรายการโปรด';
  }

  @override
  String get currencyNoRateNow => 'ไม่มีอัตราในขณะนี้';

  @override
  String get currencyNoneFound => 'ไม่พบสกุลเงิน';

  @override
  String get currencyNoneFoundHint => 'ค้นหาด้วยชื่อหรือรหัส';

  @override
  String get currencyChange => 'เปลี่ยนสกุลเงิน';

  @override
  String get currencyChoose => 'เลือกสกุลเงิน';

  @override
  String get currencyFavEdit => 'แก้ไข';

  @override
  String get currencyFavAddRow => 'เพิ่มรายการโปรด';

  @override
  String currencyRowLabel(String name, String code, String price) {
    return '$name, $code, 1 EPIC = $price';
  }

  @override
  String get priceTitle => 'ราคา EPIC';

  @override
  String get priceOpen => 'เปิดราคา EPIC';

  @override
  String priceAsOf(String time) {
    return 'ณ $time';
  }

  @override
  String priceNotUpdatedSince(String time) {
    return 'ไม่ได้อัปเดตตั้งแต่ $time';
  }

  @override
  String priceNoMarketSince(String time) {
    return 'ไม่มีข้อมูลตลาดตั้งแต่ $time';
  }

  @override
  String priceRateFrom(String code, String date) {
    return 'อัตรา $code ของวันที่ $date';
  }

  @override
  String get priceLimitedData => 'ข้อมูลตลาดมีจำกัด';

  @override
  String priceLastFrom(String date) {
    return 'ราคาล่าสุดเมื่อ $date';
  }

  @override
  String get priceNoneNow => 'ไม่มีราคาในขณะนี้';

  @override
  String priceNoRateTitle(String name) {
    return 'ไม่มีอัตราสำหรับ $name';
  }

  @override
  String get priceNoRateText => 'สกุลเงินนี้ไม่มีอัตราแลกเปลี่ยนในขณะนี้';

  @override
  String get priceNoneTitle => 'ยังไม่มีราคา';

  @override
  String get priceNoneText => 'ราคาจะโหลดเมื่อกระเป๋าเงินออนไลน์';

  @override
  String get priceSeg1d => '1D';

  @override
  String get priceSeg7d => '7D';

  @override
  String get priceSeg30d => '30D';

  @override
  String get priceSeg1y => '1Y';

  @override
  String get priceSegAll => 'ทั้งหมด';

  @override
  String get priceRange24h => '24 ชั่วโมง';

  @override
  String get priceRange7d => '7 วัน';

  @override
  String get priceRange30d => '30 วัน';

  @override
  String get priceRange1y => '1 ปี';

  @override
  String get priceRangeAll => 'ทั้งหมด';

  @override
  String priceChangeUp(String pct, String range) {
    return 'เพิ่มขึ้น $pct, $range';
  }

  @override
  String priceChangeDown(String pct, String range) {
    return 'ลดลง $pct, $range';
  }

  @override
  String get priceBalanceValue => 'มูลค่ายอดคงเหลือ';

  @override
  String get priceHigh => 'สูงสุด';

  @override
  String get priceLow => 'ต่ำสุด';

  @override
  String get priceVolume24h => 'ปริมาณซื้อขาย 24 ชั่วโมง';

  @override
  String get priceMarkets => 'ตลาด';

  @override
  String get priceChartLoading => 'กำลังโหลดกราฟ';

  @override
  String get priceChartNone => 'โหลดกราฟไม่ได้';

  @override
  String get priceChartFew => 'ข้อมูลไม่พอสำหรับช่วงนี้';

  @override
  String priceChartLabel(String range, String low, String high, String now) {
    return 'กราฟราคา $range ต่ำสุด $low สูงสุด $high ตอนนี้ $now';
  }

  @override
  String get priceTryAgain => 'ลองอีกครั้ง';

  @override
  String get pricesInfoTitle => 'ราคา';

  @override
  String get pricesInfoBody =>
      'BT Labs รวบรวมราคาจากตลาดแลกเปลี่ยนและธนาคารกลาง แล้วลงนามกำกับ กระเป๋าเงินตรวจลายเซ็นและแสดงเวลาของราคาที่มีอยู่ ราคาเก่าจะยังแสดงจนกว่าจะได้ราคาที่ใหม่กว่า\n\nกระเป๋าเงินดาวน์โหลดรายการเดียวสำหรับทุกสกุลเงิน เซิร์ฟเวอร์จึงไม่รู้ว่าเลือกสกุลเงินใด กราฟจะขอประวัติของสกุลเงินที่เลือก';

  @override
  String get currencyShowPricesOff => '“แสดงราคา” ปิดอยู่';

  @override
  String txDetailsWaitingTooLong(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'รอมา $days วันแล้ว เซิร์ฟเวอร์ Epicbox ลบการชำระเงินหลัง 7 วัน รายการนี้จึงสำเร็จไม่ได้แล้ว ยกเลิกเพื่อปลดล็อกเหรียญ แล้วส่งอีกครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get txDetailsWaitingEpicbox =>
      'ส่งผ่าน Epicbox แล้ว จะสำเร็จเมื่อกระเป๋าเงินของผู้รับออนไลน์ จำนวนนี้จะถูกล็อกจนถึงตอนนั้นหรือจนกว่าจะยกเลิก';

  @override
  String get txDetailsUnanswered =>
      'ไม่มีคำตอบมา 1 วันแล้ว กระเป๋าเงินของผู้รับอาจออฟไลน์หรืออาจปฏิเสธการชำระเงิน รายการจะยังสำเร็จได้หากกระเป๋าเงินตอบ ยกเลิกเพื่อปลดล็อกเหรียญ';

  @override
  String get txDetailsWaitingRecipient =>
      'รอไฟล์ตอบกลับของผู้รับ จำนวนนี้จะถูกล็อกจนถึงตอนนั้นหรือจนกว่าจะยกเลิก';

  @override
  String get txDetailsWaitingSender => 'รอให้ผู้ส่งส่งรายการเข้าเครือข่าย';

  @override
  String get txDetailsSenderPosted =>
      'ผู้ส่งแจ้งว่าส่งการชำระเงินนี้เข้าเครือข่ายแล้ว รายการจะสำเร็จเมื่อเครือข่ายยืนยัน';

  @override
  String get txDetailsPublished => 'ส่งเข้าเครือข่ายแล้ว รอการยืนยันครั้งแรก';

  @override
  String get txDetailsPosting => 'กำลังส่งเข้าเครือข่าย โหนดยังไม่ตอบ';

  @override
  String get txDetailsWaitingConfirmation => 'รอเครือข่ายยืนยัน';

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
      other: '$target ครั้ง',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes นาที',
    );
    return 'อยู่ในบล็อก $height ยืนยันแล้ว $count จาก $_temp0 เป็นที่สิ้นสุดในอีกประมาณ $_temp1';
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
      other: '$target ครั้ง',
    );
    String _temp1 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours ชั่วโมง',
    );
    return 'อยู่ในบล็อก $height ยืนยันแล้ว $count จาก $_temp0 เป็นที่สิ้นสุดในอีกประมาณ $_temp1';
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
      other: '$target ครั้ง',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days วัน',
    );
    return 'อยู่ในบล็อก $height ยืนยันแล้ว $count จาก $_temp0 เป็นที่สิ้นสุดในอีกประมาณ $_temp1';
  }

  @override
  String get txDetailsCompleted => 'สำเร็จ';

  @override
  String txDetailsCompletedInBlock(String height) {
    return 'สำเร็จในบล็อก $height';
  }

  @override
  String get txDetailsCancelledReleased =>
      'เครือข่ายไม่รับรายการนี้ เหรียญจึงถูกปลดล็อกแล้ว ตรวจสอบว่าผู้รับไม่ได้รับรายการนี้ก่อนส่งอีกครั้ง';

  @override
  String get txDetailsCancelledRecovered =>
      'กู้คืนเหรียญของรายการนี้เข้ากระเป๋าเงินนี้แล้ว รายการนี้สำเร็จไม่ได้อีก';

  @override
  String get txDetailsRecoverCoins => 'กู้คืนเหรียญ';

  @override
  String txDetailsRecoverFee(String fee) {
    return 'ค่าธรรมเนียมเครือข่าย: $fee';
  }

  @override
  String get txDetailsRecoverTitle => 'กู้คืนเหรียญไหม?';

  @override
  String get txDetailsRecoverBody =>
      'ส่งเหรียญของการชำระเงินนี้กลับเข้ากระเป๋าเงินนี้ การชำระเงินอาจยังสำเร็จก่อน หากสำเร็จจะแสดงว่าชำระแล้ว';

  @override
  String get txDetailsRecoverStarted =>
      'กำลังกู้คืนเหรียญ การชำระเงินจะถูกยกเลิกเมื่อเครือข่ายยืนยัน';

  @override
  String get txDetailsRecoveryWaiting => 'กำลังกู้คืนเหรียญ รอเครือข่าย';

  @override
  String txDetailsRecoveryConfirming(int count, int needed) {
    return 'กำลังกู้คืนเหรียญ: ยืนยันแล้ว $count จาก $needed ครั้ง';
  }

  @override
  String get txDetailsRecoveryFailed =>
      'ไม่ได้กู้คืนเหรียญ การชำระเงินยังคงเดิม';

  @override
  String get txDetailsCancelledNotOnChain =>
      'รายการไม่ถึงเครือข่ายทันเวลาและถูกยกเลิกแล้ว ตรวจสอบว่าผู้รับไม่ได้รับรายการนี้ก่อนส่งอีกครั้ง';

  @override
  String get txDetailsCancelledUnanswered =>
      'เหรียญกลับเข้ายอดคงเหลือแล้ว ผู้รับไม่ตอบภายในเวลาที่กำหนด';

  @override
  String get txDetailsCancelledLateAnswer =>
      'เหรียญกลับเข้ายอดคงเหลือแล้ว ผู้รับตอบหลังครบกำหนดเวลา';

  @override
  String get txDetailsCancelledRefused =>
      'เหรียญกลับเข้ายอดคงเหลือแล้ว เครือข่ายไม่รับการชำระเงินก่อนหมดอายุ';

  @override
  String get txDetailsReorgReopened =>
      'กำลังยืนยันอีกครั้ง: บล็อกล่าสุดถูกแทนที่';

  @override
  String get txDetailsReorgRecent =>
      'ยังอยู่ระหว่างทาง เครือข่ายแทนที่บล็อกล่าสุด';

  @override
  String get txDetailsCancelledReorged =>
      'ไม่ได้ส่ง: เครือข่ายแทนที่บล็อกล่าสุด และเหรียญของการชำระเงินนี้ไม่กลับมา ยอดคงเหลือของคุณได้รับการแก้ไขแล้ว';

  @override
  String get txDetailsDelivery => 'การนำส่ง';

  @override
  String get txDeliveryWaiting => 'รอส่ง';

  @override
  String get txDeliveryUncertain => 'ส่งแล้ว อาจยังไม่ถึง';

  @override
  String get txDetailsNodeReply => 'คำตอบของโหนด';

  @override
  String txDetailsNodeAnswer(String answer, int count) {
    return '$answer · ส่ง $count ครั้ง';
  }

  @override
  String get txDetailsNodeText => 'ข้อความจากโหนด';

  @override
  String get txNodeAccepted => 'รับแล้ว';

  @override
  String get txNodeRefused => 'ปฏิเสธ';

  @override
  String get txNodeUnreachable => 'ติดต่อโหนดไม่ได้';

  @override
  String get txNodeOnChain => 'อยู่ในบล็อกแล้ว';

  @override
  String get txNodeSpentInputs => 'เหรียญถูกใช้ไปแล้ว';

  @override
  String get txStatusNodeBusy => 'โหนดไม่ว่าง กำลังลองใหม่';

  @override
  String get txDetailsNodeBusy =>
      'โหนดไม่ว่างและยังไม่รับการชำระเงินนี้ กระเป๋าเงินจะส่งเข้าเครือข่ายอีกครั้งเอง';

  @override
  String get txNodeChainUnread => 'โหนดอ่านบล็อกเชนของตนไม่ได้';

  @override
  String get txDetailsNextTry => 'ลองอีกครั้งที่บล็อก';

  @override
  String get txDetailsCancelledUndelivered =>
      'เหรียญกลับเข้ายอดคงเหลือแล้ว ส่งการชำระเงินไม่สำเร็จ';

  @override
  String get txDetailsCancelledIncoming =>
      'ยกเลิกแล้ว ถ้าผู้ส่งส่งเข้าเครือข่ายภายหลัง รายการจะยังเข้ามา';

  @override
  String get txStatusReceiverDeclined => 'ผู้รับปฏิเสธแล้ว';

  @override
  String get txDetailsReceiverDeclined =>
      'ผู้รับปฏิเสธการชำระเงินนี้ รายการถูกยกเลิกแล้ว ยอดคงเหลือไม่เปลี่ยนแปลง';

  @override
  String txDetailsReceiverNote(String note) {
    return 'หมายเหตุจากผู้รับ: “$note”';
  }

  @override
  String get invoiceOrderIdLabel => 'เลขคำสั่งซื้อ / รหัสการชำระเงิน';

  @override
  String get txStatusSenderCancelled => 'ผู้ส่งยกเลิกแล้ว';

  @override
  String get txDetailsSenderCancelledWaiting =>
      'ผู้ส่งยกเลิกการชำระเงินนี้แล้ว กระเป๋าเงินจะล้างรายการนี้ออกจากที่นี่หลังตรวจสอบเครือข่าย';

  @override
  String get txDetailsSenderCancelled =>
      'ผู้ส่งยกเลิกการชำระเงินนี้แล้ว ถ้าส่งเข้าเครือข่ายไปก่อนหน้านั้น รายการจะยังเข้ามา';

  @override
  String get txDetailsFromBackup =>
      'นำเข้าจากไฟล์ข้อมูลกระเป๋าเงิน ซึ่งในไฟล์นั้นรายการยังไม่เสร็จ กระเป๋าเงินนี้ไม่มีบันทึกของตัวเอง จึงไม่ทราบว่าสำเร็จหรือไม่ ไม่มีสิ่งใดถูกล็อก';

  @override
  String txDetailsCancelsAtBlock(String height) {
    return 'หากไม่ได้รับการยอมรับภายในบล็อก $height จะถูกยกเลิกและเหรียญจะกลับเข้ายอดคงเหลือ';
  }

  @override
  String txDetailsCancelsAtBlockInMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes นาที',
    );
    return 'หากไม่ได้รับการยอมรับภายในประมาณ $_temp0 จะถูกยกเลิกและเหรียญจะกลับเข้ายอดคงเหลือ';
  }

  @override
  String txDetailsCancelsAtBlockInHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours ชั่วโมง',
    );
    return 'หากไม่ได้รับการยอมรับภายในประมาณ $_temp0 จะถูกยกเลิกและเหรียญจะกลับเข้ายอดคงเหลือ';
  }

  @override
  String txDetailsCancelsAtBlockInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days วัน',
    );
    return 'หากไม่ได้รับการยอมรับภายในประมาณ $_temp0 จะถูกยกเลิกและเหรียญจะกลับเข้ายอดคงเหลือ';
  }

  @override
  String txDetailsExpiredAtBlock(String height) {
    return 'หมดอายุที่บล็อก $height กระเป๋าเงินจะยกเลิกในการรีเฟรชครั้งถัดไป';
  }

  @override
  String get txDetailsLoading => 'กำลังโหลด';

  @override
  String get txDetailsGone => 'การชำระเงินนี้ไม่อยู่ในกระเป๋าเงินแล้ว';

  @override
  String get txDetailsWorking => 'กำลังดำเนินการ';

  @override
  String get txDetailsAmountHidden => 'ซ่อนจำนวนอยู่';

  @override
  String get txWaitNoNewBlock => 'รอการขุดบล็อกถัดไป';

  @override
  String get txWaitNotInBlock =>
      'ยังไม่อยู่ในบล็อก อาจยังอยู่ระหว่างทางไปยังเครือข่าย';

  @override
  String get txDetailsStuckBody =>
      'เครือข่ายยังไม่รับการชำระเงินนี้ ส่งเข้าเครือข่ายอีกครั้ง รายการเดียวกันผ่านสองครั้งไม่ได้';

  @override
  String get txDetailsBroadcastAgain => 'ส่งเข้าเครือข่ายอีกครั้ง';

  @override
  String get txDetailsBroadcastAgainDone => 'ส่งเข้าเครือข่ายอีกครั้งแล้ว';

  @override
  String get txDetailsCancelPayment => 'ยกเลิกการชำระเงิน';

  @override
  String get txDetailsCancelTitle => 'ยกเลิกการชำระเงินนี้ไหม?';

  @override
  String get txDetailsCancelReceiveBody =>
      'ยังไม่มีสิ่งใดมาถึง ผู้ส่งจะได้รับแจ้ง หากผู้ส่งยังส่งมา รายการจะเข้ามาและแสดงว่าได้รับแล้ว';

  @override
  String get txDetailsCancelSendBody =>
      'ยังไม่มีการชำระเงินใด ๆ การยกเลิกไม่มีค่าธรรมเนียมและมีผลแน่นอน';

  @override
  String get txDetailsCancelKeep => 'เก็บไว้';

  @override
  String get txDetailsPaymentCancelled => 'ยกเลิกการชำระเงินแล้ว';

  @override
  String get txDetailsDate => 'วันที่';

  @override
  String get txDetailsCreated => 'สร้างเมื่อ';

  @override
  String get txDetailsSentTo => 'ส่งถึง';

  @override
  String get txDetailsReceivedFrom => 'ได้รับจาก';

  @override
  String get txDetailsCopyAddress => 'คัดลอกที่อยู่';

  @override
  String get txDetailsAddToContacts => 'เพิ่มในผู้ติดต่อ';

  @override
  String get txDetailsSendAgain => 'ส่งอีกครั้ง';

  @override
  String get txDetailsFee => 'ค่าธรรมเนียม';

  @override
  String get txDetailsNoteLabel => 'โน้ตส่วนตัว';

  @override
  String get txDetailsPrivateNoteLabel => 'โน้ตส่วนตัว';

  @override
  String get txDetailsMessageFromSender => 'ข้อความ';

  @override
  String get txDetailsMessageFromRecipient => 'ข้อความจากผู้รับ';

  @override
  String get txDetailsYourMessage => 'ข้อความ';

  @override
  String get txDetailsMessageHintToRecipient => 'ส่งถึงผู้รับแล้ว';

  @override
  String get txDetailsMessageHintFromSender => 'จากผู้ส่ง';

  @override
  String get txDetailsMessageHintFromRecipient => 'จากผู้รับ';

  @override
  String get txDetailsMessageHintToSender => 'ส่งถึงผู้จ่ายแล้ว';

  @override
  String get txDetailsNoteDialogTitle => 'โน้ตส่วนตัว';

  @override
  String get txDetailsNoteHelper =>
      'อยู่ในแอปนี้และในข้อมูลกระเป๋าเงินที่ส่งออกเท่านั้น';

  @override
  String get txDetailsNoteSaved => 'บันทึกโน้ตแล้ว';

  @override
  String get txDetailsNoteRemoved => 'ลบโน้ตแล้ว';

  @override
  String get txDetailsExplorerLink => 'คัดลอกลิงก์ Explorer';

  @override
  String get txDetailsExplorerOpen => 'ดูใน Explorer';

  @override
  String get txDetailsTechnical => 'รายละเอียดทางเทคนิค';

  @override
  String get txDetailsBlockHeight => 'ความสูงบล็อก';

  @override
  String get txDetailsSlateId => 'Slate ID';

  @override
  String get txDetailsSlateIdCopy => 'คัดลอก Slate ID';

  @override
  String get txDetailsKernel => 'Kernel';

  @override
  String get txDetailsKernelCopy => 'คัดลอก Kernel';

  @override
  String get txDetailsOutputCommitment => 'Commitment ของเอาต์พุต';

  @override
  String get txDetailsOutputCommitmentCopy => 'คัดลอก Commitment ของเอาต์พุต';

  @override
  String txDetailsOutputCommitmentNumbered(int number) {
    return 'Commitment ของเอาต์พุต $number';
  }

  @override
  String txDetailsOutputCommitmentNumberedCopy(int number) {
    return 'คัดลอก Commitment ของเอาต์พุต $number';
  }

  @override
  String get txDetailsExpiryHeight => 'บล็อกหมดอายุ';

  @override
  String get txDetailsLocalId => 'ID ในเครื่อง';

  @override
  String get txDetailsSourceRestored =>
      'พบบนบล็อกเชน ผู้ส่งและค่าธรรมเนียมไม่ได้อยู่บนบล็อกเชน นำเข้าข้อมูลกระเป๋าเงินเพื่อเพิ่มรายละเอียด';

  @override
  String get txDetailsSourceImported =>
      'นำเข้าจากไฟล์ข้อมูลกระเป๋าเงิน ยังไม่ได้ตรวจสถานะบนบล็อกเชน';

  @override
  String get historyTitle => 'ประวัติ';

  @override
  String get historyLoading => 'กำลังโหลดการชำระเงิน';

  @override
  String get historyClearSearch => 'ล้างการค้นหา';

  @override
  String get historyFilterAll => 'ทั้งหมด';

  @override
  String get historyFilterSent => 'ส่งแล้ว';

  @override
  String get historyFilterReceived => 'รับแล้ว';

  @override
  String get historyFilterPending => 'รอดำเนินการ';

  @override
  String get historyFilterCancelled => 'ยกเลิกแล้ว';

  @override
  String get historySectionPending => 'รอดำเนินการ';

  @override
  String get historyEmpty =>
      'ยังไม่มีรายการ การชำระเงินที่ส่งหรือรับจะแสดงที่นี่';

  @override
  String get paneActivityEmpty => 'เลือกการชำระเงิน';

  @override
  String get paneContactsEmpty => 'เลือกผู้ติดต่อ';

  @override
  String get paneSettingsEmpty => 'เลือกหมวด';

  @override
  String get historyNoSent => 'ไม่มีการชำระเงินที่ส่ง';

  @override
  String get historyNoReceived => 'ไม่มีการชำระเงินที่ได้รับ';

  @override
  String get historyNoPending => 'ไม่มีการชำระเงินที่รอดำเนินการ';

  @override
  String get historyNoCancelled => 'ไม่มีการชำระเงินที่ยกเลิก';

  @override
  String historyNoMatch(String query) {
    return 'ไม่พบรายการที่ตรงกับ “$query”';
  }

  @override
  String get historyBackupSaveDialogTitle => 'บันทึกข้อมูลกระเป๋าเงิน';

  @override
  String get importWarnTitle => 'ก่อนนำเข้า';

  @override
  String get importWarnEarly => 'นี่คือเวอร์ชันแรกเริ่มของแอปใหม่';

  @override
  String get importWarnReads =>
      'การนำเข้าจะอ่านกระเป๋าเงินและไฟล์เก่าเท่านั้น จะไม่ลบหรือแก้ไข';

  @override
  String get importWarnBackup =>
      'ก่อนดำเนินการต่อ ต้องมีข้อมูลสำรองของกระเป๋าเงินทุกใบ: วลีกู้คืน และไฟล์กระเป๋าเงินหากเก็บไว้';

  @override
  String get importWarnRiskPlain =>
      'การนำเข้าเป็นความเสี่ยงของผู้ใช้เอง ไม่มีการรับผิดชอบต่อความสูญเสียใด ๆ';

  @override
  String get importWarnAck => 'สำรองกระเป๋าเงินทุกใบแล้ว';

  @override
  String get historyBackupOpenDialogTitle => 'เปิดไฟล์ข้อมูลกระเป๋าเงิน';

  @override
  String get historyBackupFileTooLarge =>
      'ไฟล์นี้ใหญ่เกินกว่าจะเป็นไฟล์ข้อมูลกระเป๋าเงิน';

  @override
  String get historyBackupShare => 'แชร์';

  @override
  String get historyBackupShareSubtitle =>
      'สำเนาไว้ที่อื่น เช่น คลาวด์หรืออุปกรณ์อื่น';

  @override
  String get historyBackupSaveToDevice => 'บันทึกลงอุปกรณ์';

  @override
  String get historyBackupSaveToDeviceSubtitle =>
      'คัดลอกไปเก็บนอกอุปกรณ์นี้ด้วย';

  @override
  String historyBackupSaved(String fileName) {
    return 'บันทึก $fileName แล้ว';
  }

  @override
  String get historyBackupExportTitle => 'ส่งออกข้อมูลกระเป๋าเงิน';

  @override
  String get historyBackupCsvTitle => 'ส่งออก CSV';

  @override
  String get historyBackupCsvWarning =>
      'ไม่ได้เข้ารหัส: ใครมีไฟล์ก็อ่านจำนวน วันที่ ที่อยู่ และโน้ตได้ นำเข้าไม่ได้ หากต้องการสำรองข้อมูลให้ใช้ ส่งออกข้อมูลกระเป๋าเงิน';

  @override
  String get historyBackupCsvConfirm => 'ส่งออก CSV';

  @override
  String get historyBackupImportedTitle => 'นำเข้าข้อมูลกระเป๋าเงินแล้ว';

  @override
  String historyBackupImportFailed(String reason) {
    return 'นำเข้าข้อมูลกระเป๋าเงินไม่ได้ $reason';
  }

  @override
  String get historyBackupImportNothingNew => 'ไฟล์ไม่มีอะไรใหม่';

  @override
  String get shellTitle => 'BT Wallet';

  @override
  String get homeSendButton => 'ส่ง';

  @override
  String get shellWalletTab => 'กระเป๋าเงิน';

  @override
  String get homeReceiveButton => 'รับ';

  @override
  String get homeBackedUpNotice => 'สำรองวลีกู้คืนแล้ว';

  @override
  String get homeNoticeView => 'ดู';

  @override
  String get homeNoticeReceived => 'มีการชำระเงินกำลังเข้ามา';

  @override
  String homeNoticeReceivedFrom(String who) {
    return 'การชำระเงินจาก $who กำลังเข้ามา';
  }

  @override
  String homeNoticeReceivedAmount(String amount) {
    return '$amount กำลังเข้ามา';
  }

  @override
  String homeNoticeReceivedAmountFrom(String amount, String who) {
    return '$amount จาก $who กำลังเข้ามา';
  }

  @override
  String get homeNoticeSenderPosted =>
      'ผู้ส่งแจ้งว่าส่งการชำระเงินเข้าเครือข่ายแล้ว';

  @override
  String homeNoticeSenderPostedAmount(String amount) {
    return 'ผู้ส่งแจ้งว่าส่ง $amount เข้าเครือข่ายแล้ว';
  }

  @override
  String get homeNoticeFinished => 'การชำระเงินเสร็จแล้ว กำลังยืนยัน';

  @override
  String homeNoticeFinishedTo(String who) {
    return 'การชำระเงินถึง $who เสร็จแล้ว กำลังยืนยัน';
  }

  @override
  String get homeNoticeDelayed => 'เชื่อมต่อโหนดไม่ได้ การชำระเงินรออยู่';

  @override
  String get homeNoticePaymentFailed => 'การชำระเงินหนึ่งรายการไม่สำเร็จ';

  @override
  String get torAddressChangedTitle => 'ที่อยู่ Tor เปลี่ยนแล้ว';

  @override
  String homeHistoryNotBackedUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'การชำระเงิน $count รายการไม่อยู่ในข้อมูลกระเป๋าเงินที่ส่งออก',
    );
    return '$_temp0';
  }

  @override
  String homeHistoryChangedSinceBackup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'การชำระเงิน $count รายการเป็นรายการใหม่หรือเปลี่ยนไปหลังส่งออกข้อมูลกระเป๋าเงินครั้งล่าสุด',
    );
    return '$_temp0';
  }

  @override
  String get homeHistoryReminderNotNow => 'ไว้ทีหลัง';

  @override
  String get homeHistoryExportButton => 'ส่งออกข้อมูลกระเป๋าเงิน';

  @override
  String get balanceHelpLabel => 'ความหมายของยอดคงเหลือเหล่านี้';

  @override
  String get homeBalanceSpendableNow => 'ใช้ได้ตอนนี้';

  @override
  String get balanceWalletHelp =>
      'ยอดที่ใช้ได้ตอนนี้ รวมกับการชำระเงินและเงินทอนที่กำลังยืนยัน และเงินที่พักไว้สำหรับการชำระเงินของอุปกรณ์ที่เชื่อมโยง';

  @override
  String get balanceSpendableNowHelp =>
      'จำนวนที่ส่งได้ตอนนี้ ส่วนที่เหลือจะใช้ได้เมื่อยืนยันแล้ว';

  @override
  String get balanceTotal => 'รวม';

  @override
  String balanceHelpRow(String label, String amount) {
    return '$label: $amount';
  }

  @override
  String get balanceTotalHelp =>
      'ทุกอย่างในกระเป๋าเงินนี้ ทั้งที่ใช้ได้และยังใช้ไม่ได้';

  @override
  String get homeBalanceHiddenLabel => 'ซ่อนยอดคงเหลืออยู่';

  @override
  String balanceExactTip(String amount) {
    return 'จำนวนที่แน่นอน: $amount';
  }

  @override
  String get homeShowBalances => 'แสดงจำนวน';

  @override
  String get homeHideBalances => 'ซ่อนจำนวน';

  @override
  String get homeBalanceConfirming => 'กำลังยืนยัน';

  @override
  String get balanceConfirmingHelp => 'อยู่บนบล็อกเชนแล้ว รอการยืนยันให้ครบ';

  @override
  String get homeBalanceNotOnChain => 'ยังไม่อยู่บนบล็อกเชน';

  @override
  String get balanceNotOnChainHelp =>
      'การชำระเงินขาเข้าที่ผู้ส่งยังทำไม่เสร็จหรือยังไม่เข้าบล็อก รวมกับเงินทอนจากการชำระเงินที่ส่งไป ยังไม่นับจนกว่าจะอยู่บนบล็อกเชน: การชำระเงินที่เพียงเสนอมาอาจไม่มาถึงเลย';

  @override
  String get homeBalanceLocked => 'ถูกล็อกโดยการชำระเงินที่กำลังดำเนินการ';

  @override
  String get balanceLockedHelp =>
      'กันไว้สำหรับการชำระเงินที่คุณเริ่มไว้ เงินทอนจะกลับมาเมื่อรายการสำเร็จ';

  @override
  String get homeBalanceImmature => 'รางวัลการขุด';

  @override
  String get balanceImmatureHelp =>
      'รางวัลการขุดต้องรอครบจำนวนบล็อกที่กำหนดก่อนจึงใช้ได้';

  @override
  String get balanceLineAllConfirmed => 'ยืนยันครบแล้ว';

  @override
  String get homeSyncSyncing => 'กำลังซิงค์…';

  @override
  String homeSyncSyncingPercent(int percent) {
    return 'กำลังซิงค์… $percent%';
  }

  @override
  String get homeSyncNodeUnreachable =>
      'เชื่อมต่อโหนดไม่ได้ ยอดคงเหลืออาจไม่เป็นปัจจุบัน';

  @override
  String get homeSyncNotValidated =>
      'ยังไม่ได้ตรวจกับโหนด ยอดคงเหลืออาจไม่เป็นปัจจุบัน';

  @override
  String get syncPaymentsSkipped =>
      'ตรวจการชำระเงินบางรายการไม่ได้ กระเป๋าเงินจะลองอีกครั้ง';

  @override
  String get homeSyncUpToDate => 'เป็นปัจจุบันแล้ว';

  @override
  String get homeSyncContactingNode => 'กำลังติดต่อโหนด…';

  @override
  String get statusNodeOnline => 'โหนดออนไลน์';

  @override
  String get statusNodeSyncing => 'โหนดกำลังซิงค์';

  @override
  String statusNodeSyncingPercent(int percent) {
    return 'โหนดกำลังซิงค์ $percent%';
  }

  @override
  String percentValue(String percent) {
    return '$percent%';
  }

  @override
  String get statusNodeConnecting => 'กำลังเชื่อมต่อโหนด';

  @override
  String get statusNodeOffline => 'โหนดออฟไลน์';

  @override
  String get statusEpicboxOnline => 'เชื่อมต่อ Epicbox แล้ว';

  @override
  String get relayNameEpicmail => 'Epicmail';

  @override
  String get statusEpicboxConnecting => 'กำลังเชื่อมต่อ Epicbox';

  @override
  String get statusEpicboxOffline => 'ไม่ได้เชื่อมต่อ Epicbox';

  @override
  String get statusEpicboxBlocked => 'Epicbox ถูกบล็อก';

  @override
  String epicboxBlockedBody(String host) {
    return 'เครือข่ายนี้บล็อก $host';
  }

  @override
  String epicboxDownBody(String host) {
    return '$host ไม่ตอบสนอง กระเป๋าเงินกำลังลองเชื่อมต่อใหม่';
  }

  @override
  String get netStatusBlocked => 'ถูกบล็อก';

  @override
  String statusNodeHost(Object host) {
    return 'โหนด: $host';
  }

  @override
  String statusNodeVersion(Object version) {
    return 'เวอร์ชันโหนด $version';
  }

  @override
  String statusRelay(Object relay) {
    return 'เซิร์ฟเวอร์: $relay';
  }

  @override
  String get homeEpicboxConnecting => 'กำลังเชื่อมต่อ Epicbox…';

  @override
  String homeSyncedAtBlock(String height) {
    return 'ซิงค์ที่บล็อก $height';
  }

  @override
  String contactsStaleOpened(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'เปิดล่าสุดเมื่อ $days วันก่อน กำลังตรวจสอบผู้ติดต่อที่จับคู่',
    );
    return '$_temp0';
  }

  @override
  String get invoicesTitle => 'ใบแจ้งหนี้';

  @override
  String invoicesEntryTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใบแจ้งหนี้ รออยู่ $count ใบ',
      zero: 'ใบแจ้งหนี้',
    );
    return '$_temp0';
  }

  @override
  String get invoicesChecking => 'กำลังตรวจหาใบแจ้งหนี้';

  @override
  String get invoicesEmpty =>
      'ไม่มีใบแจ้งหนี้ที่รออยู่ เมื่อผู้ติดต่อที่จับคู่ซึ่งคุณอนุญาตไว้ขอให้ชำระเงิน ใบแจ้งหนี้จะแสดงที่นี่ และจะไม่มีการชำระเงินจนกว่าคุณจะอนุมัติ';

  @override
  String get invoiceUnknownRequester => 'ผู้ขอที่ไม่รู้จัก';

  @override
  String invoiceTimeLeftHours(int hours, int minutes) {
    return 'เหลือ $hours ชั่วโมง $minutes นาที';
  }

  @override
  String invoiceTimeLeftMinutes(int minutes) {
    return 'เหลือ $minutes นาที';
  }

  @override
  String get invoiceTimeLeftUnderMinute => 'เหลือไม่ถึง 1 นาที';

  @override
  String get invoiceExpired => 'ใบแจ้งหนี้นี้หมดอายุแล้ว ไม่มีการชำระเงิน';

  @override
  String get invoiceGone => 'ใบแจ้งหนี้นี้ปิดไปแล้ว ไม่มีการชำระเงิน';

  @override
  String invoiceReviewAsks(String service) {
    return '$service ขอให้คุณชำระ';
  }

  @override
  String get invoiceApprove => 'อนุมัติและชำระ';

  @override
  String get invoiceDecline => 'ปฏิเสธ';

  @override
  String get invoiceDeclineTitle => 'ปฏิเสธใบแจ้งหนี้นี้ไหม?';

  @override
  String invoiceDeclineBody(String service) {
    return '$service จะได้รับแจ้งว่าคุณปฏิเสธ ไม่มีการชำระเงิน';
  }

  @override
  String get invoiceDeclineKeep => 'เก็บไว้';

  @override
  String get invoiceDeclinedNotice => 'ปฏิเสธใบแจ้งหนี้แล้ว';

  @override
  String invoicePaidNotice(String service) {
    return 'ชำระแล้ว ตอนนี้ $service จะทำการชำระเงินให้เสร็จ';
  }

  @override
  String invoiceReplyFailedTitle(String service) {
    return 'การชำระเงินยังไม่ถึง $service';
  }

  @override
  String get invoiceReplyFailedBody =>
      'รายการนี้ลงนามแล้วและเก็บไว้บนอุปกรณ์นี้ ปุ่ม ลองอีกครั้ง จะส่งซ้ำโดยไม่ต้องอนุมัติใหม่';

  @override
  String get invoiceReplyFailedNotice =>
      'การชำระเงินไปไม่ถึงบริการ แตะ ลองอีกครั้ง เพื่อส่งซ้ำ';

  @override
  String get invoiceRetry => 'ลองอีกครั้ง';

  @override
  String get invoiceDetailsSection => 'ใบแจ้งหนี้';

  @override
  String get invoiceDetailsService => 'เรียกเก็บโดย';

  @override
  String invoiceDetailsReplied(String service) {
    return 'รอ $service ส่งการชำระเงินเข้าเครือข่าย';
  }

  @override
  String invoiceDetailsResendHelp(String service) {
    return 'หาก $service ยังไม่ได้ส่งเข้าเครือข่าย ให้ส่งการชำระเงินอีกครั้ง โดยไม่มีการลงนามซ้ำ';
  }

  @override
  String invoiceDetailsPosted(String service) {
    return '$service แจ้งว่าส่งการชำระเงินเข้าเครือข่ายแล้ว รายการจะสำเร็จเมื่อเครือข่ายยืนยัน';
  }

  @override
  String invoiceDetailsOnNetwork(String service) {
    return 'การชำระเงินให้ $service อยู่ในเครือข่ายแล้ว รายการจะสำเร็จเมื่ออยู่ในบล็อก';
  }

  @override
  String invoiceDetailsPostedStalled(String service) {
    return '$service แจ้งว่าส่งการชำระเงินเข้าเครือข่ายแล้ว แต่ยังไม่พบในเครือข่าย';
  }

  @override
  String invoiceDetailsConfirmed(String service) {
    return 'ชำระแล้ว เครือข่ายยืนยันการชำระเงินให้ $service แล้ว';
  }

  @override
  String invoiceDetailsReplyFailed(String service) {
    return '$service ยังไม่ได้รับการชำระเงิน ปุ่ม ลองอีกครั้ง จะส่งซ้ำโดยไม่ต้องอนุมัติใหม่';
  }

  @override
  String invoiceDetailsWithdrawn(String service) {
    return '$service เรียกคืนใบแจ้งหนี้นี้หลังคุณชำระแล้ว';
  }

  @override
  String get invoiceNoticeReceived => 'มีใบแจ้งหนี้รอการอนุมัติ';

  @override
  String get invoiceNoticeWithdrawnPaid =>
      'บริการเรียกคืนใบแจ้งหนี้ที่คุณชำระไปแล้ว';

  @override
  String get invoiceNoticeWithdrawn => 'บริการเรียกคืนใบแจ้งหนี้ก่อนคุณตอบ';

  @override
  String get invoiceNoticeExpired => 'ใบแจ้งหนี้หมดอายุก่อนคุณตอบ';

  @override
  String get requestMessageLabel =>
      'เลขคำสั่งซื้อ / รหัสการชำระเงิน (ไม่บังคับ)';

  @override
  String get requestMessageHelper => 'ผู้จ่ายจะเห็นรหัสนี้พร้อมใบแจ้งหนี้';

  @override
  String get invoicesToPaySection => 'ต้องชำระ';

  @override
  String get issuedPaid => 'ชำระแล้ว';

  @override
  String get issuedDeclined => 'ถูกปฏิเสธ';

  @override
  String get issuedWithdrawn => 'เรียกคืนแล้ว';

  @override
  String get issuedExpired => 'หมดอายุ';

  @override
  String get issuedWithdraw => 'เรียกคืน';

  @override
  String get issuedWithdrawTitle => 'เรียกคืนใบแจ้งหนี้นี้ไหม?';

  @override
  String issuedWithdrawBody(String payer) {
    return '$payer จะชำระใบแจ้งหนี้นี้ไม่ได้อีก ยังไม่มีการชำระเงิน จึงไม่มีเหรียญเคลื่อนย้าย การดำเนินการนี้ย้อนกลับไม่ได้';
  }

  @override
  String get issuedWithdrawKeep => 'เก็บไว้';

  @override
  String get issuedDetailsSection => 'ใบแจ้งหนี้';

  @override
  String get issuedDetailsPayer => 'ขอจาก';

  @override
  String get issuedDetailsWaiting =>
      'รอผู้จ่าย กระเป๋าเงินนี้จะทำการชำระเงินให้เสร็จเมื่อได้รับ';

  @override
  String get issuedDetailsPaid =>
      'ชำระแล้ว กระเป๋าเงินนี้ทำการชำระเงินให้เสร็จแล้ว เครือข่ายยังไม่ได้ยืนยัน';

  @override
  String get issuedDetailsDeclined =>
      'ผู้จ่ายปฏิเสธใบแจ้งหนี้นี้ จึงถูกเรียกคืน ไม่มีการชำระเงิน';

  @override
  String get issuedDetailsWithdrawn =>
      'คุณเรียกคืนใบแจ้งหนี้นี้แล้ว ไม่มีการชำระเงิน';

  @override
  String get issuedDetailsExpired =>
      'ใบแจ้งหนี้นี้หมดอายุก่อนมีการชำระ ไม่มีการชำระเงิน';

  @override
  String get issuerNoticePaid => 'ใบแจ้งหนี้ที่คุณส่งได้รับการชำระแล้ว';

  @override
  String get issuerNoticeDeclined => 'ใบแจ้งหนี้ที่คุณส่งถูกปฏิเสธ';

  @override
  String get issuerNoticeWithdrawn => 'เรียกคืนใบแจ้งหนี้แล้ว ชำระไม่ได้อีก';

  @override
  String get issuerNoticeExpired => 'ใบแจ้งหนี้ที่คุณส่งหมดอายุโดยไม่มีการชำระ';

  @override
  String get txStatusWaitingPayer => 'รอผู้จ่าย';

  @override
  String get txStepRequested => 'ขอแล้ว';

  @override
  String get txStepPaid => 'ชำระแล้ว';

  @override
  String get txDetailsWaitingPayer =>
      'คุณขอการชำระเงินนี้ ยังไม่มีสิ่งใดมาถึง: จะเข้ามาเมื่อผู้จ่ายชำระใบแจ้งหนี้';

  @override
  String get txDetailsRequestEnded =>
      'ใบแจ้งหนี้นี้สิ้นสุดโดยไม่มีการชำระ ไม่มีสิ่งใดมาถึง';

  @override
  String get txDetailsRequestedFrom => 'ขอจาก';

  @override
  String get txPaymentRequest => 'การชำระเงินที่ขอ';

  @override
  String txSpokenRequesting(String amount) {
    return 'ขอรับ $amount';
  }

  @override
  String txSpokenRequestingFrom(String amount, String who) {
    return 'ขอรับ $amount จาก $who';
  }

  @override
  String receiveEpicboxConnected(String server) {
    return 'เชื่อมต่อแล้ว · $server';
  }

  @override
  String get receiveQrLabel => 'โค้ด QR ของที่อยู่กระเป๋าเงินนี้';

  @override
  String get receiveAddressLabel => 'ที่อยู่ Epicbox แบบเดิม';

  @override
  String get receiveEpic1Label => 'ที่อยู่ epic1';

  @override
  String get receiveEpic1QrLabel => 'โค้ด QR ของที่อยู่ epic1';

  @override
  String get receiveShareCardHeadline => 'จ่ายให้ฉันด้วย Epic Cash';

  @override
  String get receiveFileTitle => 'รับด้วยไฟล์ชำระเงิน';

  @override
  String get receivePasteEmpty => 'คัดลอกข้อความการชำระเงินก่อน แล้วแตะ วาง';

  @override
  String get updateChecking => 'กำลังตรวจหาอัปเดต…';

  @override
  String get updateUpToDate => 'นี่คือเวอร์ชันล่าสุด';

  @override
  String get updateNoInformation => 'ไม่มีข้อมูลอัปเดต';

  @override
  String updateAvailable(String version) {
    return 'มีเวอร์ชัน $version แล้ว';
  }

  @override
  String updateDownloading(String version, int percent) {
    return 'กำลังดาวน์โหลดเวอร์ชัน $version… $percent%';
  }

  @override
  String updateInstalling(String version) {
    return 'กำลังติดตั้งเวอร์ชัน $version…';
  }

  @override
  String get updateFailed => 'อัปเดตไม่สำเร็จ';

  @override
  String get updateInstallButton => 'อัปเดต';

  @override
  String get updateTryAgain => 'ลองอีกครั้ง';

  @override
  String get updateDownloadProgressLabel => 'ความคืบหน้าการดาวน์โหลด';

  @override
  String get updateAllowInstalls =>
      'อนุญาตการติดตั้งจาก BT Wallet แล้วกลับมาที่นี่';

  @override
  String get updateInstallCancelled => 'ไม่ได้ติดตั้งอัปเดต ลองอีกครั้งได้';

  @override
  String updateNotInstalled(String detail) {
    return 'ไม่ได้ติดตั้งอัปเดต: $detail';
  }

  @override
  String updateCannotInstall(String detail) {
    return 'ติดตั้งอัปเดตไม่ได้: $detail';
  }

  @override
  String get updateCannotInstallUnknown =>
      'ติดตั้งอัปเดตไม่ได้: ข้อผิดพลาดที่ไม่ทราบสาเหตุ';

  @override
  String get updateNeedsReinstall =>
      'อัปเดตนี้ลงนามด้วยคีย์ใหม่ จึงติดตั้งทับเวอร์ชันนี้ไม่ได้ การถอนการติดตั้งจะลบกระเป๋าเงินนี้ออกจากอุปกรณ์ จึงต้องจดวลีกู้คืนไว้ก่อน จากนั้นถอนการติดตั้งแอปนี้แล้วติดตั้งเวอร์ชันใหม่';

  @override
  String get updateManifestOtherApp => 'ข้อมูลอัปเดตเป็นของแอปอื่น';

  @override
  String updateDownloadHttpFailed(int status) {
    return 'ดาวน์โหลดไม่สำเร็จ (HTTP $status)';
  }

  @override
  String get updateDownloadTooLarge => 'ไฟล์ที่ดาวน์โหลดใหญ่กว่าที่แจ้งไว้';

  @override
  String get updateDownloadDamaged =>
      'ไฟล์ที่ดาวน์โหลดเสียหาย (ผลรวมตรวจสอบไม่ตรงกัน)';

  @override
  String get updateDownloadInterrupted => 'การดาวน์โหลดถูกขัดจังหวะ';

  @override
  String get updateNoTorDownload =>
      'ยังดาวน์โหลดอัปเดตผ่าน Tor ไม่ได้ ปิด Tor เพื่อดาวน์โหลด หรือรับจากหน้าดาวน์โหลด';

  @override
  String get updateServerUnreachable => 'เชื่อมต่อเซิร์ฟเวอร์อัปเดตไม่ได้';

  @override
  String updateServerHttpStatus(int status) {
    return 'เซิร์ฟเวอร์อัปเดตตอบกลับ HTTP $status';
  }

  @override
  String get updateServerTimeout => 'เซิร์ฟเวอร์อัปเดตไม่ตอบสนองในเวลาที่กำหนด';

  @override
  String get updateConnectionFailed => 'เชื่อมต่อกับเซิร์ฟเวอร์อัปเดตไม่สำเร็จ';

  @override
  String get updateCheckFailed => 'ตรวจหาอัปเดตไม่สำเร็จ';

  @override
  String get setupNetworkSettingsTooltip => 'โหนดและ Epicbox';

  @override
  String get setupNetworkHeading => 'เครือข่าย';

  @override
  String get setupWalletPerNetwork =>
      'แต่ละเครือข่ายมีกระเป๋าเงินของตัวเอง เครือข่ายที่ยังไม่มีจะได้กระเป๋าเงินใหม่';

  @override
  String get restorePhraseLabel => 'วลีกู้คืน';

  @override
  String get restorePhraseHelper =>
      'ทุกคำ (12, 15, 18, 21 หรือ 24 คำ) คั่นด้วยช่องว่าง';

  @override
  String get restoreStartByMonth => 'เดือน';

  @override
  String get restoreStartByHeight => 'ความสูงบล็อก';

  @override
  String get restoreStartHeightLabel => 'ความสูงเริ่มต้น (ไม่บังคับ)';

  @override
  String get restoreStartHeightHelper =>
      'สแกนตั้งแต่บล็อกนี้ เว้นว่างไว้เพื่อสแกนทั้งบล็อกเชน';

  @override
  String get restoreBackToPhrase => 'กลับไปที่วลี';

  @override
  String get restoreDatePickerTitle => 'สร้างกระเป๋าเงินเมื่อไร?';

  @override
  String get restorePickMonth => 'เลือกเดือนที่สร้างกระเป๋าเงิน';

  @override
  String get restorePickMonthShort => 'เลือกเดือน';

  @override
  String restoreMonthStart(String height) {
    return 'เริ่มสแกนตั้งแต่บล็อก $height';
  }

  @override
  String get restoreMonthRecent =>
      'เดือนที่ใกล้ปัจจุบัน: เหรียญก่อนเดือนนี้อาจตกหล่น';

  @override
  String get restoreMonthEarlierYear => 'ปีก่อนหน้า';

  @override
  String get restoreMonthLaterYear => 'ปีถัดไป';

  @override
  String get restoreOpenWallet => 'เปิดกระเป๋าเงิน';

  @override
  String get restoreUnfinishedTitle => 'การกู้คืนยังไม่เสร็จ';

  @override
  String get restoreUnfinishedRunning =>
      'กำลังค้นหาเหรียญของกระเป๋าเงินนี้ เมื่อเสร็จจึงรับและส่งได้';

  @override
  String get restoreUnfinishedOffline => 'การสแกนจะดำเนินต่อเมื่อปิดออฟไลน์';

  @override
  String get restoreUnfinishedFailed =>
      'การสแกนหยุดและจะลองอีกครั้งเอง รับและส่งไม่ได้จนกว่าจะสแกนเสร็จ';

  @override
  String get errorRestoreScanRequired =>
      'การกู้คืนยังไม่เสร็จ เมื่อการสแกนที่แสดงบนหน้าแรกเสร็จจึงรับและส่งได้';

  @override
  String get restoreScanStop => 'หยุด';

  @override
  String get restoreScanStopped =>
      'หยุดแล้ว จะรับและส่งได้เมื่อสแกนนี้เสร็จเท่านั้น และจะดำเนินต่อจากหน้าแรก';

  @override
  String get restoreScanUnfinished =>
      'การสแกนหยุดก่อนจบ จะรับและส่งได้เมื่อสแกนเสร็จเท่านั้น ลองอีกครั้งที่นี่ หรือเปิดกระเป๋าเงินแล้วสแกนจะดำเนินต่อจากหน้าแรก';

  @override
  String get restoreFinishOnHome =>
      'พบเหรียญหลังจุดเริ่มที่เลือกแล้ว ตอนนี้การสแกนตั้งแต่บล็อก 0 จะกู้คืนให้เสร็จบนหน้าแรก เมื่อเสร็จจึงรับและส่งได้';

  @override
  String get unlockDatabaseRebuilt =>
      'สร้างฐานข้อมูลกระเป๋าเงินใหม่แล้ว ฐานข้อมูลที่เสียหายยังเก็บไว้ “ตรวจยอดใหม่” จะนำเหรียญกลับมา ส่วนรายละเอียดการชำระเงิน โน้ต และป้ายกำกับจะกลับมาได้จากไฟล์ข้อมูลกระเป๋าเงินเท่านั้น';

  @override
  String get dbDamagedWhat =>
      'อ่านฐานข้อมูลกระเป๋าเงินไม่ได้ ฐานข้อมูลนี้ถูกแยกออกและเก็บไว้';

  @override
  String get dbDamagedStartOverText =>
      '“เริ่มใหม่” จะสร้างฐานข้อมูลใหม่ที่ว่างเปล่าให้กระเป๋าเงินนี้ และตรวจยอดใหม่ตั้งแต่บล็อกแรก เหรียญจะกลับมาจากบล็อกเชน';

  @override
  String get dbDamagedNotInNew =>
      'ประวัติการชำระเงิน โน้ต ป้ายกำกับ ผู้ติดต่อ และการชำระเงินที่ยังไม่เสร็จ ไม่อยู่ในฐานข้อมูลใหม่ ไฟล์เดิมยังเก็บไว้ ส่วนรายละเอียดการชำระเงิน โน้ต และป้ายกำกับจะกลับมาได้จากไฟล์ข้อมูลกระเป๋าเงินเท่านั้น';

  @override
  String get dbDamagedStartOver => 'เริ่มใหม่';

  @override
  String get errorDatabaseDamaged => 'ฐานข้อมูลกระเป๋าเงินเสียหาย';

  @override
  String get restoreRebuiltImportText =>
      'ไฟล์ข้อมูลกระเป๋าเงินจะนำประวัติการชำระเงิน ผู้ติดต่อ ใบแจ้งหนี้ และการตั้งค่ากลับมา';

  @override
  String get restoreReplaceLead =>
      'วลีนี้จะกู้คืนกระเป๋าเงินมาแทนกระเป๋าเงินบนอุปกรณ์นี้ จะไม่มีอะไรเปลี่ยนจนกว่าวลีจะผ่านการตรวจและมีการยืนยันการแทนที่';

  @override
  String get restoreReplacePinReason =>
      'ใส่ PIN เพื่อแทนที่กระเป๋าเงินนี้ กระเป๋าเงินที่กู้คืนจะใช้ PIN เดิม';

  @override
  String restorePhraseUnknownWord(int position) {
    return 'คำที่ $position ไม่อยู่ในรายการคำ';
  }

  @override
  String restorePhraseUnknownWords(String positions) {
    return 'คำที่ $positions ไม่อยู่ในรายการคำ';
  }

  @override
  String restorePhraseWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'วลีนี้มี $count คำ วลีกู้คืนมี 12, 15, 18, 21 หรือ 24 คำ',
    );
    return '$_temp0';
  }

  @override
  String get restorePhraseChecksum =>
      'ทุกคำอยู่ในรายการคำ แต่วลีไม่ผ่านการตรวจ มีคำผิดหรือลำดับไม่ถูก';

  @override
  String deleteFailedNotice(String error) {
    return 'ยังไม่ได้ลบกระเป๋าเงิน $error ปลดล็อกแล้วลองอีกครั้งใน การตั้งค่า';
  }

  @override
  String get restoreDoneIconLabel => 'เสร็จสิ้น';

  @override
  String get restoreDoneTitle => 'กู้คืนกระเป๋าเงินแล้ว';

  @override
  String get restoreImportButton => 'นำเข้าข้อมูลกระเป๋าเงิน';

  @override
  String get restoreImportNotNow => 'ไว้ทีหลัง';

  @override
  String get restoreImportLater => 'นำเข้าได้ภายหลังจากการตั้งค่า';

  @override
  String get restoreScanProgressLabel => 'ความคืบหน้าการสแกน';

  @override
  String get firstRunTitle => 'ยินดีต้อนรับ';

  @override
  String get firstRunCreate => 'สร้างกระเป๋าเงินใหม่';

  @override
  String get firstRunRestore => 'กู้คืนจากวลี';

  @override
  String get settingsRestoreReplaces =>
      'กระเป๋าเงินนี้จะถูกลบ และกระเป๋าเงินของวลีที่ใส่จะมาแทน โดยใช้ PIN เดิม';

  @override
  String get firstRunSecuring => 'กำลังปกป้องกระเป๋าเงิน…';

  @override
  String get workStoppingRecheck => 'กำลังหยุดการตรวจยอดใหม่…';

  @override
  String get workTellingDevices => 'กำลังแจ้งอุปกรณ์ที่เชื่อมโยง…';

  @override
  String get workRemovingFiles => 'กำลังลบไฟล์กระเป๋าเงิน…';

  @override
  String get workClearingKeys => 'กำลังล้างคีย์…';

  @override
  String get workChecking => 'กำลังตรวจสอบ…';

  @override
  String get workOpening => 'กำลังเปิดกระเป๋าเงิน…';

  @override
  String get workCreating => 'กำลังสร้างกระเป๋าเงิน…';

  @override
  String get workRestoring => 'กำลังกู้คืนกระเป๋าเงิน…';

  @override
  String get workStarting => 'กำลังเริ่มต้น…';

  @override
  String get firstRunTryAgain => 'ลองอีกครั้ง';

  @override
  String get firstRunBiometricsNotSetUp =>
      'ยังไม่ได้ตั้งค่าการปลดล็อกด้วยไบโอเมตริก เปิดได้ในการตั้งค่า';

  @override
  String get backupTitle => 'วลีกู้คืน';

  @override
  String get backupPinReason => 'ใส่ PIN เพื่อแสดงวลีกู้คืน';

  @override
  String get backupCopyWarning =>
      'คำเหล่านี้เปิดกระเป๋าเงินของคุณ เก็บไว้เป็นส่วนตัว';

  @override
  String get backupConsentTitle => 'ก่อนดูวลี';

  @override
  String get backupConsentWhat => 'หน้าถัดไปจะแสดงคำที่ใช้กู้คืนกระเป๋าเงินนี้';

  @override
  String get backupConsentReady => 'เตรียมกระดาษและปากกาไว้';

  @override
  String get backupCopyAgree => 'จะเก็บวลีไว้เป็นความลับ';

  @override
  String get backupShowPhrase => 'แสดงวลีกู้คืน';

  @override
  String backupWriteDown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เขียน $count คำนี้ลงบนกระดาษตามลำดับ',
    );
    return '$_temp0';
  }

  @override
  String backupWordSpoken(int number, String word) {
    return 'คำที่ $number: $word';
  }

  @override
  String get backupCopyTitle => 'คัดลอกวลีกู้คืนไหม?';

  @override
  String get backupCopyBody =>
      'คำเหล่านี้เปิดกระเป๋าเงินของคุณ เก็บสำเนาไว้ในที่ส่วนตัว';

  @override
  String get backupCopied => 'คัดลอกแล้ว คลิปบอร์ดจะถูกล้างใน 60 วินาที';

  @override
  String get backupNotCopied => 'ไม่ได้คัดลอก คลิปบอร์ดปฏิเสธข้อความ';

  @override
  String get unlockTitle => 'ปลดล็อกกระเป๋าเงิน';

  @override
  String get pinLabel => 'PIN';

  @override
  String get pinRepeatLabel => 'ใส่ PIN อีกครั้ง';

  @override
  String pinChooseTitle(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: 'ตั้ง PIN $digits หลัก',
    );
    return '$_temp0';
  }

  @override
  String get pinConfirmTitle => 'ใส่ PIN อีกครั้ง';

  @override
  String get pinChooseDifferent => 'ตั้ง PIN อื่น';

  @override
  String get pinMismatch => 'PIN ไม่ตรงกัน ตั้ง PIN อีกครั้ง';

  @override
  String get pinBiometricsIconLabel => 'ไบโอเมตริก';

  @override
  String get pinBiometricsQuestion => 'ปลดล็อกด้วยไบโอเมตริกไหม?';

  @override
  String get pinBiometricsEnable => 'ใช้ไบโอเมตริก';

  @override
  String get pinBiometricsNotNow => 'ไว้ทีหลัง';

  @override
  String pinWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PIN ไม่ถูกต้อง ลองได้อีก $count ครั้งก่อนต้องรอ',
    );
    return '$_temp0';
  }

  @override
  String pinWrongWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PIN ไม่ถูกต้อง ครั้งถัดไปจะตรวจหลังจาก $count วินาที',
    );
    return '$_temp0';
  }

  @override
  String pinWrongWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PIN ไม่ถูกต้อง ครั้งถัดไปจะตรวจหลังจาก $count นาที',
    );
    return '$_temp0';
  }

  @override
  String pinCheckingSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'จะตรวจ PIN ใน $count วินาที…',
    );
    return '$_temp0';
  }

  @override
  String pinCheckingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'จะตรวจ PIN ใน $count นาที…',
    );
    return '$_temp0';
  }

  @override
  String get pinChecking => 'กำลังตรวจสอบ PIN…';

  @override
  String get pinPromptTitle => 'ใส่ PIN';

  @override
  String get pinUseBiometrics => 'ใช้ไบโอเมตริก';

  @override
  String get pinForgot => 'ลืม PIN?';

  @override
  String get pinResetTitle => 'ลืม PIN';

  @override
  String get pinResetConfirm => 'จดวลีกู้คืนไว้แล้ว';

  @override
  String get pinResetKeep => 'เก็บกระเป๋าเงินไว้';

  @override
  String get pinResetDelete => 'ลบกระเป๋าเงิน';

  @override
  String get launchTryAgain => 'ลองอีกครั้ง';

  @override
  String get sendAmountNegative => 'จำนวนต้องไม่ติดลบ';

  @override
  String sendAmountAmbiguous(String asWhole, String asDecimal) {
    return 'เขียนเป็น $asWhole หรือ $asDecimal เพื่อให้จำนวนชัดเจน';
  }

  @override
  String get sendAmountUnclear =>
      'เขียนจำนวนโดยไม่มีตัวคั่น เช่น 1234.5 เพื่อให้จำนวนชัดเจน';

  @override
  String get sendAmountNoPrice => 'ไม่มีราคาในขณะนี้ ใส่เป็น EPIC แทน';

  @override
  String get sendAmountEnterFiatExample => 'ใส่จำนวน เช่น 10.50';

  @override
  String get sendAmountTooLarge =>
      'จำนวนนี้มากกว่า EPIC ทั้งหมดที่จะมีได้ ตรวจสอบจำนวนอีกครั้ง';

  @override
  String get sendAmountZero => 'ใส่จำนวนที่มากกว่าศูนย์';

  @override
  String get scanQrTooltip => 'สแกนโค้ด';

  @override
  String get sendScanButton => 'สแกน';

  @override
  String get sendChooseContactTooltip => 'เลือกผู้ติดต่อ';

  @override
  String get sendContactsButton => 'ผู้ติดต่อ';

  @override
  String sendAmountLabel(String unit) {
    return 'จำนวน ($unit)';
  }

  @override
  String get sendMax => 'สูงสุด';

  @override
  String sendMessageCounter(int used, int limit) {
    return '$used/$limit';
  }

  @override
  String get sendCopyPasteInstead => 'คัดลอกและวางแทน';

  @override
  String get sendSlateBoxTitle => 'ข้อความการชำระเงิน';

  @override
  String get sendPasteResponseLabel => 'วางการตอบกลับของผู้รับ';

  @override
  String get sendPasteResponseMissing => 'วางข้อความตอบกลับจากผู้รับ';

  @override
  String get slateFinishPayment => 'ทำการชำระเงินให้เสร็จ';

  @override
  String sendResultAutoCancel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'หากยังไม่สำเร็จหลัง $days วัน รายการจะยกเลิกเองและจำนวนนี้จะปลดล็อก หากต้องการหยุดก่อน ให้เปิดการชำระเงินแล้วแตะ ยกเลิกการชำระเงิน',
    );
    return '$_temp0';
  }

  @override
  String sendResultFeeChanged(String charged, String reviewed) {
    return 'ค่าธรรมเนียมที่เรียกเก็บคือ $charged ไม่ใช่ $reviewed ที่แสดงก่อนหน้า เพราะกระเป๋าเงินเลือกเหรียญใหม่ตอนส่ง';
  }

  @override
  String get sendResultNoteNotSaved =>
      'บันทึกโน้ตไม่สำเร็จ เพิ่มได้โดยเปิดการชำระเงิน';

  @override
  String get sendHelp => 'ความช่วยเหลือ';

  @override
  String get sendReviewTotal => 'รวม';

  @override
  String sendReviewSendButton(String amount) {
    return 'ส่ง $amount';
  }

  @override
  String get sendReviewEdit => 'แก้ไข';

  @override
  String get slateFileTitle => 'ไฟล์ชำระเงิน';

  @override
  String get slateWrongPayment =>
      'ไฟล์ตอบกลับนี้เป็นของการชำระเงินอื่น เปิดไฟล์ตอบกลับของการชำระเงินนี้';

  @override
  String get slateNotTransactionFile => 'ไฟล์นี้ไม่ใช่ไฟล์ชำระเงิน';

  @override
  String get slateRefusedNotSent =>
      'ไฟล์ตอบกลับนี้เป็นของการชำระเงินที่กระเป๋าเงินนี้ไม่ได้ส่ง ส่งไฟล์นี้กลับไปยังผู้ส่งไฟล์ชำระเงิน';

  @override
  String get slateRefusedAlready =>
      'การชำระเงินนี้ได้รับแล้วหรือยกเลิกแล้วในกระเป๋าเงินนี้ ขอไฟล์ชำระเงินใหม่จากผู้ส่ง';

  @override
  String get slateRefusedCancelled =>
      'การชำระเงินนี้ถูกยกเลิกในกระเป๋าเงินนี้แล้ว การตอบกลับจึงทำให้การชำระเงินเสร็จไม่ได้ หากต้องการชำระ ให้ส่งอีกครั้ง';

  @override
  String get slateReading => 'กำลังอ่านไฟล์';

  @override
  String get slateReadingQr => 'กำลังอ่านการชำระเงิน';

  @override
  String get slateFileTooLarge => 'ไฟล์นี้ใหญ่เกินกว่าจะเป็นไฟล์ชำระเงิน';

  @override
  String slatePostedHeadline(String amount) {
    return 'ส่งการชำระเงิน $amount เข้าเครือข่ายแล้ว';
  }

  @override
  String slatePostedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'จะแสดงเป็น สำเร็จ หลังการยืนยัน $count ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String slateRepeatedBody(String amount) {
    return 'คุณรับการชำระเงินนี้ไปแล้ว นี่จึงเป็นคำตอบเดิม ไม่ใช่การชำระเงินครั้งที่สอง $amount จะเข้าเมื่อผู้ส่งทำรายการให้เสร็จและรายการอยู่บนบล็อกเชน';
  }

  @override
  String slateIncomingResponse(String amount, String fee) {
    return 'การตอบกลับของผู้รับต่อการชำระเงิน $amount ของกระเป๋าเงินนี้ (ค่าธรรมเนียม $fee)';
  }

  @override
  String get slateIncomingResponseHint =>
      'ทำให้เสร็จเพื่อส่งการชำระเงินเข้าเครือข่าย';

  @override
  String slateHandOverFailed(String file) {
    return 'บันทึกหรือแชร์ $file ไม่สำเร็จ ลองอีกครั้ง';
  }

  @override
  String get slateSaveToDevice => 'บันทึกลงอุปกรณ์';

  @override
  String slateSaved(String file) {
    return 'บันทึก $file แล้ว';
  }

  @override
  String get slateSaveDialogTitle => 'บันทึกไฟล์ชำระเงิน';

  @override
  String get slateOpenDialogTitle => 'เปิดไฟล์ชำระเงิน';

  @override
  String get slateNotPostedTitle => 'ยังไม่อยู่บนเครือข่าย';

  @override
  String get slateNotPostedBody =>
      'การชำระเงินเสร็จแล้ว แต่เครือข่ายยังไม่รับ ส่งเข้าเครือข่ายอีกครั้งจากหน้าการชำระเงิน อย่าส่งการชำระเงินใหม่';

  @override
  String get slateOpenPayment => 'เปิดการชำระเงิน';

  @override
  String get scanQrTitle => 'สแกนโค้ด';

  @override
  String get scanQrHint => 'หันกล้องไปที่โค้ด QR ของผู้รับ';

  @override
  String get devicesScanHint =>
      'หันกล้องไปที่โค้ด QR บนอุปกรณ์อีกเครื่องของคุณ';

  @override
  String get scanPhraseFoundQr => 'โค้ด QR นี้มีวลีกู้คืน เก็บไว้เป็นความลับ';

  @override
  String get scanPhraseFoundPasted =>
      'นี่คือวลีกู้คืน จึงไม่ได้วางลงไป เก็บไว้เป็นความลับ';

  @override
  String get scanQrPhraseHint => 'หันกล้องไปที่โค้ด QR ของวลีกู้คืน';

  @override
  String get restoreScanNoPhrase => 'โค้ด QR นี้ไม่มีวลีกู้คืน';

  @override
  String get scanQrCameraDenied =>
      'การเข้าถึงกล้องปิดอยู่ อนุญาตได้ในการตั้งค่าของอุปกรณ์ หรือวางที่อยู่แทน';

  @override
  String get scanQrCameraFailed =>
      'เปิดกล้องไม่ได้ วางที่อยู่แทน หรือลองอีกครั้ง';

  @override
  String get scanQrTryAgain => 'ลองอีกครั้ง';

  @override
  String get scanQrBack => 'กลับ';

  @override
  String get qrShowReplyAsQr => 'แสดงคำตอบเป็น QR';

  @override
  String get qrShowTitlePayment => 'QR ชำระเงิน';

  @override
  String get qrShowTitleReply => 'QR คำตอบ';

  @override
  String get qrHiddenTitle => 'ซ่อนไว้จนกว่าคุณจะแสดง';

  @override
  String get qrHiddenBodyPayment =>
      'ใครสแกนก่อนก็รับการชำระเงินนี้ได้ แสดงให้เฉพาะผู้ที่คุณจะจ่ายให้เท่านั้น';

  @override
  String get qrShow => 'แสดงโค้ด QR';

  @override
  String get qrShowAgain => 'แสดงอีกครั้ง';

  @override
  String get qrHide => 'ซ่อน';

  @override
  String qrCountdownLabel(int seconds) {
    return 'จะแสดงในอีก $seconds';
  }

  @override
  String qrPartOf(int part, int count) {
    return 'ส่วนที่ $part จาก $count';
  }

  @override
  String qrSecondsLeft(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'เหลืออีก $seconds วินาที',
    );
    return '$_temp0';
  }

  @override
  String get qrHoldHint => 'หันกล้องของอุปกรณ์อีกเครื่องมาที่โค้ดนี้';

  @override
  String get qrSecureLine => 'หน้าจอนี้ปิดการจับภาพหน้าจอ';

  @override
  String qrTimedOutTitle(int seconds) {
    return 'ซ่อนหลัง $seconds วินาที';
  }

  @override
  String get qrTimedOutBody => 'แสดงอีกครั้งเมื่ออุปกรณ์อีกเครื่องพร้อม';

  @override
  String get qrAwayTitle => 'ซ่อนไว้ขณะแอปไม่ได้อยู่บนหน้าจอ';

  @override
  String get qrAwayBody => 'โค้ดจะซ่อนทุกครั้งที่แอปออกจากหน้าจอ';

  @override
  String qrSemanticsPayment(String state) {
    return 'โค้ด QR ชำระเงิน, $state';
  }

  @override
  String qrSemanticsReply(String state) {
    return 'โค้ด QR คำตอบ, $state';
  }

  @override
  String get qrStateHidden => 'ซ่อนอยู่';

  @override
  String get qrStateShowing => 'แสดงอยู่';

  @override
  String get qrScanPayment => 'สแกน QR ชำระเงิน';

  @override
  String get qrScanReply => 'สแกนคำตอบ';

  @override
  String get qrScanAimPayment => 'หันกล้องไปที่โค้ดบนอุปกรณ์อีกเครื่อง';

  @override
  String get qrScanSteady => 'ถือให้นิ่ง หรือขยับเข้าไปใกล้อีกนิด';

  @override
  String get qrScanGot => 'อ่านโค้ดแล้ว';

  @override
  String qrScanCount(int got, int count) {
    return '$got จาก $count';
  }

  @override
  String get qrScanCountLabel => 'ส่วนที่อ่านแล้ว';

  @override
  String get qrScanNotPayment =>
      'นี่ไม่ใช่โค้ดชำระเงิน สแกนโค้ดชำระเงินบนอุปกรณ์อีกเครื่อง';

  @override
  String get qrScanNotReply =>
      'นี่ไม่ใช่โค้ดคำตอบ สแกนโค้ดคำตอบบนอุปกรณ์อีกเครื่อง';

  @override
  String get qrScanOtherPayment =>
      'โค้ดนี้เป็นของการชำระเงินอื่น กำลังเริ่มใหม่';

  @override
  String get qrScanTorch => 'ไฟฉาย';

  @override
  String qrScanZoom(String factor) {
    return 'ซูม $factor×';
  }

  @override
  String get qrScanCameraDenied =>
      'การเข้าถึงกล้องปิดอยู่ อนุญาตได้ในการตั้งค่าของอุปกรณ์ หรือเปิดไฟล์แทน';

  @override
  String get qrScanCameraFailed =>
      'เปิดกล้องไม่ได้ ลองอีกครั้ง หรือเปิดไฟล์แทน';

  @override
  String get qrScanOpenSettings => 'เปิดการตั้งค่า';

  @override
  String get qrScanOpenFileInstead => 'เปิดไฟล์แทน';

  @override
  String get qrScanAgain => 'สแกนอีกครั้ง';

  @override
  String get slateWrongPaymentQr =>
      'คำตอบนี้เป็นของการชำระเงินอื่น สแกนคำตอบของการชำระเงินนี้';

  @override
  String get slateScannedReplyTitle => 'คำตอบที่สแกน';

  @override
  String get slateAcceptedHeadlineQr => 'รับแล้ว แสดงคำตอบให้ผู้ส่ง';

  @override
  String get methodQr => 'ชำระด้วย QR';

  @override
  String get methodArtCaptionQr => 'พบหน้า';

  @override
  String get methodSendQrTitle => 'สำหรับอุปกรณ์ที่อยู่ข้างคุณ';

  @override
  String get methodSendQrLine =>
      'แสดงโค้ดบนหน้าจอนี้ แล้วใช้กล้องสแกนโค้ดคำตอบ';

  @override
  String get methodReceiveQrTitle => 'สแกนหน้าจอของผู้จ่าย';

  @override
  String get methodReceiveQrLine =>
      'รับการชำระเงิน แล้วแสดงโค้ดคำตอบด้วยวิธีเดียวกัน';

  @override
  String get receiveQrTitle => 'อยู่ข้างอุปกรณ์อีกเครื่องไหม?';

  @override
  String get receiveQrBody =>
      'หรือขอจำนวนที่ต้องการ แล้วแสดงเป็นโค้ด QR ให้ผู้จ่ายสแกน';

  @override
  String get advTransactionFiles => 'โดยตรง · โอนไฟล์';

  @override
  String get sendMakeQr => 'สร้าง QR ชำระเงิน';

  @override
  String sendQrPinReason(String amount) {
    return 'ใส่ PIN เพื่อสร้าง QR ชำระเงินจำนวน $amount';
  }

  @override
  String get sendQrHint => 'แสดงโค้ดให้อุปกรณ์ของผู้รับ แล้วสแกนคำตอบ';

  @override
  String get sendCancelRuleQr => 'ยกเลิกได้จนกว่าจะสแกนคำตอบ';

  @override
  String get qrStatusSendHidden => 'แสดงให้ผู้รับดู';

  @override
  String get qrStatusSendShowing => 'รอผู้รับสแกน จากนั้นสแกนคำตอบ';

  @override
  String get qrStatusHiddenAgain => 'ซ่อนอยู่';

  @override
  String get qrStatusReplyHidden => 'ซ่อนอยู่';

  @override
  String get qrStatusReplyShowing => 'รอผู้ส่งสแกน';

  @override
  String get qrStatusReceivedWaiting =>
      'ได้รับการชำระเงินแล้ว รอผู้ส่งสแกนและส่งเข้าเครือข่าย';

  @override
  String qrStatusPosted(int got, int target) {
    return 'ส่งเข้าเครือข่ายแล้ว กำลังยืนยัน $got/$target';
  }

  @override
  String get qrStatusReceived => 'ได้รับแล้ว';

  @override
  String qrScanProgress(int got, int count) {
    return 'สแกนแล้ว $got จาก $count ให้โค้ดอยู่ในกรอบ';
  }

  @override
  String get qrScanReplyScanned => 'สแกนคำตอบแล้ว';

  @override
  String get qrScanPosting => 'สแกนคำตอบแล้ว กำลังส่งเข้าเครือข่าย…';

  @override
  String get qrScanPosted => 'ส่งเข้าเครือข่ายแล้ว';

  @override
  String get contactsTitle => 'ผู้ติดต่อ';

  @override
  String get contactsPickTitle => 'เลือกผู้ติดต่อ';

  @override
  String get contactsAdd => 'เพิ่มผู้ติดต่อ';

  @override
  String get contactsNameMissing => 'ใส่ชื่อ';

  @override
  String contactsDeleteTitle(String name) {
    return 'ลบ $name ไหม?';
  }

  @override
  String get contactsDeleteBody =>
      'ที่อยู่นี้จะถูกลบออกจากผู้ติดต่อ การชำระเงินที่ผ่านมาไม่ได้รับผลกระทบ';

  @override
  String get contactsKeep => 'เก็บไว้';

  @override
  String get contactsEditTitle => 'แก้ไขผู้ติดต่อ';

  @override
  String get contactsNewTitle => 'ผู้ติดต่อใหม่';

  @override
  String get contactsDeleteTooltip => 'ลบผู้ติดต่อ';

  @override
  String get contactsNameLabel => 'ชื่อ';

  @override
  String contactsDuplicate(String name) {
    return 'ที่อยู่นี้บันทึกไว้แล้วในชื่อ $name';
  }

  @override
  String get contactsNoteLabel => 'โน้ต (ไม่บังคับ)';

  @override
  String get contactsSave => 'บันทึกผู้ติดต่อ';

  @override
  String get contactsAddressMissing => 'ใส่ที่อยู่';

  @override
  String contactsUrlIncomplete(String example) {
    return 'ใส่ URL ของกระเป๋าเงินแบบเต็ม เช่น $example';
  }

  @override
  String get contactsAddressInvalidAny =>
      'ที่อยู่ไม่ถูกต้อง ใช้ที่อยู่ Epicbox (es5x…@เซิร์ฟเวอร์) ที่อยู่ลิงก์ (https://…) ที่อยู่ onion (….onion) หรือลิงก์ epic1 (epic:epic1…)';

  @override
  String get settingsTitle => 'การตั้งค่า';

  @override
  String get settingsSectionDisplay => 'การแสดงผล';

  @override
  String get settingsCurrency => 'สกุลเงิน';

  @override
  String settingsCurrencyWithCode(String name, String code) {
    return '$name ($code)';
  }

  @override
  String get settingsShowPrices => 'แสดงราคา';

  @override
  String get settingsTheme => 'ธีม';

  @override
  String get settingsThemeSystem => 'ระบบ';

  @override
  String get settingsThemeLight => 'สว่าง';

  @override
  String get settingsThemeDark => 'มืด';

  @override
  String get settingsPricesOnNotice =>
      'ราคามาจาก BT Labs กระเป๋าเงินดาวน์โหลดรายการราคาทั้งหมด สกุลเงินที่เลือกจึงอยู่บนอุปกรณ์นี้เท่านั้น';

  @override
  String get settingsSectionSecurity => 'ความปลอดภัย';

  @override
  String get settingsChangePin => 'เปลี่ยน PIN';

  @override
  String get settingsBiometricsOff => 'ปิดการปลดล็อกด้วยไบโอเมตริกแล้ว';

  @override
  String get settingsBiometricsFailed =>
      'ตั้งค่าการปลดล็อกด้วยไบโอเมตริกไม่สำเร็จ';

  @override
  String get settingsBiometricsPinReason =>
      'ใส่ PIN เพื่อเปิดการปลดล็อกด้วยไบโอเมตริก';

  @override
  String get settingsAutoLock => 'ล็อกอัตโนมัติ';

  @override
  String get settingsBackupPhrase => 'สำรองวลีกู้คืน';

  @override
  String get settingsPhraseConfirmed => 'ยืนยันวลีกู้คืนแล้ว';

  @override
  String get settingsSectionHistory => 'ข้อมูลกระเป๋าเงิน';

  @override
  String get settingsExportHistory => 'ส่งออกข้อมูลกระเป๋าเงิน';

  @override
  String get settingsSectionWallet => 'กระเป๋าเงินนี้';

  @override
  String get settingsContacts => 'ผู้ติดต่อ';

  @override
  String get settingsInvoices => 'ใบแจ้งหนี้';

  @override
  String get settingsRescan => 'ตรวจยอดใหม่';

  @override
  String get settingsRescanFinished => 'ตรวจยอดใหม่แล้ว';

  @override
  String get settingsRescanTitle => 'ตรวจยอดใหม่';

  @override
  String get settingsRescanBody =>
      'ตรวจบล็อกเชนอีกครั้งเพื่อหาเหรียญของกระเป๋าเงินนี้';

  @override
  String get settingsRescanButton => 'ตรวจใหม่';

  @override
  String get settingsRescanMoreOptions => 'ตัวเลือกเพิ่มเติม';

  @override
  String get settingsDeleteWallet => 'ลบกระเป๋าเงิน';

  @override
  String get settingsDeleteDuringScan => 'รอให้การสแกนเสร็จก่อนลบกระเป๋าเงิน';

  @override
  String get settingsDeletePinReason => 'ใส่ PIN เพื่อลบกระเป๋าเงินนี้';

  @override
  String get settingsDeleteTitle => 'ลบกระเป๋าเงินนี้ไหม?';

  @override
  String get settingsDeleteBody =>
      'กระเป๋าเงิน ประวัติ และ PIN จะถูกลบออกจากอุปกรณ์นี้ กู้คืนได้ด้วยวลีกู้คืน';

  @override
  String get settingsDeleteHavePhrase => 'จดวลีกู้คืนไว้แล้ว';

  @override
  String get settingsDeleteConfirmWord => 'ลบ';

  @override
  String settingsDeleteTypeToConfirm(String word) {
    return 'พิมพ์ “$word” เพื่อยืนยัน';
  }

  @override
  String get settingsDeleteKeep => 'เก็บกระเป๋าเงินไว้';

  @override
  String get settingsDeleteConfirm => 'ลบกระเป๋าเงิน';

  @override
  String get settingsSectionAbout => 'เกี่ยวกับ';

  @override
  String get settingsVersion => 'เวอร์ชัน';

  @override
  String get settingsAboutNetwork => 'เครือข่าย';

  @override
  String get settingsCheckUpdates => 'ตรวจหาอัปเดต';

  @override
  String settingsUpdatesFrom(String store) {
    return 'การอัปเดตมาจาก $store';
  }

  @override
  String get settingsHelp => 'ความช่วยเหลือ';

  @override
  String get settingsSendFeedback => 'รายงานปัญหา';

  @override
  String get settingsSourceCode => 'ซอร์สโค้ด';

  @override
  String get settingsPrivacyPolicy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get settingsLicences => 'สัญญาอนุญาต';

  @override
  String get licencesFlutter =>
      'Flutter และแพ็กเกจ Dart: BSD 3-Clause และสัญญาอนุญาตแบบผ่อนปรนที่คล้ายกัน';

  @override
  String get licencesLepic =>
      'LEPIC ไลบรารีกระเป๋าเงิน Epic Cash: Apache-2.0 พร้อม Epic Cash secp256k1-zkp fork (CC0) และ Rust crate ภายใต้ MIT หรือ Apache-2.0 รวมถึง tokio, rustls, rusqlite และ blake2';

  @override
  String get licencesTor =>
      'Tor: GNU General Public License เวอร์ชัน 3 แหล่งซอร์สโค้ดระบุไว้ด้านล่าง';

  @override
  String get licencesFonts =>
      'ฟอนต์ Montserrat, JetBrains Mono, Geist, Geist Mono และ Noto Sans Thai: SIL Open Font License 1.1';

  @override
  String get licencesFull => 'ข้อความสัญญาอนุญาตทั้งหมด';

  @override
  String licencesPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'สัญญาอนุญาต $count ฉบับ',
    );
    return '$_temp0';
  }

  @override
  String get settingsCopyLink => 'คัดลอกลิงก์';

  @override
  String get settingsPinTitle => 'เปลี่ยน PIN';

  @override
  String get settingsPinEnterCurrent => 'ใส่ PIN ปัจจุบัน';

  @override
  String get settingsPinCurrentLabel => 'PIN ปัจจุบัน';

  @override
  String settingsPinChooseNew(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: 'ตั้ง PIN ใหม่ $digits หลัก',
    );
    return '$_temp0';
  }

  @override
  String get settingsPinChanged => 'เปลี่ยน PIN แล้ว';

  @override
  String get settingsPinChangedBiometricsOff =>
      'เปลี่ยน PIN แล้ว การปลดล็อกด้วยไบโอเมตริกปิดอยู่ เปิดอีกครั้งได้ด้านล่าง';

  @override
  String get helpTitle => 'ความช่วยเหลือ';

  @override
  String get feedbackTitle => 'รายงานปัญหา';

  @override
  String get feedbackIntro => 'อธิบายสิ่งที่ผิดพลาดหรือสิ่งที่ควรปรับปรุง';

  @override
  String get feedbackMessageLabel => 'เกิดอะไรขึ้น';

  @override
  String get feedbackMessageMissing => 'เขียนสั้นๆ ว่าเกิดอะไรขึ้น';

  @override
  String get feedbackAttachLogs => 'แนบบันทึก';

  @override
  String get feedbackAttachLogsHint =>
      'ส่วนล่าสุดของบันทึกแอป ไม่รวมวลีกู้คืน PIN และข้อมูลลับอื่นๆ';

  @override
  String get feedbackPreviewButton => 'สิ่งที่จะส่ง';

  @override
  String get feedbackSend => 'ส่ง';

  @override
  String get feedbackShareOrSaveInstead => 'แชร์หรือบันทึก';

  @override
  String get feedbackFileExplanation =>
      'ความคิดเห็นจะถูกสร้างเป็นไฟล์ข้อความ แชร์หรือบันทึกไว้ได้';

  @override
  String get feedbackShareOrSave => 'แชร์หรือบันทึก';

  @override
  String get feedbackShareHint => 'ส่งไฟล์ให้แอปอื่น';

  @override
  String get feedbackSaveToDevice => 'บันทึกลงอุปกรณ์';

  @override
  String get feedbackSaveDialogTitle => 'บันทึกความคิดเห็น';

  @override
  String feedbackSavedFile(String name) {
    return 'บันทึก $name แล้ว';
  }

  @override
  String get feedbackSent => 'ส่งความคิดเห็นแล้ว ขอบคุณ';

  @override
  String get feedbackThanks => 'ขอบคุณสำหรับความคิดเห็น';

  @override
  String feedbackServerAnswered(int status) {
    return 'เซิร์ฟเวอร์รับความคิดเห็นตอบกลับ $status';
  }

  @override
  String get feedbackServerNoAnswer => 'เซิร์ฟเวอร์รับความคิดเห็นไม่ตอบสนอง';

  @override
  String get feedbackServerUnreachable =>
      'เชื่อมต่อเซิร์ฟเวอร์รับความคิดเห็นไม่ได้';

  @override
  String get feedbackPreviewTitle => 'สิ่งที่จะส่ง';

  @override
  String get settingsSectionPrivacy => 'ความเป็นส่วนตัว';

  @override
  String get settingsSectionPrivacyNetwork => 'ความเป็นส่วนตัวและเครือข่าย';

  @override
  String get settingsSectionNetworkPrivacy => 'เครือข่ายและความเป็นส่วนตัว';

  @override
  String get netPageServers => 'เซิร์ฟเวอร์';

  @override
  String get settingsSectionHelpFeedback => 'ความช่วยเหลือ';

  @override
  String get settingsExperimentTag => 'ทดลอง';

  @override
  String get settingsStateBackUp => 'สำรองวลีกู้คืน';

  @override
  String get settingsStateNotBackedUp => 'ยังไม่ได้สำรอง';

  @override
  String settingsStateJoin(String a, String b) {
    return '$a · $b';
  }

  @override
  String get settingsUseStatusSiteSubtitle =>
      'แสดงว่าโหนดและเซิร์ฟเวอร์ Epicbox ใดออนไลน์อยู่ จากรายการสาธารณะบน status.btlabs.uk';

  @override
  String get txStepStarted => 'เริ่มการชำระเงินแล้ว';

  @override
  String get txStepAccepted => 'ผู้รับลงนามแล้ว';

  @override
  String get txStepPosted => 'ส่งเข้าเครือข่ายแล้ว';

  @override
  String get txStepConfirming => 'กำลังยืนยัน';

  @override
  String get txStepConfirmed => 'ยืนยันแล้ว';

  @override
  String get txStepArrived => 'การชำระเงินมาถึงแล้ว';

  @override
  String get txStepSenderFinished => 'ลงนามและส่งคืนแล้ว';

  @override
  String get fileHelpTitle => 'ไฟล์ชำระเงินทำงานอย่างไร';

  @override
  String get fileHelpYou => 'คุณ';

  @override
  String get fileHelpFriend => 'เพื่อน';

  @override
  String get fileHelpSendStep1 => 'คุณสร้างไฟล์ชำระเงิน';

  @override
  String get fileHelpSendStep2 =>
      'ส่งไฟล์ให้ผู้รับด้วยวิธีใดก็ได้ เช่น แอปแชตหรือแฟลชไดรฟ์ USB';

  @override
  String get fileHelpSendStep3 => 'ผู้รับเปิดไฟล์แล้วส่งไฟล์ตอบกลับมา';

  @override
  String get fileHelpSendStep4 =>
      'คุณเปิดไฟล์ตอบกลับ แล้วการชำระเงินก็ถูกส่งไป';

  @override
  String get fileHelpReceiveStep1 => 'ผู้ส่งสร้างไฟล์ชำระเงิน';

  @override
  String get fileHelpReceiveStep2 =>
      'ไฟล์มาถึงด้วยวิธีใดก็ได้ เช่น แอปแชตหรือแฟลชไดรฟ์ USB';

  @override
  String get fileHelpReceiveStep3 =>
      'เปิดไฟล์ในกระเป๋าเงินนี้แล้วส่งไฟล์ตอบกลับไป';

  @override
  String get fileHelpReceiveStep4 =>
      'ผู้ส่งเปิดไฟล์ตอบกลับ แล้วการชำระเงินก็ถูกส่งไป';

  @override
  String fileHelpStepOf(int step, int count) {
    return 'ขั้นตอน $step จาก $count';
  }

  @override
  String get fileHelpPause => 'หยุดภาพเคลื่อนไหวชั่วคราว';

  @override
  String get fileHelpPlay => 'เล่นภาพเคลื่อนไหว';

  @override
  String get postWayTitle => 'ส่งการชำระเงินเข้าเครือข่าย';

  @override
  String get postWayStem => 'เงียบก่อน';

  @override
  String get postWayFluff => 'ทันที';

  @override
  String get postWayStemText =>
      'ส่งต่อจากโหนดหนึ่งไปอีกโหนดก่อน แล้วจึงประกาศให้ทุกโหนดรู้ ซ่อนว่าเริ่มจากโหนดใด อาจยืนยันช้ากว่าเล็กน้อย';

  @override
  String get postWayFluffText =>
      'ประกาศให้ทุกโหนดรู้ทันที อาจยืนยันได้เร็วกว่าเล็กน้อย บอกได้ง่ายกว่าว่าเริ่มจากโหนดใด';

  @override
  String get postWayLine => 'วิธีส่งการชำระเงินที่เสร็จแล้วเข้าเครือข่าย';

  @override
  String get postWayHint =>
      'วิธีส่งการชำระเงินที่เสร็จแล้วเข้าเครือข่าย เงียบก่อน จะส่งต่อจากโหนดหนึ่งไปอีกโหนด แล้วจึงประกาศ ทันที จะประกาศให้ทุกโหนดรู้ทันที';

  @override
  String get postWayHelpOpen => 'การส่งเข้าเครือข่ายทำงานอย่างไร';

  @override
  String get postWayHelpTitle => 'การชำระเงินไปถึงเครือข่ายอย่างไร';

  @override
  String get postWayPicShow => 'แสดงในภาพ';

  @override
  String get postWayPicStemHops => 'ส่งต่ออย่างเงียบๆ ทีละโหนด';

  @override
  String get postWayPicStemSpread =>
      'จากนั้นโหนดที่มีวงกลมจะประกาศให้ทุกโหนดรู้';

  @override
  String get postWayPicFluffSpread =>
      'โหนดของกระเป๋าเงินประกาศให้ทุกโหนดรู้ทันที';

  @override
  String get postWayPicStemStill =>
      'ส่งต่ออย่างเงียบๆ แล้วโหนดที่มีวงกลมจึงประกาศ';

  @override
  String get postWayPicWallet => 'กระเป๋าเงิน';

  @override
  String get postWayPicStemA11y =>
      'ภาพ: การชำระเงินไปจากกระเป๋าเงินถึงโหนดของกระเป๋าเงิน ผ่านสามโหนดทีละโหนด แล้วโหนดสุดท้ายประกาศให้ทุกโหนดรู้';

  @override
  String get postWayPicFluffA11y =>
      'ภาพ: การชำระเงินไปจากกระเป๋าเงินถึงโหนดของกระเป๋าเงิน แล้วโหนดนั้นประกาศให้ทุกโหนดรู้ทันที';

  @override
  String get sendStepAmount => 'จำนวน';

  @override
  String get sendStepReview => 'ตรวจสอบ';

  @override
  String get sendHowItWorks => 'ทำงานอย่างไร';

  @override
  String get sendAddressMissing => 'ใส่ที่อยู่';

  @override
  String get sendAddressIncomplete => 'ที่อยู่นี้ดูเหมือนไม่ครบ';

  @override
  String get sendAddressNotEpic => 'นี่ไม่ใช่ที่อยู่ Epicbox';

  @override
  String get sendNewRecipient => 'ผู้รับใหม่';

  @override
  String get sendSaveContact => 'บันทึกเป็นผู้ติดต่อ';

  @override
  String get sendRecent => 'ล่าสุด';

  @override
  String sendTo(String who) {
    return 'ถึง $who';
  }

  @override
  String get sendAddNote => 'เพิ่มข้อความ';

  @override
  String get sendNoteLabel => 'ข้อความ';

  @override
  String get sendNoteHelper => 'ผู้รับเห็นข้อความนี้';

  @override
  String get sendReviewMessageKept =>
      'ผู้รับเห็นข้อความนี้ และจะเก็บสำเนาไว้เป็นโน้ตส่วนตัว';

  @override
  String get sendNetworkFee => 'ค่าธรรมเนียมเครือข่าย';

  @override
  String get sendChecking => 'กำลังตรวจสอบ…';

  @override
  String get sendReady => 'พร้อมส่ง';

  @override
  String get sendNodeDown => 'เชื่อมต่อเครือข่ายไม่ได้ในขณะนี้';

  @override
  String sendRelayDown(String relay) {
    return 'เซิร์ฟเวอร์ Epicbox ของผู้รับ ($relay) ไม่ตอบสนอง';
  }

  @override
  String get sendPayWithFile => 'ชำระด้วยไฟล์แทน';

  @override
  String get sendAnyway => 'ส่งต่อไป';

  @override
  String sendTrackWaitingFor(String name) {
    return 'รอกระเป๋าเงินของ $name';
  }

  @override
  String get sendTrackIfNot => 'หากไม่เสร็จเลยจะเป็นอย่างไร?';

  @override
  String get sendTrackCancelled => 'การชำระเงินนี้ถูกยกเลิกแล้ว';

  @override
  String get sendNoCoins => 'ยังไม่มีเหรียญให้ส่ง';

  @override
  String get sendFileTitle => 'โดยตรง · โอนไฟล์';

  @override
  String get sendMakeFile => 'สร้างไฟล์ชำระเงิน';

  @override
  String sendFileOnHold(String amount) {
    return 'ล็อก $amount';
  }

  @override
  String get sendFileWaitingReply => 'รอไฟล์ตอบกลับ';

  @override
  String get sendOpenReply => 'เปิดไฟล์ตอบกลับ';

  @override
  String get handshakeRequest => 'ใบแจ้งหนี้';

  @override
  String get handshakeYou => 'กระเป๋าเงินนี้';

  @override
  String get handshakeThem => 'กระเป๋าเงินอีกฝ่าย';

  @override
  String get handshakeNetwork => 'เครือข่าย';

  @override
  String get handshakePay1 =>
      'กระเป๋าเงินนี้ส่งการชำระเงินไปยังเซิร์ฟเวอร์ Epicbox เหรียญถูกล็อก';

  @override
  String get handshakePay2 =>
      'เซิร์ฟเวอร์ส่งต่อ กระเป๋าเงินของผู้รับเพิ่มส่วนของตนและลงนาม';

  @override
  String get handshakeFinish =>
      'กระเป๋าเงินนี้ทำการชำระเงินให้เสร็จและส่งเข้าเครือข่าย';

  @override
  String get handshakeConfirm => 'เครือข่ายยืนยันรายการ';

  @override
  String get handshakeReq1 =>
      'กระเป๋าเงินนี้ส่งใบแจ้งหนี้ไปยังเซิร์ฟเวอร์ Epicbox';

  @override
  String get handshakeReq2 =>
      'เซิร์ฟเวอร์ส่งต่อ เมื่อผู้จ่ายอนุมัติ กระเป๋าเงินของผู้จ่ายจะเพิ่มเหรียญและลงนาม';

  @override
  String get handshakeRelay => 'เซิร์ฟเวอร์ Epicbox';

  @override
  String get handshakeFile => 'โอนไฟล์';

  @override
  String get handshakeBack =>
      'กระเป๋าเงินอีกฝ่ายส่งกลับไปยังเซิร์ฟเวอร์ Epicbox';

  @override
  String get handshakeRelayBack => 'เซิร์ฟเวอร์ส่งกลับมายังกระเป๋าเงินนี้';

  @override
  String get handshakeFile1 =>
      'กระเป๋าเงินนี้บันทึกไฟล์ชำระเงิน ส่งไฟล์ให้ผู้รับด้วยแอปใดก็ได้';

  @override
  String get handshakeFile2 =>
      'กระเป๋าเงินของผู้รับเปิดไฟล์ เพิ่มส่วนของตน ลงนาม และบันทึกไฟล์ตอบกลับ';

  @override
  String get handshakeFile3 => 'ผู้รับส่งไฟล์ตอบกลับคืนมา';

  @override
  String get handshakeFile4 => 'เปิดไฟล์ตอบกลับในกระเป๋าเงินนี้';

  @override
  String get handshakePrevious => 'ขั้นตอนก่อนหน้า';

  @override
  String get handshakeLink1 =>
      'กระเป๋าเงินนี้ส่งการชำระเงินตรงไปยังกระเป๋าเงินของผู้รับผ่านอินเทอร์เน็ตหรือ Tor เหรียญถูกล็อก';

  @override
  String get handshakeLink2 =>
      'กระเป๋าเงินของผู้รับเพิ่มส่วนของตน ลงนาม และตอบในการเชื่อมต่อเดียวกัน';

  @override
  String get handshakeQr1 => 'กระเป๋าเงินนี้แสดงโค้ด';

  @override
  String get handshakeQr2 => 'กระเป๋าเงินของผู้รับสแกนโค้ด';

  @override
  String get handshakeQr3 => 'กระเป๋าเงินของผู้รับแสดงโค้ดคำตอบ';

  @override
  String get handshakeQr4 => 'คุณสแกนโค้ดนั้น';

  @override
  String get handshakeQr5 => 'กระเป๋าเงินนี้ส่งรายการเข้าเครือข่าย';

  @override
  String get handshakeQrR1 => 'กระเป๋าเงินของผู้จ่ายแสดงโค้ด';

  @override
  String get handshakeQrR2 => 'กระเป๋าเงินนี้สแกนโค้ด';

  @override
  String get handshakeQrR3 => 'กระเป๋าเงินนี้แสดงโค้ดคำตอบ';

  @override
  String get handshakeQrR4 => 'ผู้จ่ายสแกนโค้ดนั้น';

  @override
  String get handshakeQrR5 => 'กระเป๋าเงินของผู้จ่ายส่งรายการเข้าเครือข่าย';

  @override
  String get handshakeNext => 'ขั้นตอนถัดไป';

  @override
  String sendRelayRefused(int days, String relay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'เซิร์ฟเวอร์ Epicbox ของผู้รับ ($relay) ปฏิเสธรายการ จำนวนนี้ยังคงถูกล็อกจนกว่าจะยกเลิก หรือไม่เกิน $days วัน',
    );
    return '$_temp0';
  }

  @override
  String sendRelayRefusedLost(String relay) {
    return 'เซิร์ฟเวอร์ Epicbox ของผู้รับ ($relay) ปฏิเสธรายการ ตรวจสอบที่ กระเป๋าเงิน ก่อนส่งอีกครั้ง';
  }

  @override
  String sendRelayRefusedNothing(String relay) {
    return 'เซิร์ฟเวอร์ Epicbox ของผู้รับ ($relay) ปฏิเสธรายการ ไม่ได้ส่งสิ่งใด';
  }

  @override
  String sendMailboxRefused(int days, String relay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'กล่องข้อความ $relay ปฏิเสธรายการ จำนวนนี้ยังคงถูกล็อกจนกว่าจะยกเลิก หรือไม่เกิน $days วัน',
    );
    return '$_temp0';
  }

  @override
  String sendMailboxRefusedLost(String relay) {
    return 'กล่องข้อความ $relay ปฏิเสธรายการ ตรวจสอบที่ กระเป๋าเงิน ก่อนส่งอีกครั้ง';
  }

  @override
  String sendMailboxRefusedNothing(String relay) {
    return 'กล่องข้อความ $relay ปฏิเสธรายการ ไม่ได้ส่งสิ่งใด';
  }

  @override
  String sendRefusedWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เซิร์ฟเวอร์ขอให้รอ $count วินาทีก่อนลองอีกครั้ง',
    );
    return '$_temp0';
  }

  @override
  String sendRefusedWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เซิร์ฟเวอร์ขอให้รอ $count นาทีก่อนลองอีกครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get sendCancelAndFile => 'ยกเลิกแล้วชำระด้วยไฟล์';

  @override
  String get sendLeaveIt => 'ปล่อยไว้ก่อน';

  @override
  String get sendSending => 'กำลังส่ง…';

  @override
  String trackStepDone(String step) {
    return '$step เสร็จแล้ว';
  }

  @override
  String trackStepNow(String step) {
    return '$step กำลังดำเนินการ';
  }

  @override
  String trackStepLater(String step) {
    return '$step ภายหลัง';
  }

  @override
  String balanceLineOnHold(String amount) {
    return 'ล็อก $amount';
  }

  @override
  String balanceLineComingIn(String amount) {
    return '+$amount กำลังเข้า';
  }

  @override
  String get receiveTorAddressLabel => 'ที่อยู่ ลิงก์ · Tor';

  @override
  String get receiveTorQrLabel => 'โค้ด QR ของที่อยู่ Tor ของกระเป๋าเงินนี้';

  @override
  String get torStateOff => 'ปิดการรับผ่าน Tor อยู่';

  @override
  String torStateStarting(int percent) {
    return 'กำลังเชื่อมต่อ Tor… $percent%';
  }

  @override
  String get torStatePublishing => 'กำลังเผยแพร่ที่อยู่ Tor ของกระเป๋าเงินนี้…';

  @override
  String get torStateReady => 'เปิดการรับผ่าน Tor อยู่';

  @override
  String torStateNotReachable(String reason) {
    return 'ยังเข้าถึงที่อยู่ Tor ของกระเป๋าเงินนี้ไม่ได้ $reason';
  }

  @override
  String get torFailureMissing => 'แอปนี้ไม่มี Tor';

  @override
  String get torFailureStart => 'Tor ไม่เริ่มทำงาน';

  @override
  String get torFailureNetwork => 'Tor เชื่อมต่อไม่ได้ ลองอีกครั้ง หรือปิด Tor';

  @override
  String get torFailureClock =>
      'นาฬิกาของอุปกรณ์ไม่ถูกต้อง Tor ต้องใช้เวลาที่ถูกต้อง';

  @override
  String get torFailureListener => 'กระเป๋าเงินเปิดที่อยู่ Tor ไม่ได้';

  @override
  String get torFailureStopped => 'Tor หยุดทำงาน';

  @override
  String get torFailurePublish => 'เผยแพร่ที่อยู่ Tor ไม่ได้';

  @override
  String get torFailureKeys => 'Tor ไม่ยอมรับคีย์ที่อยู่ของกระเป๋าเงิน';

  @override
  String get sendOnionIncomplete =>
      'ที่อยู่ Tor ไม่ครบ คัดลอกจากผู้รับอีกครั้ง';

  @override
  String get sendTorUnavailable =>
      'แอปนี้ส่งผ่าน Tor ไม่ได้ จึงชำระไปยังที่อยู่ Tor ที่นี่ไม่ได้';

  @override
  String get sendOverTor => 'ผ่าน Tor';

  @override
  String get sendTorReady => 'พร้อมส่งผ่าน Tor';

  @override
  String get sendTorReaching =>
      'กำลังติดต่อกระเป๋าเงินของผู้รับผ่าน Tor… เปิดแอปไว้';

  @override
  String sendTorNotReached(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'ติดต่อกระเป๋าเงินของผู้รับผ่าน Tor ไม่ได้ จำนวนนี้ยังคงถูกล็อกจนกว่าจะยกเลิก หรือไม่เกิน $days วัน',
    );
    return '$_temp0';
  }

  @override
  String get sendTorTryEpicbox =>
      'Epicbox ส่งการชำระเงินได้แม้กระเป๋าเงินของผู้รับออฟไลน์อยู่';

  @override
  String sendTorNothingSent(String reason) {
    return '$reason ไม่ได้ส่งสิ่งใด';
  }

  @override
  String get sendTryAgain => 'ลองอีกครั้ง';

  @override
  String get sendCancelPayment => 'ยกเลิกการชำระเงิน';

  @override
  String get homeWalletBalance => 'ยอดคงเหลือ';

  @override
  String get homeTileWaitingSender => 'รอผู้ส่ง';

  @override
  String get homeTileLocked => 'ล็อกในการส่ง';

  @override
  String get homeTileTotal => 'รวม';

  @override
  String get tourPhoneSemantics => 'ทัวร์กระเป๋าเงิน';

  @override
  String tourPhoneCounter(int current, int total) {
    return '$current จาก $total';
  }

  @override
  String get tourPhoneSkip => 'ข้ามทัวร์';

  @override
  String get tourPhoneBack => 'ย้อนกลับ';

  @override
  String get tourPhoneNext => 'ถัดไป';

  @override
  String get tourPhoneWalletTitle => 'กระเป๋าเงิน';

  @override
  String get tourPhoneWalletText =>
      'ยอดคงเหลือ พร้อมการส่งและการรับ สถานะที่มุมขวาบนแสดงการเชื่อมต่อ แตะเพื่อดูโหนด กล่องข้อความ และ Tor การชำระเงินล่าสุดอยู่ด้านล่าง';

  @override
  String get tourPhoneSendTitle => 'ส่ง';

  @override
  String get tourPhoneSendText =>
      'วางหรือสแกนที่อยู่หรือลิงก์ หรือเลือกผู้ติดต่อ หากไม่มีที่อยู่ จ่ายแบบพบหน้าด้วยโค้ด QR วิธีอื่น: การตั้งค่า › การชำระเงิน จะมีการตรวจสอบก่อนส่ง';

  @override
  String get tourPhoneReceiveTitle => 'รับ';

  @override
  String get tourPhoneReceiveText =>
      'ที่อยู่ epic1 ของกระเป๋าเงินนี้ สำหรับการชำระเงินผ่าน Epicmail แชร์เพื่อรับการชำระเงิน “ที่อยู่ Epicbox แบบเดิม” อยู่ในแถวด้านล่าง ส่วนไฟล์ชำระเงินอยู่ใน “วิธีรับแบบอื่น”';

  @override
  String get tourPhoneActivityTitle => 'ประวัติ';

  @override
  String get tourPhoneActivityText =>
      'ทุกการชำระเงินพร้อมความคืบหน้าและรายละเอียด แตะรายการเพื่อเปิด';

  @override
  String get tourPhoneInvoicesTitle => 'ใบแจ้งหนี้';

  @override
  String get tourPhoneInvoicesText =>
      'ชำระใบแจ้งหนี้ที่มีคนส่งมา หรือขอการชำระเงินจากผู้อื่น แท็บใช้สลับระหว่างสองอย่างนี้';

  @override
  String get tourPhoneDevicesText =>
      'ใช้กระเป๋าเงินนี้บนสองอุปกรณ์ จ่ายจากเครื่องไหนก็ได้ ทั้งสองเครื่องแสดงทุกการชำระเงิน เป็นการทดลอง';

  @override
  String get tourPhoneNetworkText =>
      'โหมดการเชื่อมต่อ รวมถึง Tor เท่านั้น และเซิร์ฟเวอร์ที่กระเป๋าเงินใช้ แตะเซิร์ฟเวอร์เพื่อเปลี่ยน';

  @override
  String get tourPhoneNetworkTextNoTor =>
      'โหมดการเชื่อมต่อและเซิร์ฟเวอร์ที่กระเป๋าเงินใช้ แตะเซิร์ฟเวอร์เพื่อเปลี่ยน';

  @override
  String get tourPhoneAdvancedTitle => 'ขั้นสูง';

  @override
  String get tourAdvancedShowsText =>
      'เอาต์พุตและรายละเอียดทางเทคนิคอยู่ที่นี่ เปิดเฉพาะที่ต้องการ';

  @override
  String get tourPhoneHelpTitle => 'ความช่วยเหลือ';

  @override
  String get tourPhoneHelpText =>
      'หัวข้อความช่วยเหลือ รายงานปัญหา และ แสดงทัวร์อีกครั้ง';

  @override
  String get tourPhoneShowAgain => 'แสดงทัวร์อีกครั้ง';

  @override
  String get homeDestActivity => 'ประวัติ';

  @override
  String get homeDestOutputs => 'เอาต์พุต';

  @override
  String get txStatusReceived => 'ได้รับแล้ว';

  @override
  String get txStatusSent => 'ส่งแล้ว';

  @override
  String sendFilePinReason(String amount) {
    return 'ใส่ PIN เพื่อสร้างไฟล์ชำระเงินจำนวน $amount';
  }

  @override
  String get outputsTitle => 'เอาต์พุต';

  @override
  String get outputsSpendable => 'ใช้ได้';

  @override
  String get outputsConfirming => 'กำลังยืนยัน';

  @override
  String get outputsLockedTile => 'ล็อกในการส่ง';

  @override
  String outputsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เอาต์พุต',
    );
    return '$_temp0';
  }

  @override
  String get outputsSplitButton => 'แยก…';

  @override
  String get outputsConsolidateButton => 'รวม…';

  @override
  String get outputsSplitNeeds => 'การแยกต้องมียอดที่ใช้ได้อย่างน้อย 1 EPIC';

  @override
  String get outputsConsolidateNeeds =>
      'การรวมต้องมีเอาต์พุตที่ใช้ได้อย่างน้อย 2 รายการ';

  @override
  String outputsWaitLocked(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks ครั้ง',
    );
    return 'รอจนกว่าการชำระเงินที่กำลังดำเนินการจะมีการยืนยัน $_temp0';
  }

  @override
  String get outputsStrategy => 'วิธีเลือกสำหรับการส่ง';

  @override
  String get outputsSmallest => 'เล็กสุด';

  @override
  String get outputsAll => 'ทั้งหมด';

  @override
  String get outputsSmallestText =>
      'ใช้เอาต์พุตที่เล็กที่สุดที่ครอบคลุมจำนวน ส่วนที่เหลือยังใช้ได้';

  @override
  String get outputsAllText =>
      'ใช้ทุกเอาต์พุตที่ใช้ได้และคืนเงินทอนเป็นเอาต์พุตเดียว ทุกอย่างถูกล็อกจนกว่าจะยืนยัน หลังจากนั้นจะมีเอาต์พุตน้อยลงแต่ใหญ่ขึ้น';

  @override
  String get outputsSplitChange => 'แยกเงินทอน';

  @override
  String outputsFilterAll(int count) {
    return 'ทั้งหมด $count';
  }

  @override
  String outputsFilterSpendable(int count) {
    return 'ใช้ได้ $count';
  }

  @override
  String outputsFilterConfirming(int count) {
    return 'กำลังยืนยัน $count';
  }

  @override
  String outputsFilterLocked(int count) {
    return 'ล็อก $count';
  }

  @override
  String get outputsShowSpent => 'แสดงที่ใช้แล้ว';

  @override
  String get outputsHideSpent => 'ซ่อนที่ใช้แล้ว';

  @override
  String get outputsWordSpendable => 'ใช้ได้';

  @override
  String get outputsWordConfirming => 'กำลังยืนยัน';

  @override
  String get outputsWordFinalizing => 'รอคำตอบ';

  @override
  String get outputsWordImmature => 'รอครบกำหนด';

  @override
  String get outputsWordMining => 'กำลังขุด';

  @override
  String get outputsWordLocked => 'ล็อกอยู่';

  @override
  String get outputsWordSpent => 'ใช้แล้ว';

  @override
  String get outputsMeanSpendable => 'ใช้ได้ทันที';

  @override
  String outputsMeanConfirming(int need) {
    return 'ต้องได้รับการยืนยัน $need ครั้งก่อนจึงจะใช้ได้';
  }

  @override
  String get outputsMeanFinalizing => 'รอผู้ส่งทำการชำระเงินให้เสร็จ';

  @override
  String get outputsMeanImmature => 'รางวัลการขุด ใช้ได้หลังจากช่วงเวลาหนึ่ง';

  @override
  String get outputsMeanMining => 'รางวัลการขุดที่ยังไม่ได้รับการยืนยัน';

  @override
  String get outputsMeanLocked => 'กำลังถูกใช้โดยการชำระเงินที่กำลังดำเนินการ';

  @override
  String get outputsMeanSpent => 'ใช้ไปแล้ว';

  @override
  String outputsNoteReceived(String date) {
    return 'ได้รับเมื่อ $date';
  }

  @override
  String outputsNoteSend(String who) {
    return 'ส่งถึง $who';
  }

  @override
  String get outputsNoteSendPlain => 'กำลังส่ง';

  @override
  String get outputsFactHeight => 'ความสูงบล็อก';

  @override
  String get outputsFactConfirmations => 'การยืนยัน';

  @override
  String get outputsFactTransaction => 'ธุรกรรม';

  @override
  String get outputsFactCommitment => 'Commitment';

  @override
  String get outputsCopy => 'คัดลอก';

  @override
  String get outputsEmpty => 'ยังไม่มีเอาต์พุต';

  @override
  String get outputsEmptyHint =>
      'การชำระเงินแรกที่ได้รับจะสร้างเอาต์พุตหนึ่งรายการ';

  @override
  String get outputsNoMatch => 'ไม่มีเอาต์พุตในมุมมองนี้';

  @override
  String get outputsRetry => 'ลองอีกครั้ง';

  @override
  String get outputsCancel => 'ยกเลิก';

  @override
  String get outputsSplitTitle => 'แยกเอาต์พุต';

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
      other: '$blocks ครั้ง',
    );
    return 'ใช้ $spent ($amount) และสร้าง $made ประมาณ $each ต่อเอาต์พุต เป็นธุรกรรมปกติที่ส่งเข้ากระเป๋าเงินนี้ ยอดที่ใช้ได้ทั้งหมดจะถูกล็อกจนกว่าจะมีการยืนยันครบ $_temp0 เอาต์พุตที่มากขึ้นช่วยให้ส่งการชำระเงินหลายรายการได้โดยไม่ต้องรอเงินทอน';
  }

  @override
  String get outputsToMake => 'จำนวนเอาต์พุตที่จะสร้าง';

  @override
  String get outputsStepperHint => '2 ถึง 10';

  @override
  String get outputsFactFee => 'ค่าธรรมเนียมเครือข่าย';

  @override
  String get outputsFactEach => 'แต่ละเอาต์พุต';

  @override
  String outputsFactAbout(String amount) {
    return 'ประมาณ $amount';
  }

  @override
  String get outputsFactLocked => 'ล็อก';

  @override
  String outputsFactLockedValue(String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks บล็อก',
    );
    return '$amount ประมาณ $_temp0';
  }

  @override
  String get outputsNothingSpendable => 'ระหว่างนี้จะไม่มียอดที่ใช้ได้';

  @override
  String get outputsMinEach => 'แต่ละเอาต์พุตต้องมีอย่างน้อย 0.5 EPIC';

  @override
  String outputsSplitInto(int count) {
    return 'แยกเป็น $count';
  }

  @override
  String get outputsConsolidateTitle => 'รวมเอาต์พุต';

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
      other: '$blocks ครั้ง',
    );
    return 'ใช้ $spent ($amount) และสร้างเอาต์พุตเดียวมูลค่า $result ยอดที่ใช้ได้ทั้งหมดจะถูกล็อกจนกว่าจะมีการยืนยันครบ $_temp0';
  }

  @override
  String get outputsConsolidateAction => 'รวม';

  @override
  String get outputsSplitPin => 'ยืนยันด้วย PIN เพื่อแยกเอาต์พุต';

  @override
  String get outputsConsolidatePin => 'ยืนยันด้วย PIN เพื่อรวมเอาต์พุต';

  @override
  String outputsSplitStarted(int count, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks บล็อก',
    );
    return 'เริ่มแยกแล้ว: $count เอาต์พุต จะยืนยันในอีกประมาณ $_temp0';
  }

  @override
  String outputsConsolidateStarted(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks บล็อก',
    );
    return 'เริ่มรวมแล้ว: เอาต์พุตเดียว จะยืนยันในอีกประมาณ $_temp0';
  }

  @override
  String get outputsAdvanced => 'จัดการเอาต์พุต';

  @override
  String get outputsColState => 'สถานะ';

  @override
  String get outputsColValue => 'มูลค่า';

  @override
  String get outputsColConfirmations => 'ยืนยัน';

  @override
  String get contactsEmptyTitle => 'ยังไม่มีผู้ติดต่อ';

  @override
  String get contactsEmptyCaption => 'ผู้ติดต่อคือชื่อที่ตั้งให้ที่อยู่';

  @override
  String contactsNoMatchQuery(String query) {
    return 'ไม่พบผู้ติดต่อที่ตรงกับ “$query”';
  }

  @override
  String get contactTakesNoPayments => 'ไม่รับการชำระเงิน';

  @override
  String get contactNoPayments => 'ไม่รับชำระเงิน';

  @override
  String contactNoPaymentsNamed(String name) {
    return '$name ไม่รับการชำระเงิน';
  }

  @override
  String get contactsSendAction => 'ส่ง';

  @override
  String get contactsNoteHeading => 'โน้ต';

  @override
  String get contactsShowCode => 'แสดงโค้ด QR';

  @override
  String contactsQrLabel(String name) {
    return 'โค้ด QR ของที่อยู่ $name';
  }

  @override
  String get contactsDeleteConfirmBody =>
      'หลังจากนี้ การชำระเงินไปยังที่อยู่นี้จะแสดงที่อยู่แทนชื่อ';

  @override
  String contactsDeleted(String name) {
    return 'ลบ $name แล้ว';
  }

  @override
  String get invoicesNewRequest => 'ใบแจ้งหนี้ใหม่';

  @override
  String get invoicesSegmentSent => 'ส่งแล้ว';

  @override
  String invoicesSegmentCount(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count รายการ',
      zero: 'ไม่มี',
    );
    return '$label, $_temp0';
  }

  @override
  String get invoicesSentEmpty => 'ยังไม่ได้ส่งใบแจ้งหนี้';

  @override
  String get invoicesSentEmptyCaption =>
      'ใบแจ้งหนี้คือการขอให้ผู้อื่นชำระเงินตามจำนวนที่กำหนด';

  @override
  String get invoicesWaitingPayment => 'รอการชำระเงิน';

  @override
  String get invoicesExpires => 'หมดอายุ';

  @override
  String invoicesUntil(String time) {
    return 'จนถึง $time';
  }

  @override
  String get invoicesMessage => 'ข้อความ';

  @override
  String get invoicesFrom => 'จาก';

  @override
  String get invoicesPaysFrom => 'ชำระจาก';

  @override
  String invoicesAvailable(String amount) {
    return 'ยอดที่ใช้ได้ $amount';
  }

  @override
  String invoicesShort(String amount) {
    return 'ยอดไม่พอชำระ ขาดอีก $amount';
  }

  @override
  String get invoicesCheckNode => 'โหนด';

  @override
  String get invoicesCheckEpicbox => 'Epicbox';

  @override
  String get invoicesNodeOk => 'ซิงค์แล้ว';

  @override
  String get invoicesNodeDown => 'ไม่ตอบสนอง';

  @override
  String get invoicesEpicboxOk => 'เชื่อมต่อแล้ว';

  @override
  String get invoicesEpicboxDown => 'ไม่ได้เชื่อมต่อ';

  @override
  String get netStatusNode => 'โหนด';

  @override
  String get netStatusEpicbox => 'Epicbox';

  @override
  String get netStatusLegacyEpicbox => 'Epicbox แบบเดิม';

  @override
  String get netStatusTor => 'Tor';

  @override
  String get netStatusSynced => 'ซิงค์แล้ว';

  @override
  String get netStatusSyncing => 'กำลังซิงค์';

  @override
  String netStatusSyncingPercent(int percent) {
    return 'กำลังซิงค์ $percent%';
  }

  @override
  String get netStatusConnecting => 'กำลังเชื่อมต่อ';

  @override
  String netStatusBehind(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ตามหลัง $countString',
    );
    return '$_temp0';
  }

  @override
  String get netStatusOff => 'ปิด';

  @override
  String get netStatusConnected => 'เชื่อมต่อแล้ว';

  @override
  String get netStatusNotConnected => 'ไม่ได้เชื่อมต่อ';

  @override
  String get stateReceiving => 'กำลังรับ';

  @override
  String get stateUnchecked => 'ยังไม่ได้ตรวจ';

  @override
  String get serverUpNotConnected => 'เซิร์ฟเวอร์ทำงาน · ไม่ได้เชื่อมต่อ';

  @override
  String get netStatusOn => 'เปิด';

  @override
  String get netStatusTitle => 'สถานะเครือข่าย';

  @override
  String get netStatusReachable => 'เข้าถึงได้';

  @override
  String get netStatusPublishing => 'กำลังเผยแพร่…';

  @override
  String get netStatusNotReachable => 'เข้าถึงไม่ได้';

  @override
  String get netStatusTorOpenHint => 'เปิดการตั้งค่าความเป็นส่วนตัว';

  @override
  String get netStatusDirectOpenHint => 'เปิดที่อยู่สำหรับการรับผ่านลิงก์';

  @override
  String get netStatusOpenHint => 'แสดงเซิร์ฟเวอร์';

  @override
  String get serverNodeTitle => 'โหนด';

  @override
  String get serverEpicboxTitle => 'เซิร์ฟเวอร์ Epicbox แบบเดิม';

  @override
  String serverTestFailed(String error) {
    return 'ไม่ตอบสนอง $error';
  }

  @override
  String serverHealthUnknown(String site) {
    return 'เข้าถึง $site ไม่ได้ ไม่ทราบสถานะ';
  }

  @override
  String get serverAtTip => 'ซิงค์แล้ว';

  @override
  String serverBehindShort(String count) {
    return 'ตามหลัง $count';
  }

  @override
  String serverBehindLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ตามหลัง $count บล็อก',
    );
    return '$_temp0';
  }

  @override
  String get serverNotResponding => 'ไม่ตอบสนอง';

  @override
  String get serverLocalNotReachable => 'เข้าถึงจากคอมพิวเตอร์เครื่องนี้ไม่ได้';

  @override
  String get serverLocalNotReachablePhone => 'เข้าถึงจากอุปกรณ์นี้ไม่ได้';

  @override
  String get serverHealthy => 'ปกติ';

  @override
  String get serverDegraded => 'ตามหลัง';

  @override
  String get serverCurrent => 'ใช้อยู่';

  @override
  String get serverDefault => 'ค่าเริ่มต้น';

  @override
  String serverLatency(String ms) {
    return '$ms ms';
  }

  @override
  String serverUptime(String percent) {
    return 'ออนไลน์ $percent%';
  }

  @override
  String get serverAdd => 'เพิ่ม';

  @override
  String get serverAlreadyInUse => 'ใช้อยู่แล้ว';

  @override
  String get serverFactHeight => 'ความสูงบล็อก';

  @override
  String get serverFactVersion => 'เวอร์ชัน';

  @override
  String get serverFactPeers => 'Peer';

  @override
  String get serverFactUptime => 'ออนไลน์ 24 ชั่วโมง';

  @override
  String serverHeightAtTip(String height) {
    return '$height · ซิงค์แล้ว';
  }

  @override
  String serverNodesAgree(String height) {
    return 'โหนดเห็นตรงกันที่ $height';
  }

  @override
  String serverNodesUp(int up, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'โหนดออนไลน์ $up จาก $total',
    );
    return '$_temp0';
  }

  @override
  String serverLastBlockSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'บล็อกล่าสุด $seconds วินาทีที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String serverLastBlockMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'บล็อกล่าสุด $minutes นาทีที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String serverCheckedAt(String time, String site) {
    return '$site ตรวจเมื่อ $time';
  }

  @override
  String serverRowLabel(String host, String facts) {
    return '$host, $facts';
  }

  @override
  String get methodEpicbox => 'Epicbox';

  @override
  String get settingsLegacyEpicbox => 'ที่อยู่ Epicbox แบบเดิม';

  @override
  String get methodDirectHttp => 'ลิงก์ · HTTP';

  @override
  String get methodDirectTor => 'ลิงก์ · Tor';

  @override
  String get methodFile => 'โอนไฟล์';

  @override
  String get methodShortHttp => 'ลิงก์ · HTTP';

  @override
  String get methodShortTor => 'ลิงก์ · Tor';

  @override
  String get methodShortQr => 'โดยตรง · QR';

  @override
  String get methodShortFile => 'โดยตรง · ไฟล์';

  @override
  String get methodGroupHttp => 'HTTP';

  @override
  String get methodGroupTor => 'Tor';

  @override
  String get methodDirectQr => 'โดยตรง · ชำระด้วย QR';

  @override
  String get methodDirectFile => 'โดยตรง · โอนไฟล์';

  @override
  String get methodDirectFamily => 'โดยตรง';

  @override
  String get methodArtCaptionEpicbox => 'เซิร์ฟเวอร์ Epicbox เก็บไว้ให้';

  @override
  String get methodArtCaptionHttp => 'ส่งตรงถึงกระเป๋าเงินผู้รับ';

  @override
  String get methodArtCaptionFile => 'ส่งไฟล์ไป รับไฟล์ตอบกลับ';

  @override
  String get methodArtLabelEpicbox =>
      'Epicbox: การชำระเงินจะไปที่เซิร์ฟเวอร์ Epicbox ซึ่งเก็บไว้จนกว่ากระเป๋าเงินของผู้รับจะกลับมาออนไลน์';

  @override
  String get methodSendEpicboxTitle => 'ผู้รับออฟไลน์อยู่ก็ได้';

  @override
  String get settingsShowTipsAgain => 'แสดงคำแนะนำอีกครั้ง';

  @override
  String get settingsShowTipsAgainDone => 'คำแนะนำจะแสดงอีกครั้ง';

  @override
  String get tipHide => 'ซ่อนคำแนะนำ';

  @override
  String get methodSendEpicboxLine =>
      'เซิร์ฟเวอร์ Epicbox จะเก็บการชำระเงินไว้จนกว่ากระเป๋าเงินของผู้รับจะออนไลน์';

  @override
  String get methodSendHttpTitle => 'ส่งตรงถึงกระเป๋าเงินผู้รับ';

  @override
  String get methodSendFileTitle => 'ไม่ต้องเชื่อมต่อ';

  @override
  String get methodSendFileLine =>
      'ส่งไฟล์ให้ผู้รับ รับไฟล์ตอบกลับ แล้วเปิดที่นี่';

  @override
  String get methodReceiveFileTitle => 'ส่งไฟล์ไปมา';

  @override
  String get methodReceiveFileLine =>
      'ใช้ได้โดยไม่ต้องเชื่อมต่อระหว่างกระเป๋าเงิน';

  @override
  String get sendMethodLabel => 'วิธีส่ง';

  @override
  String get sendToLabel => 'ถึง';

  @override
  String get sendCancelRuleEpicbox => 'ยกเลิกได้ระหว่างรอผู้รับ';

  @override
  String get sendCancelRuleDirect =>
      'ยกเลิกไม่ได้เมื่อกระเป๋าเงินผู้รับยอมรับแล้ว';

  @override
  String get sendCancelRuleFile => 'ยกเลิกได้จนกว่าคุณจะเปิดไฟล์ตอบกลับ';

  @override
  String get sendHttpReaching => 'กำลังติดต่อกระเป๋าเงินของผู้รับ… เปิดแอปไว้';

  @override
  String get sendDeliveredWaitingBlock => 'ส่งถึงแล้ว · รอบล็อก';

  @override
  String get sendPlainHttpOffWithTor => 'http:// ธรรมดาใช้ไม่ได้ขณะเปิด Tor';

  @override
  String get receiveTorCaption =>
      'บางกระเป๋าเงินแสดงที่อยู่โดยไม่มี .onion ทั้งสองแบบคือที่อยู่เดียวกัน';

  @override
  String sendHttpNotReached(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'ติดต่อกระเป๋าเงินของผู้รับไม่ได้ จำนวนนี้ยังคงถูกล็อกจนกว่าจะยกเลิก หรือไม่เกิน $days วัน',
    );
    return '$_temp0';
  }

  @override
  String deskInvActFrom(String label) {
    return 'ใบแจ้งหนี้จาก $label';
  }

  @override
  String get deskInvActFilter => 'ใบแจ้งหนี้';

  @override
  String get deskInvActBlock => 'ใบแจ้งหนี้';

  @override
  String get deskInvActOpen => 'เปิดในใบแจ้งหนี้';

  @override
  String get deskInvActBilledBy => 'เรียกเก็บโดย';

  @override
  String deskInvActOverviewToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'มีใบแจ้งหนี้ที่ต้องชำระ $count ใบ',
      zero: 'ไม่มีรายการที่ต้องชำระ',
    );
    return '$_temp0';
  }

  @override
  String deskInvActOverviewWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใบแจ้งหนี้ที่ออกแล้ว $count ใบรอผู้จ่าย',
      zero: 'ไม่มีใบแจ้งหนี้ที่ออกแล้วรออยู่',
    );
    return '$_temp0';
  }

  @override
  String deskInvActOverviewAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'มีการชำระเงิน $count รายการที่ต้องจัดการ: ลองอีกครั้งหรือยกเลิก',
    );
    return '$_temp0';
  }

  @override
  String get deskInvActReview => 'ตรวจสอบ';

  @override
  String get deskInvActOpenInvoices => 'เปิดใบแจ้งหนี้';

  @override
  String get deskInvNav => 'ใบแจ้งหนี้';

  @override
  String get deskInvTitle => 'ใบแจ้งหนี้';

  @override
  String get deskInvTabPay => 'ชำระ';

  @override
  String get deskInvTabIssue => 'ออก';

  @override
  String get deskInvIssueAction => 'ออกใบแจ้งหนี้';

  @override
  String get deskInvChecking => 'กำลังตรวจสอบ';

  @override
  String deskInvCheckedAt(String time) {
    return 'ตรวจเมื่อ $time';
  }

  @override
  String get deskInvCheckFailedTitle => 'เซิร์ฟเวอร์ Epicbox ไม่ตอบสนอง';

  @override
  String get deskInvCheckFailedBody =>
      'รายการแสดงสิ่งที่มาถึงก่อนหน้านี้ กระเป๋าเงินจะลองอีกครั้งเอง';

  @override
  String get deskInvReqWaiting => 'รอผู้จ่าย';

  @override
  String get deskInvReqPaid => 'ชำระแล้ว กำลังทำให้เสร็จ';

  @override
  String get deskInvReqPosted => 'ส่งเข้าเครือข่ายแล้ว';

  @override
  String deskInvConfirming(int count, int total) {
    return 'กำลังยืนยัน $count จาก $total';
  }

  @override
  String get deskInvCompleted => 'สำเร็จ';

  @override
  String get deskInvReqNotPosted => 'ไม่ได้ส่งเข้าเครือข่าย';

  @override
  String get deskInvDeclined => 'ถูกปฏิเสธ';

  @override
  String get deskInvExpired => 'หมดอายุ';

  @override
  String get deskInvWithdrawn => 'ถูกเรียกคืน';

  @override
  String get deskInvPayWaiting => 'รอชำระ';

  @override
  String get deskInvPayNotDelivered => 'ส่งไม่ถึง';

  @override
  String get deskInvPayDelivered => 'รอส่งเข้าเครือข่าย';

  @override
  String get deskInvPayWithdrawnAfterPay => 'ถูกเรียกคืนหลังชำระ';

  @override
  String get deskInvPayPastTtl => 'ไม่อยู่บนบล็อกเชน';

  @override
  String get deskInvPayCancelled => 'ยกเลิกแล้ว';

  @override
  String get deskInvUnpaid => 'ยังไม่ชำระ';

  @override
  String get deskInvYouPay => 'คุณจ่าย';

  @override
  String deskInvExpiresAt(String time) {
    return 'หมดอายุ $time';
  }

  @override
  String get deskInvSlateId => 'Slate ID';

  @override
  String get deskInvAdvanced => 'ที่อยู่และการหมดอายุ';

  @override
  String get deskInvFailed => 'ไม่สำเร็จ ไม่มีสิ่งใดเปลี่ยนแปลง ลองอีกครั้ง';

  @override
  String get deskInvHowItWorks => 'ใบแจ้งหนี้ทำงานอย่างไร';

  @override
  String get deskInvIssuerAmount => 'จำนวน';

  @override
  String get deskInvIssuerAmountMissing => 'ใส่จำนวน';

  @override
  String get deskInvIssuerAmountZero => 'จำนวนต้องมากกว่า 0';

  @override
  String get deskInvIssuerAmountDecimals => 'EPIC มีทศนิยมได้ไม่เกิน 8 ตำแหน่ง';

  @override
  String get deskInvIssuerAmountCap => 'มากกว่า EPIC ทั้งหมดที่จะมีอยู่';

  @override
  String get deskInvIssuerAmountHelp =>
      'ไม่มีสิ่งใดออกจากกระเป๋าเงินนี้ ผู้จ่ายจ่ายจำนวนนี้บวกค่าธรรมเนียม';

  @override
  String get deskInvIssuerMessage => 'ข้อความถึงผู้จ่าย';

  @override
  String get deskInvIssuerMessageLong => 'ข้อความยาวเกินไป';

  @override
  String deskInvIssuerExpiry(int hours) {
    return 'ผู้จ่ายมีเวลาชำระ $hours ชั่วโมง';
  }

  @override
  String get deskInvIssuerRelayDown =>
      'เซิร์ฟเวอร์ Epicbox ไม่ตอบสนอง จึงส่งใบแจ้งหนี้ไม่ได้ในขณะนี้';

  @override
  String get deskInvIssuerNotDelivered =>
      'ใบแจ้งหนี้ไปไม่ถึงเซิร์ฟเวอร์ Epicbox ไม่ได้ส่งสิ่งใด ลองอีกครั้ง';

  @override
  String get deskInvIssuerEmpty =>
      'ยังไม่ได้ออกใบแจ้งหนี้ ใบแจ้งหนี้คือการขอให้ผู้ติดต่อหรือบริการชำระเงินให้คุณ โดยไม่ใช้เหรียญใด';

  @override
  String deskInvIssuerTo(String payer) {
    return 'ใบแจ้งหนี้ถึง $payer';
  }

  @override
  String deskInvIssuerIssued(String time) {
    return 'ออกเมื่อ $time';
  }

  @override
  String get deskInvIssuerPayerFact => 'ผู้จ่าย';

  @override
  String get deskInvIssuerMessageFact => 'ข้อความ';

  @override
  String get deskInvIssuerSentFact => 'ออกเมื่อ';

  @override
  String get deskInvIssuerExpiresFact => 'หมดอายุ';

  @override
  String get deskInvIssuerAnsweredFact => 'สิ้นสุด';

  @override
  String get deskInvIssuerStepPaid => 'ชำระแล้ว';

  @override
  String get deskInvIssuerStepConfirming => 'กำลังยืนยัน';

  @override
  String get deskInvIssuerEnded =>
      'ใบแจ้งหนี้นี้สิ้นสุดโดยไม่มีการชำระเงิน ไม่มีสิ่งใดมาถึง';

  @override
  String get deskInvIssuerWithdraw => 'เรียกคืน';

  @override
  String get deskInvIssuerWithdrawTitle => 'เรียกคืนใบแจ้งหนี้นี้ไหม?';

  @override
  String deskInvIssuerWithdrawBody(String payer) {
    return '$payer จะชำระใบแจ้งหนี้นี้ไม่ได้อีก ยังไม่มีการชำระเงิน จึงไม่มีเหรียญเคลื่อนย้าย';
  }

  @override
  String get deskInvIssuerKeep => 'เก็บไว้';

  @override
  String get deskInvIssuerWithdrawn => 'เรียกคืนใบแจ้งหนี้แล้ว';

  @override
  String get deskInvIssuerRepost => 'ส่งเข้าเครือข่ายอีกครั้ง';

  @override
  String get deskInvIssuerReposted => 'ส่งเข้าเครือข่ายอีกครั้งแล้ว';

  @override
  String get deskInvIssuerNodeDown =>
      'โหนดไม่ตอบสนอง ลองอีกครั้งเมื่อเข้าถึงโหนดได้';

  @override
  String get deskInvIssuerNotPostedText =>
      'การชำระเงินเสร็จแล้วแต่ไม่อยู่บนเครือข่าย โหนดปฏิเสธหรือเข้าถึงโหนดไม่ได้';

  @override
  String get deskInvIssuerCancel => 'ยกเลิกการชำระเงิน';

  @override
  String get deskInvIssuerCancelTitle => 'ยกเลิกการชำระเงินนี้ไหม?';

  @override
  String deskInvIssuerCancelBody(String payer) {
    return 'การชำระเงินจะมาไม่ถึง เหรียญยังคงถูกล็อกในกระเป๋าเงินของ $payer จนกว่าจะยกเลิกที่นั่น';
  }

  @override
  String get deskInvIssuerLate =>
      'มีการชำระเงินมาถึงหลังใบแจ้งหนี้นี้สิ้นสุด ถูกปฏิเสธแล้ว ไม่มีสิ่งใดเปลี่ยนแปลง';

  @override
  String deskInvIssuerPaidText(String payer) {
    return '$payer ชำระแล้ว กระเป๋าเงินนี้ทำการชำระเงินให้เสร็จและส่งเข้าเครือข่ายแล้ว';
  }

  @override
  String deskInvIssuerWaitingText(String payer) {
    return 'ส่งถึงแล้วผ่าน Epicbox ไม่มีการชำระเงินจนกว่า $payer จะอนุมัติ';
  }

  @override
  String get deskInvIssuerCopySlate => 'คัดลอก Slate ID';

  @override
  String get deskInvIssuerStepIssued => 'ออกแล้ว';

  @override
  String deskInvNoticePaid(String payer, String amount) {
    return '$payer ชำระ $amount EPIC แล้ว';
  }

  @override
  String deskInvNoticeDeclined(String payer) {
    return '$payer ปฏิเสธใบแจ้งหนี้';
  }

  @override
  String get deskInvNoticeIssuedExpired =>
      'ใบแจ้งหนี้ที่คุณออกหมดอายุโดยไม่มีการชำระเงิน';

  @override
  String deskInvNoticeWithdrawn(String service) {
    return '$service เรียกคืนใบแจ้งหนี้ก่อนที่คุณจะตอบ';
  }

  @override
  String get deskInvNoticeExpired => 'ใบแจ้งหนี้หมดอายุก่อนที่คุณจะตอบ';

  @override
  String get deskInvNoticeUnknownPayment =>
      'มีการชำระเงินมาถึงสำหรับใบแจ้งหนี้ที่อุปกรณ์นี้ไม่ได้ออก การชำระเงินจะอยู่บนเซิร์ฟเวอร์ Epicbox หนึ่งวัน เปิดกระเป๋าเงินนี้บนอุปกรณ์อีกเครื่องเพื่อทำให้เสร็จ';

  @override
  String get deskInvNoticeUnknownAnswer =>
      'มีคำตอบมาถึงสำหรับการชำระเงินที่อุปกรณ์นี้ไม่ได้ส่ง คำตอบจะอยู่บนเซิร์ฟเวอร์ Epicbox หนึ่งวัน เปิดกระเป๋าเงินนี้บนอุปกรณ์อีกเครื่องเพื่อทำให้เสร็จ';

  @override
  String get deskInvPayerWaitingHead => 'รอคุณตอบ';

  @override
  String get deskInvPayerNeedsHead => 'การชำระเงินที่ต้องจัดการ';

  @override
  String get deskInvPayerReview => 'ตรวจสอบ';

  @override
  String get deskInvPayerPaidHead => 'ชำระแล้ว';

  @override
  String get deskInvPayerView => 'ดู';

  @override
  String get deskInvPayerNoMessage => 'ไม่มีข้อความ';

  @override
  String get deskInvPayerEmptyTitle => 'ไม่มีใบแจ้งหนี้รออยู่';

  @override
  String get deskInvPayerEmptyText =>
      'ใบแจ้งหนี้จากผู้ติดต่อที่จับคู่และได้รับอนุญาตจะแสดงที่นี่ ไม่มีการชำระเงินหากไม่ได้อนุมัติ';

  @override
  String deskInvPayerNotDeliveredTitle(String service) {
    return 'การชำระเงินให้ $service ส่งไม่ถึง';
  }

  @override
  String get deskInvPayerNotDeliveredText =>
      'การชำระเงินลงนามแล้วและเก็บไว้ในคอมพิวเตอร์เครื่องนี้ EPIC ยังคงถูกล็อก ปุ่ม ลองอีกครั้ง จะส่งอีกครั้งโดยไม่ต้องอนุมัติซ้ำ';

  @override
  String deskInvPayerWithdrawnTitle(String service) {
    return '$service เรียกคืนใบแจ้งหนี้ที่คุณชำระแล้ว';
  }

  @override
  String get deskInvPayerWithdrawnText =>
      'การชำระเงินอาจไปไม่ถึงบล็อกเชน ยกเลิกเพื่อปลดล็อกเหรียญ';

  @override
  String deskInvPayerPastTtlTitle(String service) {
    return 'การชำระเงินให้ $service ไม่อยู่บนบล็อกเชน';
  }

  @override
  String get deskInvPayerPastTtlText =>
      'หมดเวลาแล้วและเครือข่ายยังไม่พบการชำระเงินนี้ ยกเลิกเพื่อปลดล็อกเหรียญ';

  @override
  String get deskInvPayerSafetyTitle => 'ชำระเฉพาะบิลที่คาดว่าจะได้รับ';

  @override
  String get deskInvPayerSafetyText =>
      'ใบแจ้งหนี้ไม่มีวันเพิ่มเหรียญเข้ากระเป๋าเงินนี้ การอนุมัติคือการส่งเหรียญออก';

  @override
  String deskInvPayerSameBillTitle(String service, String ago) {
    return 'คุณชำระจำนวนเดียวกันให้ $service เมื่อ $ago ที่แล้ว';
  }

  @override
  String get deskInvPayerSameBillText => 'ตรวจว่านี่เป็นบิลใหม่ก่อนชำระ';

  @override
  String deskInvPayerAgoHours(int hours, int minutes) {
    return '$hours ชั่วโมง $minutes นาที';
  }

  @override
  String deskInvPayerAgoMinutes(int minutes) {
    return '$minutes นาที';
  }

  @override
  String get deskInvPayerFee => 'ค่าธรรมเนียม';

  @override
  String get deskInvPayerTotal => 'รวม';

  @override
  String get deskInvPayerBalanceAfter => 'ยอดคงเหลือหลังชำระ';

  @override
  String deskInvPayerMessageCaption(String name) {
    return 'เขียนโดย $name กระเป๋าเงินนี้ไม่ได้ตรวจสอบข้อความนี้';
  }

  @override
  String get deskInvPayerPaysTo => 'ชำระไปที่';

  @override
  String get deskInvPayerExpires => 'หมดอายุ';

  @override
  String get deskInvPayerLockHeight => 'ความสูงล็อก';

  @override
  String get deskInvPayerLockNone => 'ไม่มี';

  @override
  String get deskInvPayerReceived => 'ได้รับเมื่อ';

  @override
  String get deskInvPayerShort => 'EPIC ที่ใช้ได้ไม่พอ';

  @override
  String deskInvPayerShortText(
    String total,
    String spendable,
    int confirmations,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      confirmations,
      locale: localeName,
      other: '$confirmations ครั้ง',
    );
    return 'ต้องมียอดที่ใช้ได้ $total EPIC มีอยู่ $spendable EPIC เหรียญที่กำลังยืนยันจะนับรวมหลังการยืนยัน $_temp0';
  }

  @override
  String get deskInvPayerNodeDownTitle => 'โหนดไม่ตอบสนอง';

  @override
  String get deskInvPayerNodeDownText =>
      'กระเป๋าเงินตรวจยอดคงเหลือไม่ได้ จึงชำระไม่ได้ ปุ่ม อนุมัติ จะใช้ได้อีกครั้งเมื่อโหนดตอบสนอง เลือกโหนดอื่นได้ใน การตั้งค่า › โหนด';

  @override
  String get deskInvPayerPaid => 'ใบแจ้งหนี้นี้ชำระแล้ว ชำระเพิ่มไม่ได้';

  @override
  String get deskInvPayerDeclinedText =>
      'คุณปฏิเสธใบแจ้งหนี้นี้แล้ว ไม่มีการชำระเงิน';

  @override
  String get deskInvPayerBack => 'กลับไปที่ใบแจ้งหนี้';

  @override
  String deskInvPayerApproveTitle(String amount, String fee, String service) {
    return 'ชำระ $amount EPIC + ค่าธรรมเนียม $fee ให้ $service ไหม?';
  }

  @override
  String deskInvPayerApproveText(String total) {
    return '$total EPIC จะออกจากกระเป๋าเงินนี้ ใส่รหัสผ่านกระเป๋าเงินเพื่ออนุมัติ';
  }

  @override
  String get deskInvPayerPassword => 'รหัสผ่านกระเป๋าเงิน';

  @override
  String get deskInvPayerWrongPassword => 'รหัสผ่านไม่ถูกต้อง ไม่มีการชำระเงิน';

  @override
  String get deskInvPayerEnterPassword => 'ใส่รหัสผ่านกระเป๋าเงิน';

  @override
  String get deskInvPayerPay => 'ชำระ';

  @override
  String get deskInvPayerCancel => 'ยกเลิก';

  @override
  String get deskInvPayerClose => 'ปิด';

  @override
  String get deskInvPayerNodeDownPay => 'โหนดไม่ตอบสนอง ไม่มีการชำระเงิน';

  @override
  String get deskInvPayerAlreadyAnswered =>
      'ใบแจ้งหนี้นี้ได้รับการตอบแล้ว ไม่มีการชำระเงินเพิ่ม';

  @override
  String get deskInvPayerCannotPay =>
      'ชำระใบแจ้งหนี้นี้ไม่ได้ ไม่มีการชำระเงิน';

  @override
  String get deskInvPayerNotDeliveredToast => 'ลงนามแล้ว แต่ส่งไม่ถึง';

  @override
  String get deskInvPayerNotDeliveredToastText =>
      'เซิร์ฟเวอร์ Epicbox ไม่ตอบสนอง ลองอีกครั้งได้ใน ใบแจ้งหนี้ › ชำระ โดยไม่ต้องอนุมัติซ้ำ';

  @override
  String get deskInvPayerRetryFailed => 'ยังส่งไม่ถึง';

  @override
  String get deskInvPayerRetryFailedText =>
      'เซิร์ฟเวอร์ Epicbox ไม่ตอบสนอง การชำระเงินที่ลงนามแล้วยังคงอยู่ในคอมพิวเตอร์เครื่องนี้';

  @override
  String get deskInvPayerOnItsWay =>
      'การชำระเงินอยู่ระหว่างทางแล้ว ยกเลิกไม่ได้';

  @override
  String get deskInvPayerCannotCheck =>
      'ตรวจสอบเครือข่ายไม่ได้ในขณะนี้ ลองอีกครั้งเมื่อเข้าถึงโหนดได้';

  @override
  String get deskInvPayerCancelled => 'ยกเลิกการชำระเงินแล้ว';

  @override
  String get deskInvPayerDeclined => 'ปฏิเสธใบแจ้งหนี้แล้ว ไม่มีการชำระเงิน';

  @override
  String get deskInvPayerLocked =>
      'ชำระใบแจ้งหนี้นี้ไม่ได้ เพราะถูกล็อกไว้จนถึงบล็อกในภายหลัง ไม่มีการชำระเงิน';

  @override
  String get deskInvPayerRelayDownPay =>
      'เซิร์ฟเวอร์ Epicbox ไม่ตอบสนอง ไม่มีการชำระเงิน';

  @override
  String get deskInvSetTitle => 'ใบแจ้งหนี้';

  @override
  String get deskInvSetExpiry => 'เวลาชำระ';

  @override
  String get deskInvSetExpiryHint =>
      'ระยะเวลาที่ใบแจ้งหนี้ที่คุณออกยังชำระได้ และระยะเวลาที่ใบแจ้งหนี้ที่ได้รับจะรอคุณ ไม่เกิน 48 ชั่วโมง';

  @override
  String deskInvSetHours(int hours) {
    return '$hours ชั่วโมง';
  }

  @override
  String get deskInvSetReceiveHint =>
      'ขอให้ผู้ติดต่อที่จับคู่แล้วชำระเงินให้คุณ หรือบันทึกใบแจ้งหนี้เป็นไฟล์';

  @override
  String get helpButton => 'ความช่วยเหลือ';

  @override
  String get helpSearchHint => 'ค้นหาความช่วยเหลือ';

  @override
  String get helpEnglishOnly => 'ขณะนี้ความช่วยเหลือมีเฉพาะภาษาอังกฤษ';

  @override
  String get helpLanguageLabel => 'ภาษาความช่วยเหลือ';

  @override
  String helpNoMatch(String query) {
    return 'ไม่พบความช่วยเหลือที่ตรงกับ “$query”';
  }

  @override
  String helpMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count หัวข้อ',
    );
    return '$_temp0';
  }

  @override
  String get helpShowHandshake => 'ดูวิธีการทำงาน';

  @override
  String get helpMoreInSection => 'เพิ่มเติมในหมวดนี้';

  @override
  String get sendBalanceAfter => 'ยอดคงเหลือหลังส่ง';

  @override
  String get sendAvailableWhileConfirms => 'ใช้ได้ระหว่างรอยืนยัน';

  @override
  String get sendSpendableUntilChangeHint =>
      'เงินทอนจะกลับมาเมื่อการชำระเงินได้รับการยืนยัน';

  @override
  String serverSwitched(String host) {
    return 'เปลี่ยนเป็น $host แล้ว';
  }

  @override
  String get methodDirect => 'ลิงก์';

  @override
  String get methodSendDirectLine =>
      'กระเป๋าเงินของผู้รับต้องเปิดอยู่ ที่อยู่ onion จะส่งผ่าน Tor';

  @override
  String methodArtSpokenLink(String method) {
    return '$method: การชำระเงินจะไปยังกระเป๋าเงินของผู้รับโดยตรง ซึ่งต้องเปิดอยู่';
  }

  @override
  String methodArtSpokenQr(String method) {
    return '$method: โค้ดส่งจากอุปกรณ์เครื่องหนึ่งไปยังอีกเครื่องที่อยู่ข้างกัน';
  }

  @override
  String methodArtSpokenFile(String method) {
    return '$method: ส่งไฟล์ชำระเงินไป รับไฟล์ตอบกลับมา แล้วผู้ส่งทำให้เสร็จ';
  }

  @override
  String get methodReceiveEpicboxShort => 'แชร์ที่อยู่เพื่อรับการชำระเงิน';

  @override
  String get methodReceiveEpicboxMore =>
      'เซิร์ฟเวอร์ Epicbox จะเก็บการชำระเงินไว้จนกว่าจะเปิดกระเป๋าเงินนี้';

  @override
  String get methodReceiveDirectTitle => 'ส่งตรงถึงกระเป๋าเงินนี้';

  @override
  String get methodReceiveDirectLine => 'ใช้ได้ขณะเปิดแอปอยู่';

  @override
  String methodLineOverTor(String line) {
    return '$line ผ่าน Tor';
  }

  @override
  String get torNeeds => 'ลิงก์ · Tor ต้องใช้ Tor';

  @override
  String get torTurnOff => 'ปิด Tor';

  @override
  String get torTurnOffCaption =>
      'มีผลกับทุกการเชื่อมต่อ ไม่ใช่เฉพาะการชำระเงินนี้';

  @override
  String get torNotConnectedNotice => 'Tor ไม่ได้เชื่อมต่อ';

  @override
  String get torWaiting => 'รอ Tor';

  @override
  String get torWordNotConnected => 'ไม่ได้เชื่อมต่อ';

  @override
  String get torSettingsLink => 'การตั้งค่า Tor';

  @override
  String get torNetworkLabel => 'เครือข่าย Tor';

  @override
  String get torNetworkHint =>
      'การใช้งานเครือข่ายจะผ่านเครือข่าย Tor หากต้องการรับการชำระเงินที่ที่อยู่ Tor ให้เปิด ลิงก์ · Tor ใน การตั้งค่า › การชำระเงิน';

  @override
  String get receiveTabDirect => 'ลิงก์';

  @override
  String get receiveDirectNeedsTor => 'ลิงก์ · Tor ต้องใช้ Tor';

  @override
  String get walletDefaultName => 'กระเป๋าเงิน';

  @override
  String walletDefaultNameNumbered(int number) {
    return 'กระเป๋าเงิน $number';
  }

  @override
  String get netStatusOverTor => 'ผ่าน Tor';

  @override
  String get torWayOver => 'ผ่าน Tor';

  @override
  String get torWayWaiting => 'รอ Tor';

  @override
  String get torWayNotConnected => 'Tor ไม่ได้เชื่อมต่อ';

  @override
  String sendUsesAllOutputs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใช้ทั้งหมด $count เอาต์พุต · เงินทอน 1 เอาต์พุต',
    );
    return '$_temp0';
  }

  @override
  String get deskErrSomethingWrong => 'เกิดข้อผิดพลาด';

  @override
  String get deskErrWrongPassword => 'รหัสผ่านไม่ถูกต้อง';

  @override
  String get deskErrPhraseInvalid => 'วลีกู้คืนไม่ถูกต้อง';

  @override
  String get deskErrWalletExists => 'มีกระเป๋าเงินอยู่แล้ว';

  @override
  String get deskErrWalletNotFound => 'ไม่พบกระเป๋าเงิน';

  @override
  String get deskErrNodeNotAnswering => 'โหนดไม่ตอบสนอง';

  @override
  String get deskErrNotEnoughFunds => 'EPIC ไม่พอ';

  @override
  String get deskErrNotTxFile => 'ไม่ใช่ไฟล์ชำระเงินของกระเป๋าเงินนี้';

  @override
  String get deskErrEpicboxUnreachable => 'เข้าถึงเซิร์ฟเวอร์ Epicbox ไม่ได้';

  @override
  String get deskErrNotHttpAddress => 'ไม่ใช่ที่อยู่ http(s)';

  @override
  String get deskErrPlainHttp => 'ยังไม่ได้ยืนยันการใช้ HTTP ธรรมดา';

  @override
  String get deskErrNotOnion => 'ไม่ใช่ที่อยู่ onion';

  @override
  String get deskErrTorNotConnected => 'Tor ไม่ได้เชื่อมต่อ';

  @override
  String get deskErrOnionUnreachable =>
      'เข้าถึงกระเป๋าเงินของผู้รับผ่าน Tor ไม่ได้ Epicbox ส่งการชำระเงินได้แม้กระเป๋าเงินออฟไลน์อยู่';

  @override
  String get deskErrWalletBusy => 'กระเป๋าเงินไม่ว่าง ลองอีกครั้งในอีกสักครู่';

  @override
  String get deskErrDbDamaged => 'ฐานข้อมูลกระเป๋าเงินเสียหาย';

  @override
  String get deskErrPaymentExpired => 'การชำระเงินหมดอายุ';

  @override
  String get deskErrInvoiceNotFound => 'ไม่พบใบแจ้งหนี้';

  @override
  String get deskErrAmountMismatch => 'จำนวนไม่ตรงกับใบแจ้งหนี้';

  @override
  String get deskErrInvoicePaid => 'ใบแจ้งหนี้ชำระแล้ว';

  @override
  String get deskErrInvoiceLocked => 'ใบแจ้งหนี้ถูกล็อกจนถึงบล็อกในภายหลัง';

  @override
  String get deskErrInvoiceChanged => 'ใบแจ้งหนี้เปลี่ยนไป';

  @override
  String get deskErrNotAccepted => 'ไม่ได้รับการยอมรับ';

  @override
  String deskErrNotAcceptedDetail(String detail) {
    return 'ไม่ได้รับการยอมรับ: $detail';
  }

  @override
  String get deskErrDisk => 'ข้อผิดพลาดของดิสก์';

  @override
  String deskErrDiskDetail(String detail) {
    return 'ข้อผิดพลาดของดิสก์: $detail';
  }

  @override
  String get deskErrTorMissing => 'รุ่นนี้ไม่มี Tor';

  @override
  String get deskErrTorNetwork => 'เข้าถึงเครือข่าย Tor ไม่ได้';

  @override
  String get deskErrTorClock => 'นาฬิกาของคอมพิวเตอร์ไม่ตรง';

  @override
  String get deskErrOnionNotPublished => 'ไม่ได้เผยแพร่ที่อยู่ onion';

  @override
  String get deskErrTorStart => 'Tor ไม่เริ่มทำงาน';

  @override
  String get deskErrTorStopped => 'Tor หยุดแล้ว';

  @override
  String get deskErrScanRunning => 'มีการสแกนอยู่แล้ว';

  @override
  String get deskErrCancelRefused =>
      'ไม่ได้ยกเลิก: โหนดมีการชำระเงินนี้อยู่แล้ว';

  @override
  String get deskErrWalletLocked => 'กระเป๋าเงินล็อกอยู่';

  @override
  String get deskErrWalletLocking => 'กระเป๋าเงินกำลังล็อก';

  @override
  String deskErrDbDamagedDetail(String detail) {
    return 'ฐานข้อมูลกระเป๋าเงินเสียหาย $detail';
  }

  @override
  String deskErrWalletClosed(String detail) {
    return 'ปิดกระเป๋าเงินแล้ว: $detail ปลดล็อกอีกครั้ง';
  }

  @override
  String deskErrNotChanged(String detail) {
    return 'ไม่ได้เปลี่ยน: $detail';
  }

  @override
  String deskErrPasswordShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใช้อย่างน้อย $count ตัวอักษร',
    );
    return '$_temp0';
  }

  @override
  String get deskErrWalletNotListed => 'กระเป๋าเงินไม่อยู่ในรายการ';

  @override
  String get deskErrUpdateApp => 'อัปเดตแอปเพื่อเปลี่ยนรายการ';

  @override
  String get deskErrListNotChanged => 'ไม่ได้เปลี่ยนรายการกระเป๋าเงิน';

  @override
  String get deskErrOpenToDelete => 'เปิดกระเป๋าเงินก่อนลบ';

  @override
  String get deskErrEnterPassword => 'ใส่รหัสผ่าน';

  @override
  String get deskErrFolderNotFound => 'ไม่พบโฟลเดอร์กระเป๋าเงิน';

  @override
  String deskErrAlreadyHere(String name) {
    return 'มีกระเป๋าเงินนี้อยู่แล้ว: $name';
  }

  @override
  String get deskErrTestNet => 'นี่คือกระเป๋าเงินทดสอบ นำเข้าไม่ได้';

  @override
  String get deskErrWalletInApp => 'กระเป๋าเงินนี้อยู่ในแอปแล้ว';

  @override
  String get deskErrWalletNotFoundSearch => 'ไม่พบกระเป๋าเงิน ค้นหาอีกครั้ง';

  @override
  String get deskErrEnterOldPassword => 'ใส่รหัสผ่านเดิม';

  @override
  String deskErrOldPasswordShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'รหัสผ่านเดิมสั้นไป ตั้งรหัสผ่านใหม่อย่างน้อย $count ตัวอักษร',
    );
    return '$_temp0';
  }

  @override
  String get deskErrSeedUnreadable => 'อ่านไฟล์ wallet.seed ไม่ได้';

  @override
  String get deskErrNotSeedFile => 'ไม่ใช่ไฟล์ wallet.seed';

  @override
  String deskErrAlreadyInApp(String name) {
    return 'อยู่ในแอปแล้วในชื่อ $name';
  }

  @override
  String get deskErrWrongOldPassword => 'รหัสผ่านเดิมไม่ถูกต้อง';

  @override
  String get deskErrListNotSaved => 'ไม่ได้บันทึกรายการกระเป๋าเงิน';

  @override
  String get deskErrProofSeedRead => 'อ่านวลีกู้คืนแล้ว';

  @override
  String get deskErrProofWalletCreated => 'สร้างกระเป๋าเงินแล้ว';

  @override
  String deskErrProofContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เพิ่มผู้ติดต่อ $count ราย',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofNode(String name) {
    return 'เพิ่มโหนด $name ในรายการโหนดแล้ว';
  }

  @override
  String get deskErrProofFolderUnchanged => 'โฟลเดอร์เดิมไม่เปลี่ยนแปลง';

  @override
  String get deskErrProofFolderChanged => 'โปรแกรมอื่นเปลี่ยนโฟลเดอร์เดิม';

  @override
  String deskErrProofHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ประวัติ: $count ธุรกรรม',
    );
    return '$_temp0';
  }

  @override
  String get deskErrProofHistoryAlready => 'นำเข้าประวัติไปแล้ว';

  @override
  String get deskErrProofHistoryNone =>
      'โฟลเดอร์เดิมไม่มีประวัติ การสแกนจะกู้คืนยอดคงเหลือ';

  @override
  String get deskErrProofHistoryOld =>
      'ประวัติอยู่ในรูปแบบฐานข้อมูลรุ่นเก่า อ่านไม่ได้ การสแกนจะกู้คืนยอดคงเหลือ';

  @override
  String get deskErrProofHistoryBusy =>
      'ไม่ได้นำเข้าประวัติ: กระเป๋าเงินเดิมกำลังทำงาน จะนำเข้าเมื่อปลดล็อกครั้งถัดไป';

  @override
  String get deskErrProofHistoryOther =>
      'ไม่ได้นำเข้าประวัติ: เป็นของกระเป๋าเงินอื่น';

  @override
  String get deskErrProofHistoryUnreadable =>
      'ไม่ได้นำเข้าประวัติ: อ่านฐานข้อมูลเดิมไม่ได้ การสแกนจะกู้คืนยอดคงเหลือ';

  @override
  String get deskErrNodeNoAnswer => 'โหนดไม่ตอบสนอง';

  @override
  String get deskErrNotPosted => 'ไม่ได้ส่งเข้าเครือข่าย';

  @override
  String get deskErrNotEpicboxAddress => 'ไม่ใช่ที่อยู่ Epicbox';

  @override
  String get deskErrFileNotSaved =>
      'ไม่ได้บันทึกไฟล์ การชำระเงินรออยู่ในประวัติ ยกเลิกที่นั่นเพื่อปลดล็อกเหรียญ';

  @override
  String get deskErrTorOffSend =>
      'Tor ปิดอยู่ เปิด Tor เพื่อส่งไปยังที่อยู่ onion';

  @override
  String get deskErrTorConnecting =>
      'Tor ยังกำลังเชื่อมต่อ ลองอีกครั้งในอีกสักครู่';

  @override
  String get deskErrRecipientNoAnswer => 'กระเป๋าเงินของผู้รับไม่ตอบหรือปฏิเสธ';

  @override
  String get deskErrRecipientNoAnswerWaits =>
      'กระเป๋าเงินของผู้รับไม่ตอบหรือปฏิเสธ การชำระเงินรออยู่ในประวัติ ยกเลิกที่นั่นเพื่อปลดล็อกเหรียญ';

  @override
  String get deskErrNotDelivered =>
      'ส่งไม่ถึง การชำระเงินรออยู่ในประวัติ ยกเลิกที่นั่นเพื่อปลดล็อกเหรียญ';

  @override
  String get deskErrInterruptedLock =>
      'ถูกขัดจังหวะเพราะการล็อก การชำระเงินอาจถูกส่งไปแล้ว: ตรวจสอบประวัติหลังปลดล็อก';

  @override
  String deskErrStoredWaits(String detail) {
    return '$detail การชำระเงินรออยู่ในประวัติ ยกเลิกที่นั่นเพื่อปลดล็อกเหรียญ';
  }

  @override
  String get deskErrNodeRefused =>
      'ทั้งสองกระเป๋าเงินลงนามแล้ว แต่โหนดปฏิเสธ ยกเลิกในประวัติเพื่อปลดล็อกเหรียญ';

  @override
  String get deskErrFileNotReadable => 'อ่านไฟล์ไม่ได้';

  @override
  String get deskErrNotTxFile2 => 'ไม่ใช่ไฟล์ชำระเงิน';

  @override
  String get deskErrResponseNotSaved => 'ไม่ได้บันทึกไฟล์ตอบกลับ';

  @override
  String get deskErrCannotCancel => 'ยกเลิกการชำระเงินนี้ไม่ได้';

  @override
  String get deskErrNoLocalNode => 'รุ่นนี้ไม่มีโหนดในเครื่อง';

  @override
  String get deskErrLocalNodeStopped => 'โหนดในเครื่องหยุดแล้ว';

  @override
  String get deskErrNotChangedLocked => 'ไม่ได้เปลี่ยน: กระเป๋าเงินถูกล็อก';

  @override
  String deskErrLocalNodeNotStarted(String detail) {
    return 'โหนดในเครื่องไม่เริ่มทำงาน: $detail';
  }

  @override
  String get deskErrUnknown => 'ข้อผิดพลาดไม่ทราบสาเหตุ';

  @override
  String get deskErrNotServerName => 'ไม่ใช่ชื่อเซิร์ฟเวอร์';

  @override
  String deskErrPortInUse(int port) {
    return 'พอร์ต $port ถูกใช้อยู่';
  }

  @override
  String deskErrPortUnavailable(int port) {
    return 'ใช้พอร์ต $port ไม่ได้';
  }

  @override
  String get deskErrStoppedWithError => 'หยุดเพราะข้อผิดพลาด';

  @override
  String get deskErrPasswordNotChanged =>
      'ไม่ได้เปลี่ยนรหัสผ่าน รหัสผ่านปัจจุบันยังใช้เปิดกระเป๋าเงินได้';

  @override
  String get deskErrHistOtherWallet => 'ข้อมูลของกระเป๋าเงินอื่น';

  @override
  String get deskErrHistOtherChain => 'เครือข่ายไม่ตรง';

  @override
  String get deskErrHistNotOurs => 'ไม่ใช่ไฟล์ข้อมูลกระเป๋าเงิน';

  @override
  String get deskErrHistNewer => 'ไฟล์ใหม่กว่า';

  @override
  String get deskErrHistDamaged => 'ไฟล์เสียหาย';

  @override
  String get deskErrOldGui => 'Epic Wallet รุ่นเก่า';

  @override
  String get deskErrOldCli => 'โปรแกรม epic';

  @override
  String get deskErrOldPicked => 'โฟลเดอร์ที่เลือก';

  @override
  String get deskErrHistTooLarge =>
      'ไฟล์ใหญ่เกินกว่าจะเป็นไฟล์ข้อมูลกระเป๋าเงิน';

  @override
  String get deskErrHistChains => 'ไฟล์มาจากเครือข่ายอื่น';

  @override
  String get deskErrHistOtherWalletText =>
      'ไฟล์ส่งออกจากกระเป๋าเงินที่มีวลีกู้คืนต่างกัน';

  @override
  String get deskErrHistNewerText =>
      'ไฟล์นี้สร้างจากแอปเวอร์ชันใหม่กว่า อัปเดตแอปแล้วจึงนำเข้า';

  @override
  String get deskErrHistDamagedText => 'ไฟล์ไม่ครบหรือถูกแก้ไข';

  @override
  String get deskErrHistNotOursText => 'ไฟล์นี้ไม่ได้สร้างจาก BT Wallet';

  @override
  String get deskDataHttpEnter => 'ใส่ที่อยู่ของผู้รับ';

  @override
  String get deskDataHttpScheme => 'ขึ้นต้นด้วย https:// หรือ http://';

  @override
  String get deskDataHttpOnion => 'ที่อยู่ onion ต้องใช้ Tor';

  @override
  String get deskDataHttpNot => 'ไม่ใช่ที่อยู่ http(s)';

  @override
  String get deskDataHttpPort => 'พอร์ตต้องอยู่ระหว่าง 1 ถึง 65535';

  @override
  String get deskDataUpdTimeout => 'เซิร์ฟเวอร์อัปเดตไม่ตอบสนอง';

  @override
  String get deskDataUpdUnreachable => 'เข้าถึงเซิร์ฟเวอร์อัปเดตไม่ได้';

  @override
  String deskDataUpdStatus(int status) {
    return 'เซิร์ฟเวอร์อัปเดตผิดพลาด ($status)';
  }

  @override
  String get deskDataUpdNone => 'ยังไม่มีข้อมูลอัปเดตสำหรับเดสก์ท็อป';

  @override
  String get deskNodeBehind => 'ตามหลัง';

  @override
  String get deskNodeNotAnswering => 'ไม่ตอบสนอง';

  @override
  String get deskNodeChecking => 'กำลังตรวจสอบ';

  @override
  String get deskNodeStarting => 'กำลังเริ่ม';

  @override
  String get deskNodeStalled => 'ค้าง';

  @override
  String get deskNodeFailed => 'ล้มเหลว';

  @override
  String get deskNodeStopped => 'หยุดอยู่';

  @override
  String get deskNodeMarkerNoAnswer => 'ไม่ตอบสนอง';

  @override
  String deskNodeMarkerBehind(String count) {
    return 'ตามหลัง $count';
  }

  @override
  String get deskNodeMarkerStarting => 'กำลังเริ่ม';

  @override
  String get deskNodeMarkerStalled => 'ค้าง';

  @override
  String get deskNodeMarkerFailed => 'ล้มเหลว';

  @override
  String get deskNodeMarkerStopped => 'หยุดอยู่';

  @override
  String deskNodeHostSince(String host, String time) {
    return '$host · ตั้งแต่ $time';
  }

  @override
  String get deskNodeNotAnsweringLine => 'โหนดไม่ตอบสนอง';

  @override
  String deskNodeLatency(String ms) {
    return '$ms ms';
  }

  @override
  String deskNodeLatencyOverTor(String ms) {
    return '$ms ms ผ่าน Tor';
  }

  @override
  String deskNodeNewerOut(String version) {
    return 'มี $version แล้ว';
  }

  @override
  String get deskNodeBehindLine => 'ตามหลังเครือข่าย กำลังตามให้ทัน';

  @override
  String deskNodeHeightOf(String height, String total) {
    return '$height จาก $total';
  }

  @override
  String get deskNodeAtTip => 'ซิงค์แล้ว';

  @override
  String get deskNodeLocal => 'โหนดในเครื่อง';

  @override
  String get deskNodeConnectingPeers => 'กำลังเชื่อมต่อ peer';

  @override
  String deskNodeUsingUntilSynced(String host) {
    return 'ใช้ $host จนกว่าจะซิงค์เสร็จ';
  }

  @override
  String get deskNodeNothingUntilSynced => 'ส่งไม่ได้จนกว่าจะซิงค์เสร็จ';

  @override
  String deskNodePeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เชื่อมต่อ $count peer',
    );
    return '$_temp0';
  }

  @override
  String deskNodeRunning(String duration) {
    return 'ทำงานมา $duration';
  }

  @override
  String deskNodeStillUsing(String host) {
    return 'ยังใช้ $host อยู่ อีกไม่นานโหนดในเครื่องจะทำงานแทน';
  }

  @override
  String get deskNodeNoProgress => 'ไม่คืบหน้า 5 นาที รีสตาร์ทไปแล้วหนึ่งครั้ง';

  @override
  String deskNodeUsingMeanwhile(String host) {
    return 'ใช้ $host ระหว่างนี้';
  }

  @override
  String get deskNodeStartIt => 'เริ่มได้ที่ การตั้งค่า › โหนด';

  @override
  String deskNodeFailPort(String port) {
    return 'พอร์ต $port ถูกโปรแกรมอื่นใช้อยู่';
  }

  @override
  String get deskNodeFailDisk => 'พื้นที่ดิสก์ไม่พอ';

  @override
  String get deskNodeFailMissing => 'ไม่พบโปรแกรมโหนด';

  @override
  String get deskNodeFailExited => 'โปรแกรมโหนดหยุดทำงาน';

  @override
  String deskNodeFailExitedCode(String code) {
    return 'โปรแกรมโหนดหยุดทำงาน (exit code $code)';
  }

  @override
  String get deskNodeFailDefault => 'โหนดไม่เริ่มทำงาน';

  @override
  String get deskNodeStageWaiting => 'กำลังเชื่อมต่อ peer';

  @override
  String get deskNodeStageHeaders => 'header';

  @override
  String get deskNodeStageChainDownload => 'ดาวน์โหลดสถานะบล็อกเชน';

  @override
  String get deskNodeStageKernels => 'ตรวจสอบบล็อกเชน';

  @override
  String get deskNodeStageRangeProofs => 'ตรวจ range proof';

  @override
  String get deskNodeStageProcessing => 'ประมวลผลสถานะบล็อกเชน';

  @override
  String get deskNodeStageBlocks => 'บล็อก';

  @override
  String get deskNodeStageCompacting => 'บีบอัดข้อมูล';

  @override
  String get deskNodeStageStopping => 'กำลังหยุด';

  @override
  String get deskNodeStageSyncing => 'กำลังซิงค์';

  @override
  String get deskNodeLineWaiting => 'กำลังเชื่อมต่อ peer';

  @override
  String deskNodeLineHeaders(String done, String total) {
    return 'Header · $done จาก $total';
  }

  @override
  String get deskNodeLineHeadersBare => 'Header';

  @override
  String deskNodeLineChain(String done, String total) {
    return 'สถานะบล็อกเชน · $done จาก $total GB';
  }

  @override
  String get deskNodeLineChainBare => 'สถานะบล็อกเชน';

  @override
  String deskNodeLineKernels(String done, String total) {
    return 'ตรวจสอบบล็อกเชน · $done จาก $total ล้าน';
  }

  @override
  String get deskNodeLineKernelsBare => 'ตรวจสอบบล็อกเชน';

  @override
  String deskNodeLineRangeProofs(String done, String total) {
    return 'ตรวจ range proof · $done จาก $total ล้าน';
  }

  @override
  String get deskNodeLineRangeProofsBare => 'ตรวจ range proof';

  @override
  String get deskNodeLineProcessing => 'กำลังประมวลผลสถานะบล็อกเชน';

  @override
  String deskNodeLineBlocks(String done, String total) {
    return 'บล็อก · $done จาก $total';
  }

  @override
  String get deskNodeLineBlocksBare => 'บล็อก';

  @override
  String get deskNodeLineCompacting => 'กำลังบีบอัดข้อมูลบล็อกเชน';

  @override
  String get deskNodeLineStopping => 'กำลังหยุด…';

  @override
  String get deskNodeLineSyncing => 'กำลังซิงค์';

  @override
  String deskNodeDurationHm(int hours, int minutes) {
    return '$hours ชั่วโมง $minutes นาที';
  }

  @override
  String deskNodeDurationM(int minutes) {
    return '$minutes นาที';
  }

  @override
  String get deskTorNetworkLabel => 'เครือข่าย Tor';

  @override
  String get deskTorNetworkHint => 'การใช้งานเครือข่ายจะผ่านเครือข่าย Tor';

  @override
  String get deskTorNodeOver => 'ผ่าน Tor';

  @override
  String get deskTorNodeNotEncrypted => 'ไม่เข้ารหัสหลังออกจาก Tor';

  @override
  String get deskTorNodeWaits => 'รอจนกว่า Tor จะเชื่อมต่อ';

  @override
  String get deskRecvTitle => 'รับ';

  @override
  String get deskRecvReceiving => 'การรับ';

  @override
  String deskRecvTurnOnFailed(String method) {
    return 'ไม่ได้เปิด $method';
  }

  @override
  String deskRecvTurnOffFailed(String method) {
    return 'ไม่ได้ปิด $method';
  }

  @override
  String get deskRecvOtherWays => 'วิธีรับแบบอื่น';

  @override
  String get deskRecvSettings => 'การตั้งค่า';

  @override
  String get deskRecvTorNotConnected => 'Tor ไม่ได้เชื่อมต่อ';

  @override
  String get deskRecvTorStarting => 'Tor กำลังเริ่ม';

  @override
  String get deskRecvTorDownText =>
      'Tor เชื่อมต่อไม่ได้ ลองอีกครั้ง หรือปิด Tor';

  @override
  String get deskRecvTorStartingText =>
      'ที่อยู่จะเข้าถึงได้เมื่อ Tor เชื่อมต่อ';

  @override
  String get deskRecvTryAgain => 'ลองอีกครั้ง';

  @override
  String get deskRecvTagPaused => 'หยุดชั่วคราว';

  @override
  String get deskRecvTagStarting => 'กำลังเริ่ม';

  @override
  String get deskRecvTagNotReachable => 'เข้าถึงไม่ได้';

  @override
  String get deskRecvAddressUnreadable =>
      'อ่านที่อยู่ไม่ได้ เปิดหน้า รับ อีกครั้งในอีกสักครู่';

  @override
  String get deskRecvEpicboxAddress => 'ที่อยู่ Epicbox แบบเดิม';

  @override
  String get deskRecvCopyEpicbox => 'คัดลอกที่อยู่ Epicbox';

  @override
  String get deskRecvEpicboxIntro => 'แชร์ที่อยู่เพื่อรับการชำระเงิน';

  @override
  String get deskRecvCheckSix =>
      'เมื่ออ่านออกเสียง ให้ตรวจ 6 ตัวแรกและ 6 ตัวสุดท้าย';

  @override
  String get deskRecvHttpAddress => 'ที่อยู่ ลิงก์ · HTTP';

  @override
  String get deskRecvCopyHttp => 'คัดลอกที่อยู่ ลิงก์ · HTTP';

  @override
  String get deskRecvHttpIntro =>
      'สำหรับกระเป๋าเงินในเครือข่ายภายในเดียวกัน ขณะที่กระเป๋าเงินนี้เปิดอยู่';

  @override
  String get deskRecvDirectTor => 'ที่อยู่ ลิงก์ · Tor';

  @override
  String get deskRecvTorAddress => 'ที่อยู่ ลิงก์ · Tor';

  @override
  String get deskRecvCopyTor => 'คัดลอกที่อยู่ Tor';

  @override
  String get deskRecvTorOnion =>
      'บางกระเป๋าเงินแสดงที่อยู่โดยไม่มี .onion ทั้งสองแบบคือที่อยู่เดียวกัน';

  @override
  String get deskRecvFiles => 'ไฟล์ชำระเงิน';

  @override
  String get deskRecvSignTitle => 'ลงนามไฟล์ชำระเงิน';

  @override
  String get deskRecvOpen => 'เปิด';

  @override
  String get deskRecvFinalizeTitle => 'ทำให้เสร็จด้วยไฟล์ตอบกลับ';

  @override
  String deskRecvSwitchLabel(String title) {
    return '$title, การรับ';
  }

  @override
  String get deskSendStrategySmallest => 'เล็กสุด';

  @override
  String get deskSendStrategyAll => 'ทั้งหมด';

  @override
  String get deskSendBalanceAfter => 'ยอดคงเหลือหลังส่ง';

  @override
  String get deskSendSpendableWhile => 'ใช้ได้ระหว่างรอยืนยัน';

  @override
  String deskSendSplitLine(int outputs, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      outputs,
      locale: localeName,
      other: 'แยกเงินทอนเป็น $outputs เอาต์พุต (+ค่าธรรมเนียม $fee EPIC)',
    );
    return '$_temp0';
  }

  @override
  String deskSendSplitWhy(int outputs, String each) {
    String _temp0 = intl.Intl.pluralLogic(
      outputs,
      locale: localeName,
      other:
          'เพื่อให้การชำระเงินครั้งถัดไปไม่ต้องรอให้ครั้งนี้ยืนยัน เงินทอนจะกลับมาเป็น $outputs เอาต์พุต เอาต์พุตละประมาณ $each EPIC แทนที่จะเป็นเอาต์พุตเดียว',
    );
    return '$_temp0';
  }

  @override
  String get deskSendSplitWhyLabel => 'ทำไมจึงแยกเงินทอน';

  @override
  String deskSendLockNoChange(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ไม่มีเงินทอน: ใช้ $count เอาต์พุตพอดี ไม่มีอะไรต้องรอ',
    );
    return '$_temp0';
  }

  @override
  String deskSendLockAll(int count, String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'การยืนยัน $blocks ครั้ง',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ทุกอย่างถูกล็อก: $count เอาต์พุต $amount EPIC จนกว่าจะมี$_temp0',
    );
    return '$_temp1';
  }

  @override
  String deskSendLockSome(int count, String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'การยืนยัน $blocks ครั้ง',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เอาต์พุตถูกล็อก $amount EPIC จนกว่าจะมี$_temp0',
    );
    return '$_temp1';
  }

  @override
  String deskSendStrategyLine(int count, String strategy) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'วิธีเลือกสำหรับการชำระเงินนี้: $strategy · $count เอาต์พุต',
    );
    return '$_temp0';
  }

  @override
  String deskSendReviewSplit(int outputs, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      outputs,
      locale: localeName,
      other: 'แยกเงินทอนเป็น $outputs เอาต์พุต (+$fee EPIC)',
    );
    return '$_temp0';
  }

  @override
  String deskSendReviewSetAsideNone(String locked) {
    return '$locked EPIC ออกไปทั้งจำนวน ไม่มีส่วนที่กันไว้';
  }

  @override
  String deskSendReviewSetAsideAll(String locked, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '($blocks บล็อก)',
    );
    return 'ทั้งหมด: $locked EPIC ถูกกันไว้จนกว่าการชำระเงินนี้จะได้รับการยืนยัน $_temp0 ไม่เหลือยอดที่ใช้ได้';
  }

  @override
  String deskSendReviewSetAsideEverything(String locked, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '($blocks บล็อก)',
    );
    return '$locked EPIC ถูกกันไว้จนกว่าการชำระเงินนี้จะได้รับการยืนยัน $_temp0 ระหว่างนี้ไม่มียอดอื่นที่ใช้ได้';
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
      other: '($blocks บล็อก)',
    );
    return '$locked EPIC ถูกกันไว้จนกว่าการชำระเงินนี้จะได้รับการยืนยัน $_temp0 $spendable EPIC ยังใช้ได้';
  }

  @override
  String get deskSendFactLocks => 'ล็อก';

  @override
  String get deskSendFactStrategy => 'วิธีเลือก';

  @override
  String deskSendFactStrategyValue(String strategy) {
    return 'เอาต์พุต$strategy สำหรับการชำระเงินนี้';
  }

  @override
  String get deskSendAdvSmallest => '· เอาต์พุตเล็กสุด';

  @override
  String get deskSendAdvSmallestNoSplit => '· เอาต์พุตเล็กสุด ไม่แยกเงินทอน';

  @override
  String get deskSendAdvAll => '· เอาต์พุตทั้งหมด';

  @override
  String get deskSendAdvAllNoSplit => '· เอาต์พุตทั้งหมด ไม่แยกเงินทอน';

  @override
  String get deskSendAdvanced => 'ตัวเลือกการส่ง';

  @override
  String get deskSendAdvStrategy => 'วิธีเลือกสำหรับการชำระเงินนี้';

  @override
  String get deskSendAdvSmallestText =>
      'ใช้เอาต์พุตเล็กสุดที่พอสำหรับจำนวนนี้ ส่วนที่เหลือยังใช้ได้';

  @override
  String get deskSendAdvAllText =>
      'ใช้ทุกเอาต์พุตที่ใช้ได้และคืนเงินทอนเป็นเอาต์พุตเดียว ทุกอย่างถูกล็อกจนกว่าจะยืนยัน หลังจากนั้นจะมีเอาต์พุตน้อยลงแต่ใหญ่ขึ้น';

  @override
  String get deskSendDefaultTag => 'ค่าเริ่มต้น';

  @override
  String get deskSendAdvAllNote => 'การส่งยอดทั้งหมดจะใช้ทุกเอาต์พุต';

  @override
  String get deskSendAdvSplit => 'แยกเงินทอน';

  @override
  String get deskSendAdvSplitText =>
      'คืนเงินทอนเป็นหลายเอาต์พุตเมื่อจะเหลือน้อย เพื่อให้การชำระเงินครั้งถัดไปไม่ต้องรอ';

  @override
  String get deskSendAdvDefaults => 'เฉพาะการชำระเงินนี้ ค่าเริ่มต้น: ';

  @override
  String get deskSendAdvOutputsLink => 'เอาต์พุต';

  @override
  String get deskSendPickNone => 'ยังไม่มีผู้ติดต่อ';

  @override
  String get deskSendPickNoneText =>
      'บันทึกผู้รับไว้ในผู้ติดต่อ แล้วเลือกจากที่นี่';

  @override
  String get deskSendPickOpen => 'เปิดผู้ติดต่อ';

  @override
  String deskSendPickNoMatch(String query) {
    return 'ไม่พบผู้ติดต่อที่ตรงกับ “$query”';
  }

  @override
  String get deskSendPickTitle => 'เลือกผู้ติดต่อ';

  @override
  String get deskSendPickDesc => 'ที่อยู่จะถูกใส่ในช่องผู้รับ';

  @override
  String get deskSendPickSearch => 'ค้นหาผู้ติดต่อ';

  @override
  String get deskSendTitle => 'ส่ง';

  @override
  String get deskSendErrNoAddress => 'ใส่ที่อยู่ที่จะส่งไป';

  @override
  String get deskSendErrEpicbox => 'ไม่ใช่ที่อยู่ Epicbox ที่ถูกต้อง';

  @override
  String get deskSendErrOwn => 'นี่คือที่อยู่ของกระเป๋าเงินนี้เอง';

  @override
  String get deskSendNoAnswer => 'ผู้รับไม่ตอบ ไม่ได้ส่งสิ่งใด';

  @override
  String get deskSendTorOnFailed => 'ไม่ได้เปิด Tor';

  @override
  String get deskSendTorOffFailed => 'ไม่ได้ปิด Tor';

  @override
  String get deskSendEpicboxOnFailed => 'ไม่ได้เปิด Epicbox';

  @override
  String get deskSendNothingSpendable => 'ไม่มียอดที่ใช้ได้ให้ส่ง';

  @override
  String get deskSendAllFailed =>
      'คำนวณจำนวนที่ส่งได้ไม่สำเร็จ ลองอีกครั้งในอีกสักครู่';

  @override
  String get deskSendErrAmountEnter => 'ใส่จำนวน';

  @override
  String get deskSendErrAmountDecimals => 'EPIC มีทศนิยมได้ไม่เกิน 8 ตำแหน่ง';

  @override
  String get deskSendErrAmountZero => 'จำนวนต้องมากกว่า 0';

  @override
  String get deskSendErrAmountMore => 'มากกว่ายอดที่ใช้ได้';

  @override
  String get deskSendFileReadyTitle => 'ไฟล์ชำระเงินพร้อมแล้ว';

  @override
  String get deskSendFileReadyText =>
      'ให้ไฟล์นี้กับผู้รับ แล้วทำการชำระเงินให้เสร็จด้วยไฟล์ตอบกลับที่ได้กลับมา';

  @override
  String get deskSendFinalize => 'ทำให้เสร็จ';

  @override
  String get deskSendNewSend => 'ส่งอีกรายการ';

  @override
  String get deskSendNodeNotSynced => 'โหนดยังไม่ซิงค์';

  @override
  String get deskSendNodeSyncing => 'ส่งได้เมื่อโหนดซิงค์เสร็จ';

  @override
  String get deskSendTorBlocked => 'Tor ไม่ได้เชื่อมต่อ';

  @override
  String get deskSendTorBlockedText =>
      'จะไม่ส่งสิ่งใดจนกว่า Tor จะเชื่อมต่อ หรือจนกว่าจะปิด Tor';

  @override
  String get deskSendTorStarting => 'Tor กำลังเริ่ม';

  @override
  String get deskSendTorStartingText => 'การส่งจะรอ Tor';

  @override
  String get deskSendEpicboxOff => 'Epicbox ปิดอยู่';

  @override
  String deskSendEpicboxOffTab(String method) {
    return 'เปิดที่อยู่ Epicbox แบบเดิมเพื่อส่งผ่าน Epicbox หรือใช้ $method';
  }

  @override
  String get deskSendEpicboxTurnOn => 'เปิดที่อยู่ Epicbox แบบเดิม';

  @override
  String get deskSendDoneViaEpicbox =>
      'ส่งให้ Epicbox แล้ว จะสำเร็จเมื่อผู้รับตอบ';

  @override
  String get deskSendViewTx => 'ดูในประวัติ';

  @override
  String get deskSendFailedTitle => 'ส่งไม่สำเร็จ';

  @override
  String get deskSendReviewAgain => 'ตรวจสอบอีกครั้ง';

  @override
  String get deskSendTo => 'ถึง';

  @override
  String get deskSendToHelp =>
      'วางที่อยู่หรือลิงก์ชำระเงิน หรือพิมพ์ชื่อผู้ติดต่อ';

  @override
  String get deskSendToHint => 'ที่อยู่ ลิงก์ชำระเงิน หรือผู้ติดต่อ';

  @override
  String get deskSendToSem => 'ผู้รับ';

  @override
  String get deskSendClearTo => 'ล้างผู้รับ';

  @override
  String get deskSendContacts => 'ผู้ติดต่อ';

  @override
  String get deskSendNeedsTor => 'ลิงก์ · Tor ต้องใช้ Tor';

  @override
  String get deskSendNeedsTorText =>
      'ที่อยู่ onion เข้าถึงได้ผ่าน Tor เท่านั้น';

  @override
  String get deskSendNoTorBuild => 'รุ่นนี้ไม่มี Tor';

  @override
  String get deskSendTurnOnTor => 'เปิด Tor';

  @override
  String get deskSendHttpClearnet => 'ลิงก์ · HTTP ส่งตรง ไม่ผ่าน Tor';

  @override
  String get deskSendClear => 'ล้าง';

  @override
  String get deskSendAmount => 'จำนวน';

  @override
  String get deskSendAvailableNone => 'ใช้ได้ —';

  @override
  String deskSendAvailable(String amount) {
    return 'ใช้ได้ $amount EPIC';
  }

  @override
  String get deskSendAmountSem => 'จำนวนเป็น EPIC';

  @override
  String get deskSendAllButton => 'สูงสุด';

  @override
  String get deskSendConfirmingHidden =>
      'ยอดคงเหลือบางส่วนยังกำลังยืนยันและยังส่งไม่ได้';

  @override
  String deskSendConfirming(String amount) {
    return '$amount EPIC ยังกำลังยืนยันและยังส่งไม่ได้';
  }

  @override
  String get deskSendMessage => 'ข้อความ';

  @override
  String get deskSendMessageHelp => 'ผู้รับเห็นข้อความนี้';

  @override
  String get deskSendHintSent => 'ส่งแล้ว';

  @override
  String get deskSendHintNode => 'รอโหนดซิงค์';

  @override
  String get deskSendHintEpicbox => 'รอ Epicbox เชื่อมต่อ';

  @override
  String get deskSendHintTorWait => 'รอ Tor เชื่อมต่อ';

  @override
  String get deskSendHintTorBlocked => 'ลอง Tor อีกครั้ง หรือปิด Tor';

  @override
  String get deskSendHintNeedsTor => 'เปิด Tor เพื่อส่งไปยังที่อยู่ onion';

  @override
  String get deskSendHintFix => 'แก้ช่องที่มีเครื่องหมาย';

  @override
  String get deskSendHintChecking => 'กำลังตรวจสอบค่าธรรมเนียมของจำนวนนี้';

  @override
  String get deskSendHintDefault => 'จะไม่ส่งสิ่งใดก่อนการตรวจสอบ';

  @override
  String get deskSendReviewWaitTor => 'รอ Tor';

  @override
  String get deskSendReviewTorOff => 'Tor ไม่ได้เชื่อมต่อ';

  @override
  String get deskSendReview => 'ตรวจสอบ';

  @override
  String get deskSendSummary => 'สรุป';

  @override
  String get deskSendNetworkFee => 'ค่าธรรมเนียมเครือข่าย';

  @override
  String get deskSendTotal => 'รวม';

  @override
  String get deskSendUpdating =>
      'ยอดคงเหลือกำลังอัปเดตระหว่างที่กระเป๋าเงินสแกน';

  @override
  String get deskSendFileLine1 => 'ไม่ต้องเชื่อมต่อ';

  @override
  String get deskSendMatching => 'ผู้ติดต่อที่ตรงกัน';

  @override
  String deskSendMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ผู้ติดต่อตรงกัน $count ราย',
    );
    return '$_temp0';
  }

  @override
  String get deskSendWrongPassword => 'รหัสผ่านไม่ถูกต้อง';

  @override
  String get deskSendNotConfirmed =>
      'ยังไม่ได้รับการยืนยัน ตรวจสอบในประวัติก่อนส่งอีกครั้ง';

  @override
  String get deskSendViaEpicbox => 'Epicbox (ผู้รับออฟไลน์อยู่ก็ได้)';

  @override
  String get deskSendViaDirect =>
      'ลิงก์ · HTTP (กระเป๋าเงินของผู้รับต้องเปิดอยู่)';

  @override
  String get deskSendViaTor => 'ลิงก์ · Tor (กระเป๋าเงินของผู้รับต้องเปิดอยู่)';

  @override
  String get deskSendViaFile => 'ไฟล์ชำระเงิน';

  @override
  String deskSendUsesAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใช้ทั้ง $count เอาต์พุต · เงินทอน 1 เอาต์พุต',
    );
    return '$_temp0';
  }

  @override
  String get deskSendReviewTitle => 'ตรวจสอบและส่ง';

  @override
  String get deskSendReviewDesc =>
      'การชำระเงินจะย้อนกลับไม่ได้เมื่อส่งเข้าเครือข่ายแล้ว';

  @override
  String get deskSendFactTo => 'ถึง';

  @override
  String get deskSendCheckChars =>
      'ตรวจสอบตัวอักษรที่ไฮไลต์ให้ตรงกับที่ผู้รับให้มา';

  @override
  String get deskSendFactMessage => 'ข้อความ';

  @override
  String get deskSendPassword => 'รหัสผ่าน';

  @override
  String get deskSendBusyFile => 'กำลังสร้างไฟล์';

  @override
  String get deskSendBusyTor =>
      'กำลังเข้าถึงกระเป๋าเงินของผู้รับผ่าน Tor… อาจใช้เวลาสักพัก เปิดแอปไว้';

  @override
  String get deskSendBusy =>
      'กำลังส่ง อาจใช้เวลาไม่กี่วินาที เปิดหน้าต่างนี้ไว้';

  @override
  String get deskSendBack => 'ย้อนกลับ';

  @override
  String get deskSendSending => 'กำลังส่ง';

  @override
  String deskSendConfirm(String amount) {
    return 'ส่ง $amount EPIC';
  }

  @override
  String deskSendEpicboxSwitched(String domain) {
    return 'เปลี่ยนเป็น $domain แล้ว';
  }

  @override
  String get deskFinOpenFolder => 'เปิดโฟลเดอร์';

  @override
  String get deskFinFolderNotOpened => 'เปิดโฟลเดอร์ไม่ได้';

  @override
  String get deskFinWrongType => 'ไม่ใช่ไฟล์ตอบกลับ';

  @override
  String get deskFinWrongTypeText =>
      'ไฟล์นี้ไม่ใช่ไฟล์ตอบกลับ เลือกไฟล์ที่ผู้รับส่งคืนมา';

  @override
  String get deskFinUnreadable => 'อ่านไฟล์ไม่ได้';

  @override
  String get deskFinUnreadableText =>
      'อ่านไฟล์ไม่ได้ ไฟล์อาจเสียหายหรือยังคัดลอกไม่เสร็จ';

  @override
  String get deskFinFailed => 'ทำให้เสร็จไม่สำเร็จ';

  @override
  String get deskFinFailedText =>
      'กระเป๋าเงินทำไฟล์นี้ให้เสร็จไม่ได้ ไฟล์อาจเป็นของธุรกรรมอื่น หรือทำให้เสร็จไปแล้ว';

  @override
  String get deskFinNotPosted => 'ไม่ได้ส่งเข้าเครือข่าย';

  @override
  String get deskFinNotPostedText =>
      'ทำธุรกรรมให้เสร็จแล้ว แต่โหนดไม่รับ ตรวจสอบโหนดแล้วลองอีกครั้ง';

  @override
  String get deskFinPickTitle => 'ไฟล์ตอบกลับ';

  @override
  String get deskFinPosted => 'ส่งเข้าเครือข่ายแล้ว';

  @override
  String get deskFinTitle => 'ทำให้เสร็จด้วยไฟล์ตอบกลับ';

  @override
  String get deskFinTryAgain => 'ลองอีกครั้ง';

  @override
  String get deskFinPostedText =>
      'ทำการชำระเงินให้เสร็จและส่งเข้าเครือข่ายแล้ว ติดตามได้ในประวัติ';

  @override
  String get deskFinAnother => 'ทำไฟล์อื่นให้เสร็จ';

  @override
  String get deskFinViewActivity => 'ดูในประวัติ';

  @override
  String get deskFinBusy => 'กำลังทำให้เสร็จและส่งเข้าเครือข่าย';

  @override
  String get deskFinChoose => 'เลือกไฟล์ตอบกลับ';

  @override
  String get deskFinChooseFile => 'เลือกไฟล์';

  @override
  String get deskImpWrongType => 'ไม่ใช่ไฟล์ชำระเงิน';

  @override
  String get deskImpWrongTypeText =>
      'ไม่ใช่ไฟล์ชำระเงิน เลือกไฟล์ .tx ที่ผู้ส่งให้มา';

  @override
  String get deskImpUnreadable => 'อ่านไฟล์ไม่ได้';

  @override
  String get deskImpUnreadableText =>
      'อ่านไฟล์ไม่ได้ ไฟล์อาจเสียหายหรือยังคัดลอกไม่เสร็จ';

  @override
  String get deskImpNoPlace => 'ไม่ได้ลงนาม';

  @override
  String get deskImpNoPlaceText =>
      'ไม่ได้เลือกที่เก็บไฟล์ตอบกลับ จึงไม่ได้ลงนาม';

  @override
  String get deskImpFailed => 'ลงนามไม่สำเร็จ';

  @override
  String get deskImpFailedText =>
      'กระเป๋าเงินลงนามไฟล์นี้ไม่ได้ ไฟล์อาจเป็นของกระเป๋าเงินอื่น หรือใช้ไปแล้ว';

  @override
  String deskImpFailedDetail(String detail) {
    return 'กระเป๋าเงินลงนามไฟล์นี้ไม่ได้ ไฟล์อาจเป็นของกระเป๋าเงินอื่น หรือใช้ไปแล้ว $detail';
  }

  @override
  String get deskImpPickTitle => 'ไฟล์ชำระเงิน';

  @override
  String get deskImpTitle => 'ลงนามไฟล์ชำระเงิน';

  @override
  String get deskImpNoticeTitle => 'การลงนามไม่ได้ใช้จ่ายสิ่งใด';

  @override
  String get deskImpNoticeText =>
      'ส่งไฟล์ตอบกลับคืนให้ผู้ส่งด้วยช่องทางเดียวกับที่ได้รับไฟล์';

  @override
  String get deskImpSaved => 'บันทึกไฟล์ตอบกลับแล้ว';

  @override
  String get deskImpSavedText =>
      'ส่งไฟล์ตอบกลับคืนให้ผู้ส่ง EPIC จะมาถึงเมื่อผู้ส่งทำให้เสร็จ';

  @override
  String get deskImpAmount => 'จำนวน ';

  @override
  String get deskImpAnother => 'ลงนามไฟล์อื่น';

  @override
  String get deskImpBusy => 'กำลังลงนามไฟล์';

  @override
  String get deskImpChoose => 'เลือกไฟล์ชำระเงิน';

  @override
  String get deskImpChooseText =>
      'กระเป๋าเงินจะลงนามและบันทึกไฟล์ตอบกลับให้ผู้ส่ง';

  @override
  String get deskActNotUpdated => 'ไม่ได้อัปเดต';

  @override
  String get deskActSearchHint => 'ค้นหาการชำระเงิน';

  @override
  String get deskActSearchLabel => 'ค้นหาการชำระเงิน';

  @override
  String get deskActClearSearch => 'ล้างการค้นหา';

  @override
  String get deskActRefresh => 'รีเฟรช';

  @override
  String get deskActTitle => 'ประวัติ';

  @override
  String get deskActDetailReceived => 'การชำระเงินขาเข้า';

  @override
  String get deskActDetailSent => 'การชำระเงินขาออก';

  @override
  String get deskActLoading => 'กำลังโหลดการชำระเงิน';

  @override
  String get deskActWaitingNode => 'รอโหนดซิงค์';

  @override
  String get deskActFilterAll => 'ทั้งหมด';

  @override
  String get deskActFilterReceived => 'รับแล้ว';

  @override
  String get deskActFilterSent => 'ส่งแล้ว';

  @override
  String deskActNoMatchTitle(String query) {
    return 'ไม่พบรายการที่ตรงกับ “$query”';
  }

  @override
  String deskActPageOf(int page, int pages) {
    return 'หน้า $page จาก $pages';
  }

  @override
  String get deskActPrevPage => 'หน้าก่อน';

  @override
  String get deskActNextPage => 'หน้าถัดไป';

  @override
  String get deskActPages => 'หน้า';

  @override
  String get deskActColFromTo => 'จาก / ถึง';

  @override
  String get deskActColStatus => 'สถานะ';

  @override
  String get deskActColTime => 'เวลา';

  @override
  String get deskActColAmount => 'จำนวน';

  @override
  String get deskActEmptyTitle => 'ยังไม่มีการชำระเงิน';

  @override
  String get deskActEmptyText => 'การชำระเงินที่ส่งและรับ เรียงจากใหม่สุด';

  @override
  String get deskActShowAddress => 'แสดงที่อยู่';

  @override
  String get deskActReceiveFile => 'รับไฟล์';

  @override
  String get deskConTitle => 'ผู้ติดต่อ';

  @override
  String get deskConLoading => 'กำลังโหลดผู้ติดต่อ';

  @override
  String get deskConNewTitle => 'ผู้ติดต่อใหม่';

  @override
  String get deskConEditTitle => 'แก้ไขผู้ติดต่อ';

  @override
  String get deskConDetailsTitle => 'รายละเอียด';

  @override
  String get deskConSearchHint => 'ชื่อหรือที่อยู่';

  @override
  String get deskConSearchLabel => 'ค้นหาผู้ติดต่อ';

  @override
  String get deskConClearSearch => 'ล้างการค้นหา';

  @override
  String deskConCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ผู้ติดต่อ $count ราย',
    );
    return '$_temp0';
  }

  @override
  String get deskConNoMatches => 'ไม่พบ';

  @override
  String deskConMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'พบ $count ราย',
    );
    return '$_temp0';
  }

  @override
  String get deskConSortName => 'ชื่อ';

  @override
  String get deskConSortRecent => 'ล่าสุด';

  @override
  String get deskConNone => 'ยังไม่มีผู้ติดต่อ';

  @override
  String get deskConNoMatchList => 'ไม่มีผู้ติดต่อที่ตรงกัน';

  @override
  String get deskConAdd => 'เพิ่มผู้ติดต่อ';

  @override
  String get deskConIdle => 'เลือกผู้ติดต่อ';

  @override
  String get deskConEmptyTitle => 'ยังไม่มีผู้ติดต่อ';

  @override
  String get deskConEmptyText => 'ผู้ติดต่อคือชื่อที่ตั้งให้ที่อยู่';

  @override
  String get deskConSendToAddress => 'ส่งไปยังที่อยู่';

  @override
  String deskConLastTx(String when) {
    return 'การชำระเงินล่าสุด: $when';
  }

  @override
  String get deskConSend => 'ส่ง';

  @override
  String get deskConEdit => 'แก้ไข';

  @override
  String get deskConStar => 'ติดดาว';

  @override
  String get deskConUnstar => 'เลิกติดดาว';

  @override
  String get deskConDelete => 'ลบ';

  @override
  String get deskConNotDeleted => 'ไม่ได้ลบ';

  @override
  String deskConDeleted(String name) {
    return 'ลบ $name แล้ว';
  }

  @override
  String get deskConNote => 'โน้ต';

  @override
  String deskConTxWith(String name) {
    return 'การชำระเงินกับ $name';
  }

  @override
  String get deskConAllTx => 'การชำระเงินทั้งหมด';

  @override
  String get deskConTxNone =>
      'ยังไม่มีการชำระเงินกับผู้ติดต่อนี้ รายการที่ทำจากหน้า ส่ง จะแสดงที่นี่';

  @override
  String get deskConTxReceived => 'ได้รับแล้ว';

  @override
  String get deskConTxSent => 'ส่งแล้ว';

  @override
  String get deskConErrName => 'ตั้งชื่อผู้ติดต่อ';

  @override
  String get deskConErrAddressEmpty => 'ใส่ที่อยู่';

  @override
  String get deskConErrAddressInvalid =>
      'ที่อยู่ไม่ถูกต้อง ใช้ที่อยู่ Epicbox (es5x…@เซิร์ฟเวอร์) ที่อยู่ลิงก์ (https://…) ที่อยู่ onion (….onion) หรือลิงก์ epic1 (epic:epic1…)';

  @override
  String get deskConAddPicture => 'เพิ่มรูป';

  @override
  String get deskConChangePicture => 'เปลี่ยนรูป';

  @override
  String get deskConRemovePicture => 'ลบ';

  @override
  String get deskConPictureHelp =>
      'PNG, JPEG, WebP หรือ GIF ไม่เกิน 10 MB แอปเก็บสำเนาขนาดเล็กไว้';

  @override
  String get deskConFieldName => 'ชื่อ';

  @override
  String get deskConFieldAddress => 'ที่อยู่';

  @override
  String get deskConSaveFailed => 'ไม่ได้บันทึกผู้ติดต่อ';

  @override
  String get deskConSave => 'บันทึกผู้ติดต่อ';

  @override
  String deskConDeleteTitle(String name) {
    return 'ลบ $name ไหม?';
  }

  @override
  String get deskConDeleteBody =>
      'ลบผู้ติดต่อ การชำระเงินที่ผ่านมายังอยู่ในประวัติ ย้อนกลับไม่ได้';

  @override
  String get deskConKeep => 'เก็บผู้ติดต่อไว้';

  @override
  String get deskConDeleteAction => 'ลบผู้ติดต่อ';

  @override
  String get deskOutNotUpdated => 'ไม่ได้อัปเดต';

  @override
  String get deskOutTitle => 'เอาต์พุต';

  @override
  String get deskOutRefresh => 'รีเฟรช';

  @override
  String get deskOutLockedNote =>
      'เอาต์พุตที่ถูกล็อกกำลังถูกใช้โดยธุรกรรมที่กำลังดำเนินอยู่ เงินทอนแสดงอยู่ใต้ ล็อกในการส่ง และยังไม่นับใน รวม จนกว่าธุรกรรมจะสำเร็จ ดังนั้น รวม จึงนับเหรียญเพียงครั้งเดียว';

  @override
  String get deskOutIntro =>
      'เอาต์พุตคือชิ้นส่วนที่ประกอบเป็นยอดคงเหลือ การชำระเงินจะใช้เอาต์พุตทั้งชิ้นและคืนเงินทอนเป็นเอาต์พุตใหม่';

  @override
  String deskOutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เอาต์พุต',
    );
    return '$_temp0';
  }

  @override
  String deskOutCardWait(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'การยืนยัน $blocks ครั้ง',
    );
    return 'รอจนกว่าธุรกรรมที่กำลังดำเนินอยู่จะมี$_temp0';
  }

  @override
  String get deskOutSplitNothing => 'ยังไม่มีอะไรให้แยก';

  @override
  String deskOutSplitSpends(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใช้ $count เอาต์พุต',
    );
    return '$_temp0';
  }

  @override
  String deskOutSplitSpendsFee(int count, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใช้ $count เอาต์พุต ค่าธรรมเนียมอย่างน้อย $fee EPIC',
    );
    return '$_temp0';
  }

  @override
  String get deskOutConsNothing => 'ยังไม่มีอะไรให้รวม';

  @override
  String get deskOutConsOne =>
      'ไม่มีอะไรให้รวม: มีเอาต์พุตที่ใช้ได้เพียงเอาต์พุตเดียว';

  @override
  String deskOutConsInto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'รวม $count เอาต์พุตเป็น 1',
    );
    return '$_temp0';
  }

  @override
  String deskOutConsIntoFee(int count, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'รวม $count เอาต์พุตเป็น 1 ค่าธรรมเนียม $fee EPIC',
    );
    return '$_temp0';
  }

  @override
  String get deskOutSplitCardTitle => 'แยก';

  @override
  String get deskOutSplitCardText =>
      'สร้างเอาต์พุตเพิ่มจากยอดคงเหลือที่ใช้ได้ เพื่อให้ชำระเงินติดต่อกันหลายครั้งได้โดยไม่ต้องรอ';

  @override
  String get deskOutSplitCardButton => 'แยก…';

  @override
  String get deskOutConsCardTitle => 'รวม';

  @override
  String get deskOutConsCardText =>
      'รวมทุกเอาต์พุตที่ใช้ได้เป็นเอาต์พุตเดียว ค่าธรรมเนียมของการชำระเงินครั้งถัดไปจะน้อยลง ทุกอย่างจะถูกล็อกจนกว่าจะได้รับการยืนยัน';

  @override
  String get deskOutConsCardButton => 'รวม…';

  @override
  String get deskOutNotLoadedTitle => 'โหลดเอาต์พุตไม่ได้';

  @override
  String get deskOutNotLoadedText => 'รีเฟรชเพื่อลองอีกครั้ง';

  @override
  String get deskOutLoading => 'กำลังโหลดข้อมูลกระเป๋าเงิน';

  @override
  String get deskOutNoneTitle => 'ยังไม่มีเอาต์พุต';

  @override
  String get deskOutNoneText => 'การชำระเงินแรกที่ได้รับจะสร้างเอาต์พุตขึ้นมา';

  @override
  String get deskOutFilterAll => 'ทั้งหมด';

  @override
  String get deskOutFilterSpendable => 'ใช้ได้';

  @override
  String get deskOutFilterConfirming => 'กำลังยืนยัน';

  @override
  String get deskOutFilterLocked => 'ถูกล็อก';

  @override
  String get deskOutSearchHint => 'Commitment';

  @override
  String get deskOutSearchLabel => 'ค้นหาเอาต์พุต';

  @override
  String get deskOutClearSearch => 'ล้างการค้นหา';

  @override
  String get deskOutShowSpent => 'แสดงที่ใช้ไปแล้ว';

  @override
  String get deskOutNoMatchTitle => 'ไม่มีเอาต์พุตที่ตรงกัน';

  @override
  String get deskOutNoMatchText => 'ลอง commitment อื่น หรือล้างตัวกรอง';

  @override
  String get deskOutClearFilter => 'ล้างตัวกรอง';

  @override
  String get deskOutTileSpendable => 'ใช้ได้';

  @override
  String get deskOutTileConfirming => 'กำลังยืนยัน';

  @override
  String get deskOutTileImmature => 'รางวัลการขุด';

  @override
  String get deskOutTileLocked => 'ล็อกในการส่ง';

  @override
  String get deskOutTileTotal => 'รวม';

  @override
  String get deskOutStrategyTitle => 'วิธีเลือกสำหรับการส่ง';

  @override
  String get deskOutStrategySmallest => 'เล็กสุด';

  @override
  String get deskOutStrategyAll => 'ทั้งหมด';

  @override
  String get deskOutStrategyHelpTitle => 'เล็กสุด หรือ ทั้งหมด';

  @override
  String get deskOutSplitChangeTitle => 'แยกเงินทอน';

  @override
  String get deskOutSplitChangeText =>
      'เมื่อการชำระเงินจะทำให้เหลือเอาต์พุตที่ใช้ได้น้อยกว่า 3 และเงินทอนมีอย่างน้อย 1 EPIC เงินทอนจะกลับมาเป็นเอาต์พุตสูงสุด 4 เอาต์พุต เอาต์พุตละอย่างน้อย 0.5 EPIC มีค่าใช้จ่าย 0.004 EPIC ต่อเอาต์พุตที่เพิ่ม';

  @override
  String get deskOutColValue => 'มูลค่า';

  @override
  String get deskOutColStatus => 'สถานะ';

  @override
  String get deskOutColConfirmations => 'การยืนยัน';

  @override
  String get deskOutColHeight => 'ความสูง';

  @override
  String get deskOutColTransaction => 'ธุรกรรม';

  @override
  String get deskOutColCommitment => 'Commitment';

  @override
  String get deskOutStatusSpendable => 'ใช้ได้';

  @override
  String get deskOutStatusConfirming => 'กำลังยืนยัน';

  @override
  String deskOutConfirmations(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ยืนยัน $number ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get deskOutStatusAwaiting => 'รอคำตอบ';

  @override
  String get deskOutNoteWaitingSender => 'รอผู้ส่ง';

  @override
  String get deskOutStatusUnpaid => 'ใบแจ้งหนี้ยังไม่ชำระ';

  @override
  String get deskOutNoteNotInBalance => 'ไม่นับในยอดคงเหลือ';

  @override
  String get deskOutStatusImmature => 'รอครบกำหนด';

  @override
  String deskOutNoteBlocksToGo(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ยืนยันอีก $number ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get deskOutStatusMining => 'การขุด';

  @override
  String get deskOutStatusLocked => 'ถูกล็อก';

  @override
  String deskOutNoteBySend(int id) {
    return 'โดยการส่ง #$id';
  }

  @override
  String deskOutNoteByPendingSend(String date) {
    return 'โดยการส่งที่รอดำเนินการ · $date';
  }

  @override
  String get deskOutStatusSpent => 'ใช้ไปแล้ว';

  @override
  String deskOutTxReceived(String date) {
    return 'รับเมื่อ $date';
  }

  @override
  String deskOutTxSent(String date) {
    return 'ส่งเมื่อ $date';
  }

  @override
  String deskOutCopyCommitment(String short) {
    return 'คัดลอก commitment $short';
  }

  @override
  String deskOutSplitSpentPart(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เอาต์พุต ($amount EPIC)',
    );
    return '$_temp0';
  }

  @override
  String deskOutSplitMadePart(int count, String amount) {
    return '$count เอาต์พุต เอาต์พุตละประมาณ $amount EPIC';
  }

  @override
  String deskOutConsMadePart(String amount) {
    return 'เอาต์พุตเดียว $amount EPIC';
  }

  @override
  String deskOutSplitDialogText(String spent, String made, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'การยืนยัน $blocks ครั้ง',
    );
    return 'ใช้ $spent และสร้าง $made ทุกอย่างที่ใช้ได้จะถูกล็อกจนกว่าจะมี$_temp0';
  }

  @override
  String deskOutConsDialogText(String spent, String made, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'การยืนยัน $blocks ครั้ง',
    );
    return 'ใช้ $spent และสร้าง $made ทุกอย่างที่ใช้ได้จะถูกล็อกจนกว่าจะมี$_temp0';
  }

  @override
  String get deskOutFactFee => 'ค่าธรรมเนียมเครือข่าย';

  @override
  String get deskOutFactEach => 'แต่ละเอาต์พุต';

  @override
  String deskOutFactAbout(String amount) {
    return 'ประมาณ $amount EPIC';
  }

  @override
  String get deskOutFactLocked => 'ถูกล็อก';

  @override
  String deskOutFactLockedValue(String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'การยืนยัน $blocks ครั้ง',
    );
    return '$amount EPIC $_temp0 ไม่เหลือยอดที่ใช้ได้';
  }

  @override
  String get deskOutMakeLabel => 'เอาต์พุตที่จะสร้าง';

  @override
  String get deskOutMakeRange => '2 ถึง 10';

  @override
  String get deskOutStepperFewer => 'น้อยลง';

  @override
  String get deskOutStepperMore => 'มากขึ้น';

  @override
  String get deskOutFeeWorking => 'กำลังคำนวณค่าธรรมเนียม';

  @override
  String get deskOutNoEstimate => 'ประเมินไม่ได้';

  @override
  String get deskOutEachMin => 'แต่ละเอาต์พุตต้องมีอย่างน้อย 0.5 EPIC';

  @override
  String get deskOutNotEnoughFee => 'ไม่พอจ่ายค่าธรรมเนียม';

  @override
  String deskOutSplitInto(int count) {
    return 'แยกเป็น $count';
  }

  @override
  String get deskOutConsolidateButton => 'รวม';

  @override
  String get deskOutPostingSplit =>
      'กำลังสร้างและส่งการแยกเข้าเครือข่าย เปิดแอปไว้';

  @override
  String get deskOutPostingCons =>
      'กำลังสร้างและส่งการรวมเข้าเครือข่าย เปิดแอปไว้';

  @override
  String get deskOutSplitPosted => 'ส่งการแยกเข้าเครือข่ายแล้ว';

  @override
  String get deskOutConsPosted => 'ส่งการรวมเข้าเครือข่ายแล้ว';

  @override
  String deskOutSplitDoneText(int count, String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'การยืนยัน $blocks ครั้ง',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count เอาต์พุต เอาต์พุตละประมาณ $amount EPIC กำลังยืนยัน ถูกล็อกจนกว่าจะมี$_temp0',
    );
    return '$_temp1';
  }

  @override
  String deskOutConsDoneText(String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'การยืนยัน $blocks ครั้ง',
    );
    return 'เอาต์พุตเดียว $amount EPIC กำลังยืนยัน ถูกล็อกจนกว่าจะมี$_temp0';
  }

  @override
  String get deskOutNotPostedTitle => 'ไม่ได้ส่งเข้าเครือข่าย';

  @override
  String get deskOutNotPostedSplit =>
      'สร้างและเก็บการแยกไว้แล้ว แต่โหนดไม่รับ ส่งเข้าเครือข่ายอีกครั้ง หรือยกเลิกเพื่อปลดล็อกเอาต์พุต';

  @override
  String get deskOutNotPostedCons =>
      'สร้างและเก็บการรวมไว้แล้ว แต่โหนดไม่รับ ส่งเข้าเครือข่ายอีกครั้ง หรือยกเลิกเพื่อปลดล็อกเอาต์พุต';

  @override
  String get deskOutCancelSplit => 'ยกเลิกการแยก';

  @override
  String get deskOutCancelCons => 'ยกเลิกการรวม';

  @override
  String get deskOutPostAgain => 'ส่งเข้าเครือข่ายอีกครั้ง';

  @override
  String get deskOutNotDoneTitle => 'ไม่สำเร็จ';

  @override
  String deskOutNotDoneText(String error) {
    return '$error เอาต์พุตไม่เปลี่ยนแปลง';
  }

  @override
  String get deskOutSomethingWrong => 'เกิดข้อผิดพลาด';

  @override
  String get deskOutTryAgain => 'ลองอีกครั้ง';

  @override
  String get deskOutToastNotPosted => 'ไม่ได้ส่งเข้าเครือข่าย';

  @override
  String get deskOutToastNotCancelled => 'ไม่ได้ยกเลิก';

  @override
  String get deskOutSplitDialogTitle => 'แยกเอาต์พุต';

  @override
  String get deskOutConsDialogTitle => 'รวมเอาต์พุต';

  @override
  String get deskOutPostingDesc => 'กำลังส่งเข้าเครือข่าย';

  @override
  String get deskOutDoneDesc => 'เสร็จแล้ว';

  @override
  String get deskOutSplitDesc =>
      'เอาต์พุตมากขึ้น เพื่อให้ชำระเงินติดต่อกันได้หลายครั้ง';

  @override
  String get deskOutConsDesc => 'เอาต์พุตเดียวแทนหลายเอาต์พุต';

  @override
  String deskOutNothingText(String what) {
    return 'ไม่มีอะไรให้รวม: กระเป๋าเงินมี$what';
  }

  @override
  String get deskOutWhatFewer => 'เอาต์พุตที่ใช้ได้น้อยกว่าสองเอาต์พุต';

  @override
  String get deskOutWhatOne => 'เอาต์พุตที่ใช้ได้เพียงเอาต์พุตเดียว';

  @override
  String get deskOvNotUpdated => 'ไม่ได้อัปเดต';

  @override
  String get deskOvNodeNotStarted => 'โหนดไม่เริ่มทำงาน';

  @override
  String get deskOvNodeAddrTitle => 'อัปเดตที่อยู่โหนดแล้ว';

  @override
  String deskOvNodeAddrText(String node) {
    return 'บันทึกเป็น $node';
  }

  @override
  String get deskOvNodeIncompatTitle => 'เวอร์ชันโหนดไม่เข้ากัน';

  @override
  String deskOvNodeUrl(String url) {
    return 'โหนด: $url';
  }

  @override
  String get deskOvUsePublicNode => 'ใช้โหนดสาธารณะ';

  @override
  String get deskOvUseLocalNode => 'ใช้โหนดในเครื่อง';

  @override
  String get deskOvHide => 'ซ่อน';

  @override
  String deskOvCantReachNode(String url) {
    return 'เข้าถึงโหนดที่ $url ไม่ได้';
  }

  @override
  String get deskOvCantReachNodeText =>
      'ยอดคงเหลืออาจไม่เป็นปัจจุบัน ตรวจสอบโหนด หรือเลือกโหนดอื่นในการตั้งค่าโหนด';

  @override
  String get deskOvStartNode => 'เริ่มโหนด';

  @override
  String get deskOvNodeSettings => 'การตั้งค่าโหนด';

  @override
  String get deskOvTitle => 'หน้าแรก';

  @override
  String get deskOvShowAmounts => 'แสดงจำนวน';

  @override
  String get deskOvHideAmounts => 'ซ่อนจำนวน';

  @override
  String get deskOvRefresh => 'รีเฟรช';

  @override
  String get deskOvStepDone => 'เสร็จแล้ว';

  @override
  String get deskOvStepNow => 'กำลังดำเนินการ';

  @override
  String get deskOvStepWait => 'รอดำเนินการ';

  @override
  String deskOvStepSemantics(String text, String state) {
    return '$text, $state';
  }

  @override
  String get deskOvStartingUp => 'กำลังเริ่มต้น';

  @override
  String get deskOvStepUnlocked => 'ปลดล็อกกระเป๋าเงินแล้ว';

  @override
  String get deskOvStepConnected => 'เชื่อมต่อโหนดแล้ว';

  @override
  String get deskOvStepUpdating => 'กำลังอัปเดตยอดคงเหลือ';

  @override
  String get deskOvStepEpicbox => 'กำลังเริ่มรับผ่าน Epicbox';

  @override
  String deskOvSyncTitle(int percent) {
    return 'โหนดกำลังซิงค์: $percent%';
  }

  @override
  String get deskOvSyncText => 'กำลังดาวน์โหลดบล็อก';

  @override
  String get deskOvSyncProgress => 'ความคืบหน้าการซิงค์โหนด';

  @override
  String deskOvSyncOfChain(int percent) {
    return '$percent% ของบล็อกเชน';
  }

  @override
  String get deskOvReceiveEpic => 'รับ EPIC';

  @override
  String get deskOvSend => 'ส่ง';

  @override
  String get deskOvReceive => 'รับ';

  @override
  String get deskOvSendWaits => 'จะส่งได้อีกครั้งเมื่อโหนดซิงค์เสร็จ';

  @override
  String deskOvAsOfBlock(String block) {
    return 'ณ บล็อก $block';
  }

  @override
  String get deskOvEmptyHint => 'แชร์ที่อยู่เพื่อรับ EPIC ครั้งแรก';

  @override
  String get deskOvFiatNote => '  ยอดทั้งหมด';

  @override
  String get deskOvBreakTotal => 'รวม';

  @override
  String get deskOvUpdating => 'กำลังอัปเดต';

  @override
  String get deskOvHiddenAmount => 'จำนวนที่ซ่อนไว้';

  @override
  String get deskOvLoading => 'กำลังโหลดการชำระเงิน';

  @override
  String get deskOvEmptyTitle => 'ยังไม่มีการชำระเงิน';

  @override
  String deskOvEmptyText(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other:
          'EPIC ที่ได้รับจะแสดงเป็นกำลังยืนยัน แล้วจึงใช้ได้หลังการยืนยัน $blocks ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get deskOvShowAddress => 'แสดงที่อยู่';

  @override
  String get deskOvReceiveFile => 'รับไฟล์';

  @override
  String get deskOvRecent => 'ประวัติล่าสุด';

  @override
  String deskOvViewAll(int count) {
    return 'ดูทั้งหมด $count';
  }

  @override
  String deskOvPendingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'การชำระเงินด้วยไฟล์รอทำให้เสร็จ $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String get deskOvPendingText => 'ทำให้เสร็จด้วยไฟล์ตอบกลับจากผู้รับ';

  @override
  String get deskOvFinalize => 'ทำให้เสร็จ';

  @override
  String get deskTxMiningReward => 'รางวัลการขุด';

  @override
  String get deskTxReceived => 'ได้รับแล้ว';

  @override
  String get deskTxSent => 'ส่งแล้ว';

  @override
  String get deskTxUnknownSender => 'ไม่ทราบผู้ส่ง';

  @override
  String get deskTxUnknownRecipient => 'ไม่ทราบผู้รับ';

  @override
  String get deskTxNoteBlock => 'เวลาของบล็อก ไม่ทราบผู้ส่ง';

  @override
  String get deskTxNoteScanTime =>
      'เวลาที่สแกน อ่านเวลาของบล็อกไม่ได้ ไม่มีบันทึกผู้ส่ง';

  @override
  String get deskTxNoteUnknown => 'ไม่มีบันทึกผู้ส่ง';

  @override
  String get deskTxFoundRestoredLabel => 'กู้คืนแล้ว';

  @override
  String get deskTxFoundRestoredLine => 'พบบนบล็อกเชน';

  @override
  String get deskTxFoundRestoredStep => 'พบบนบล็อกเชน';

  @override
  String get deskTxFoundRestoredTip =>
      'พบบนบล็อกเชนระหว่างกู้คืนกระเป๋าเงินนี้ ไม่มีบันทึกผู้ส่ง';

  @override
  String get deskTxFoundRescanLabel => 'พบจากการตรวจยอดใหม่';

  @override
  String get deskTxFoundRescanLine => 'พบจากการตรวจยอดใหม่';

  @override
  String get deskTxFoundRescanStep => 'พบจากการตรวจยอดใหม่';

  @override
  String get deskTxFoundRescanTip =>
      'พบบนบล็อกเชนจากการตรวจยอดใหม่ ไม่มีบันทึกผู้ส่ง';

  @override
  String get deskTxFoundScanLine => 'พบจากการสแกน';

  @override
  String get deskTxFoundScanStep => 'พบจากการสแกน';

  @override
  String get deskTxFoundScanTip => 'พบบนบล็อกเชนจากการสแกน ไม่มีบันทึกผู้ส่ง';

  @override
  String get deskTxBackupTip => 'นำเข้าจากไฟล์ข้อมูลกระเป๋าเงิน';

  @override
  String get deskTxFromBackup => 'นำเข้าแล้ว';

  @override
  String get deskTxStatusImmature => 'รอครบกำหนด';

  @override
  String get deskTxStatusWaitingSender => 'รอผู้ส่ง';

  @override
  String get deskTxStatusWaitingResponseFile => 'รอไฟล์ตอบกลับ';

  @override
  String get deskTxStatusWaitingRecipient => 'รอผู้รับ';

  @override
  String get deskTxStatusWaitingBlock => 'รอเข้าบล็อก';

  @override
  String deskTxStatusConfirming(int confirmations, int needed) {
    return 'กำลังยืนยัน $confirmations/$needed';
  }

  @override
  String get deskTxStatusCancelled => 'ยกเลิกแล้ว';

  @override
  String get deskTxToday => 'วันนี้';

  @override
  String get deskTxYesterday => 'เมื่อวาน';

  @override
  String deskTxDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วันที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String deskTxTodayAt(String time) {
    return 'วันนี้ $time';
  }

  @override
  String deskTxDayToday(String date) {
    return 'วันนี้ · $date';
  }

  @override
  String deskTxDayYesterday(String date) {
    return 'เมื่อวาน · $date';
  }

  @override
  String deskTxFee(String amount) {
    return 'ค่าธรรมเนียม $amount';
  }

  @override
  String get deskTxFinalize => 'ทำให้เสร็จ';

  @override
  String deskTxSemReceived(String amount, String who, String status) {
    return 'ได้รับ $amount, $who, $status';
  }

  @override
  String deskTxSemSent(String amount, String who, String status) {
    return 'ส่ง $amount, $who, $status';
  }

  @override
  String deskTxSemKind(String kind, String amount, String who, String status) {
    return '$kind $amount, $who, $status';
  }

  @override
  String get deskTxHiddenAmount => 'จำนวนที่ซ่อนไว้';

  @override
  String get deskTxNowBackup =>
      'นำเข้าจากไฟล์ข้อมูลกระเป๋าเงิน ยังไม่ได้ตรวจสถานะบนบล็อกเชน';

  @override
  String deskTxNowImmature(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'รอครบกำหนด ใช้ได้หลังยืนยันครบ $countString ครั้ง รางวัลอาจสูญหายได้หากบล็อกของรางวัลถูกแทนที่ก่อนถึงตอนนั้น',
    );
    return '$_temp0';
  }

  @override
  String get deskTxNowWaitingSender => 'รอให้ผู้ส่งส่งรายการเข้าเครือข่าย';

  @override
  String get deskTxNowWaitingResponseFile =>
      'รอไฟล์ตอบกลับ ทำให้เสร็จเมื่อไฟล์มาถึง';

  @override
  String get deskTxNowWaitingRecipient =>
      'รอผู้รับลงนาม ไม่มีสิ่งใดออกจากกระเป๋าเงินจนกว่าจะทำให้เสร็จ';

  @override
  String get deskTxNowPosted => 'ส่งเข้าเครือข่ายแล้ว รอเข้าบล็อก';

  @override
  String deskTxNowConfirming(int confirmations, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      needed,
      locale: localeName,
      other: 'อยู่ในบล็อก ยืนยันแล้ว $confirmations จาก $needed ครั้ง',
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
      other: 'ยืนยันแล้ว $confirmationsString ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get deskTxNowCancelled => 'ยกเลิกแล้ว';

  @override
  String get deskTxNotCancelled => 'ไม่ได้ยกเลิก';

  @override
  String get deskTxCancelled => 'ยกเลิกธุรกรรมแล้ว';

  @override
  String get deskTxCancelling => 'กำลังยกเลิก';

  @override
  String get deskTxHeadRestored => 'กู้คืนแล้ว';

  @override
  String get deskTxHeadFoundOnChain => 'พบบนบล็อกเชน';

  @override
  String get deskTxHeadBackup => 'นำเข้าจากไฟล์ข้อมูลกระเป๋าเงิน';

  @override
  String deskTxHeadFrom(String who) {
    return 'จาก $who';
  }

  @override
  String deskTxHeadTo(String who) {
    return 'ถึง $who';
  }

  @override
  String get deskTxSubProgress => 'ความคืบหน้า';

  @override
  String get deskTxSubDetails => 'รายละเอียด';

  @override
  String get deskTxFactDate => 'วันที่';

  @override
  String get deskTxFactFrom => 'จาก';

  @override
  String get deskTxFactTo => 'ถึง';

  @override
  String get deskTxCopyAddress => 'คัดลอกที่อยู่';

  @override
  String get deskTxFactMethod => 'วิธีส่ง';

  @override
  String get deskTxFactAmount => 'จำนวน';

  @override
  String get deskTxFactFee => 'ค่าธรรมเนียม';

  @override
  String get deskTxFactTotal => 'รวม';

  @override
  String get deskTxFactMessage => 'ข้อความ';

  @override
  String get deskTxTechTitle => 'รายละเอียดทางเทคนิค';

  @override
  String get deskTxStepMined => 'ขุดได้ในบล็อก';

  @override
  String get deskTxStepSpendable => 'สำเร็จ';

  @override
  String deskTxStepBlocksToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ยืนยันอีก $count ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get deskTxStepWaitingFile => 'รอไฟล์ตอบกลับ';

  @override
  String get deskTxCancelIncomingTitle => 'ยกเลิกการชำระเงินนี้ไหม?';

  @override
  String get deskTxCancelOutgoingTitle => 'ยกเลิกการชำระเงินนี้ไหม?';

  @override
  String deskTxCancelOutgoingBody(String amount, String who) {
    return '$amount EPIC ถึง $who ยังไม่มีการชำระเงินใด ๆ การยกเลิกไม่มีค่าธรรมเนียมและมีผลแน่นอน';
  }

  @override
  String get deskTxCancelKeep => 'เก็บไว้';

  @override
  String get deskTxCancelIncomingAction => 'ยกเลิกการชำระเงิน';

  @override
  String get deskTxCancelOutgoingAction => 'ยกเลิกการชำระเงิน';

  @override
  String get deskOnbWelcomeAdd => 'เพิ่มกระเป๋าเงิน';

  @override
  String get deskOnbWelcomeTagline =>
      'คีย์และเหรียญอยู่บนคอมพิวเตอร์เครื่องนี้ ล็อกด้วยรหัสผ่าน';

  @override
  String get deskOnbWelcomeCreate => 'สร้างกระเป๋าเงินใหม่';

  @override
  String get deskOnbWelcomeImport => 'นำเข้ากระเป๋าเงิน';

  @override
  String get deskOnbWelcomeImportSub => 'จาก Epic Wallet รุ่นเก่าหรือโฟลเดอร์';

  @override
  String get deskOnbWelcomeCreateSub => 'พร้อมวลีกู้คืนใหม่';

  @override
  String get deskOnbWelcomeRestoreSub => 'รวมถึงจาก Stack Wallet หรือ Epic Pay';

  @override
  String get deskOnbWelcomeRestore => 'กู้คืนจากวลีกู้คืน';

  @override
  String get deskOnbWelcomeTestNote =>
      'กระเป๋าเงินใหม่จะสร้างบนเครือข่ายทดสอบนี้';

  @override
  String get deskOnbWelcomeBack => 'กลับไปปลดล็อก';

  @override
  String get deskOnbWelcomeAdvanced => 'เครือข่ายและโฟลเดอร์';

  @override
  String get deskOnbWelcomeNetwork => 'เครือข่าย';

  @override
  String get deskOnbWelcomeFolder => 'โฟลเดอร์ข้อมูลแอป';

  @override
  String get deskOnbWelcomeHideDetails => 'ซ่อนรายละเอียด';

  @override
  String get deskOnbWelcomeMoreAbout => 'ข้อมูลเพิ่มเติม';

  @override
  String get deskOnbWelcomeFolderWhere => 'ที่แอปเก็บกระเป๋าเงินและการตั้งค่า';

  @override
  String get deskOnbWelcomeFolderDetail =>
      'ถ้าใช้โหนดในเครื่อง บล็อกเชนจะเก็บที่นี่ด้วย โฟลเดอร์ใหม่ต้องว่าง: แอปจะสร้างโฟลเดอร์ของตัวเองที่นั่นและใช้ต่อไป';

  @override
  String deskOnbWelcomeUsing(String folder) {
    return 'ใช้ $folder แอปจะรีสตาร์ทเพื่อใช้โฟลเดอร์นี้';
  }

  @override
  String get deskOnbWelcomeLocked => 'เปลี่ยนได้เฉพาะก่อนเพิ่มกระเป๋าเงินแรก';

  @override
  String get deskOnbWelcomeChooseFolder => 'เลือกโฟลเดอร์';

  @override
  String get deskOnbWelcomeDefaultFolder => 'โฟลเดอร์ค่าเริ่มต้น';

  @override
  String get deskOnbWelcomeFolderNotEmpty =>
      'โฟลเดอร์นั้นไม่ว่าง เลือกโฟลเดอร์ใหม่ที่ว่าง';

  @override
  String get deskOnbWelcomeFolderIsWallet =>
      'นั่นคือโฟลเดอร์กระเป๋าเงิน เลือกโฟลเดอร์ใหม่ที่ว่าง';

  @override
  String get deskOnbWelcomeChoose => 'เลือก';

  @override
  String get deskOnbStepPassword => 'รหัสผ่าน';

  @override
  String get deskOnbStepPhrase => 'วลีกู้คืน';

  @override
  String get deskOnbCreateStageCreate => 'กำลังสร้างวลีกู้คืน';

  @override
  String get deskOnbCreateStageSave => 'กำลังบันทึกกระเป๋าเงิน';

  @override
  String get deskOnbCreateNotCreated => 'ไม่ได้สร้างกระเป๋าเงิน';

  @override
  String get deskOnbCreateCreating => 'กำลังสร้างกระเป๋าเงิน';

  @override
  String deskOnbCreateTestLead(String network) {
    return 'กระเป๋าเงินบน $network';
  }

  @override
  String get deskOnbCreateDiskFull =>
      'บันทึกกระเป๋าเงินไม่ได้: ดิสก์เต็ม เพิ่มพื้นที่ว่างแล้วลองอีกครั้ง';

  @override
  String get deskOnbCreateWait => 'เปิดแอปไว้';

  @override
  String get deskOnbCreateLocking => 'กำลังล็อกกระเป๋าเงินที่เปิดอยู่';

  @override
  String get deskOnbCreateSide => 'กระเป๋าเงินใหม่';

  @override
  String get deskOnbCreateTitle => 'สร้างกระเป๋าเงิน';

  @override
  String get deskOnbCreateLead =>
      'รหัสผ่านใช้ปลดล็อกกระเป๋าเงินนี้บนคอมพิวเตอร์เครื่องนี้ มีเพียงวลีกู้คืนเท่านั้นที่กู้คืนเหรียญได้';

  @override
  String get deskOnbCreateTestNote =>
      'กระเป๋าเงินบนเครือข่ายทดสอบ ไม่ใช้กับ EPIC จริง';

  @override
  String get deskOnbCreatePhraseLead =>
      'จดคำเหล่านี้ลงกระดาษตามลำดับ เป็นทางเดียวที่จะกู้คืนกระเป๋าเงินนี้';

  @override
  String get deskOnbCreateRevealFirst => 'แสดงวลีก่อน';

  @override
  String get deskOnbCreateWarn => 'ใครมีคำเหล่านี้ก็เอาเหรียญไปได้';

  @override
  String get deskOnbCreateReveal => 'แสดงวลี';

  @override
  String get deskOnbCreateCheckScreen => 'ตรวจดูว่าไม่มีใครเห็นหน้าจอ';

  @override
  String get deskOnbCreateHide => 'ซ่อน';

  @override
  String get deskOnbCreateShowQr => 'แสดงโค้ด QR';

  @override
  String get deskOnbCreateQrWarn => 'ใครสแกนโค้ดนี้ก็เอาเหรียญไปได้';

  @override
  String get deskOnbCreateQrWarnText =>
      'สแกนเข้ากระเป๋าเงินอื่นที่ไว้ใจเท่านั้น';

  @override
  String get deskOnbCreateQrLabel => 'วลีกู้คืนเป็นโค้ด QR';

  @override
  String deskOnbCreateWritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count คำ',
    );
    return 'จดครบทั้ง $_temp0 แล้ว';
  }

  @override
  String get deskOnbRestoreDone => 'กู้คืนกระเป๋าเงินแล้ว';

  @override
  String get deskOnbRestoreNotRestored => 'ไม่ได้กู้คืนกระเป๋าเงิน';

  @override
  String get deskOnbRestoreRestoring => 'กำลังกู้คืนกระเป๋าเงิน';

  @override
  String deskOnbRestorePermission(String folder) {
    return 'เขียนไฟล์กระเป๋าเงินไม่ได้: ไม่มีสิทธิ์ใน $folder อนุญาตให้เขียนลงโฟลเดอร์นั้น แล้วลองอีกครั้ง';
  }

  @override
  String get deskOnbRestoreWait =>
      'เปิดแอปไว้ ยอดคงเหลือจะแสดงหลังสแกนครั้งแรก';

  @override
  String get deskOnbRestoreSide => 'กู้คืนกระเป๋าเงิน';

  @override
  String get deskOnbRestorePasswordLead =>
      'ใช้ปลดล็อกกระเป๋าเงินนี้บนคอมพิวเตอร์เครื่องนี้';

  @override
  String get deskOnbRestoreNothingToPaste =>
      'ไม่มีอะไรให้วาง: คลิปบอร์ดไม่มีคำ';

  @override
  String deskOnbRestoreBadWord(int position) {
    return 'คำที่ $position ไม่อยู่ในรายการคำ';
  }

  @override
  String deskOnbRestoreAllOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ทั้ง $count คำถูกต้อง',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbRestoreChecksumFirm =>
      'เลขตรวจสอบของวลีนี้ไม่ตรง เปรียบเทียบทุกคำกับกระดาษ';

  @override
  String deskOnbRestoreChecksumSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ใส่แล้ว $count คำ เลขตรวจสอบไม่ตรง พิมพ์ต่อ หรือเปรียบเทียบทุกคำกับกระดาษ',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbRestoreWordsLead =>
      'พิมพ์คำตามลำดับ หรือวางทั้งวลีลงช่องไหนก็ได้';

  @override
  String get deskOnbRestoreClear => 'ล้าง';

  @override
  String get deskOnbRestoreWords => 'คำ';

  @override
  String deskOnbRestoreFilledOf(int filled, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total คำ',
    );
    return '$filled จาก $_temp0';
  }

  @override
  String get deskOnbSameTitle => 'มีกระเป๋าเงินนี้อยู่แล้ว';

  @override
  String get deskOnbSameBody =>
      'วลีนี้เป็นของกระเป๋าเงินในรายการ ไม่ได้เพิ่มสิ่งใด';

  @override
  String get deskOnbSameWallet => 'กระเป๋าเงิน';

  @override
  String get deskOnbSameNote =>
      'เปิดด้วยรหัสผ่านของกระเป๋าเงินนั้น หรือใช้วลีนี้ตั้งรหัสผ่านใหม่';

  @override
  String get deskOnbSameOpen => 'เปิดกระเป๋าเงิน';

  @override
  String get deskOnbUnlockWhoWindows =>
      'ใครก็ตามที่ใช้คอมพิวเตอร์เครื่องนี้ด้วยบัญชีผู้ใช้ของคุณจะเปิดกระเป๋าเงินนี้ได้';

  @override
  String get deskOnbUnlockWho =>
      'ใครก็ตามที่ใช้คอมพิวเตอร์เครื่องนี้ด้วยบัญชีผู้ใช้ของคุณจะเปิดกระเป๋าเงินนี้ได้';

  @override
  String get deskOnbUnlockWrong =>
      'รหัสผ่านไม่ถูกต้อง ตรวจ Caps Lock และภาษาของแป้นพิมพ์';

  @override
  String deskOnbUnlockPortInUse(String port) {
    return 'พอร์ต $port ถูกโปรแกรมอื่นใช้อยู่ ปิดโปรแกรมนั้นแล้วลองอีกครั้ง';
  }

  @override
  String get deskOnbUnlockStageCheck => 'กำลังตรวจสอบไฟล์กระเป๋าเงิน';

  @override
  String get deskOnbUnlockStageWallet => 'กำลังเริ่มบริการกระเป๋าเงิน';

  @override
  String get deskOnbUnlockStageUnlock => 'กำลังปลดล็อกกระเป๋าเงิน';

  @override
  String get deskOnbUnlockEnter => 'ใส่รหัสผ่าน';

  @override
  String get deskOnbUnlockRememberedUnavailable =>
      'ใช้รหัสผ่านที่จำไว้ไม่ได้ ใส่รหัสผ่าน';

  @override
  String get deskOnbUnlockRememberedForgotten =>
      'รหัสผ่านที่จำไว้ถูกลืมแล้ว ใส่รหัสผ่าน';

  @override
  String get deskOnbUnlockNotRemembered => 'ไม่ได้จำไว้';

  @override
  String get deskOnbUnlockKeyStore =>
      'ที่เก็บคีย์ของคอมพิวเตอร์เครื่องนี้ใช้ไม่ได้';

  @override
  String get deskOnbUnlockThisWallet => 'กระเป๋าเงินนี้';

  @override
  String get deskOnbUnlockFailed => 'ปลดล็อกไม่สำเร็จ';

  @override
  String deskOnbUnlockUnlocking(String name) {
    return 'กำลังปลดล็อก $name';
  }

  @override
  String get deskOnbUnlockNote =>
      'จากนั้นโหนด ยอดคงเหลือ และการรับจะทำต่อจนเสร็จในเบื้องหลัง';

  @override
  String get deskOnbUnlockTitle => 'ยินดีต้อนรับกลับ';

  @override
  String get deskOnbUnlockRemember => 'จำไว้บนคอมพิวเตอร์เครื่องนี้';

  @override
  String deskOnbUnlockRememberFor(String who) {
    return 'เป็นเวลา 30 วัน $who';
  }

  @override
  String get deskOnbUnlockMissingTitle => 'ไม่พบโฟลเดอร์ของกระเป๋าเงินนี้';

  @override
  String deskOnbUnlockMissingText(String folder) {
    return 'เคยอยู่ที่ $folder นำกระเป๋าเงินออกจากรายการ หรือกู้คืนจากวลีกู้คืน';
  }

  @override
  String get deskOnbUnlockRemove => 'นำออก';

  @override
  String get deskOnbUnlockTryAgain => 'ลองอีกครั้ง';

  @override
  String get deskOnbUnlockButton => 'ปลดล็อก';

  @override
  String get deskOnbNodeFreeUnknown => 'ไม่ทราบพื้นที่ว่าง';

  @override
  String deskOnbNodeFreeHere(String size) {
    return 'ว่าง $size';
  }

  @override
  String deskOnbNodeDiskAbout(String size) {
    return 'ตอนนี้ประมาณ $size';
  }

  @override
  String deskOnbNodeDisk(String size) {
    return 'ตอนนี้ $size';
  }

  @override
  String get deskOnbNodeFirewall => 'Windows จะถามครั้งเดียว';

  @override
  String get deskOnbNodeFirewallText =>
      'ว่าจะอนุญาตให้ผ่านไฟร์วอลล์ไหม ให้อนุญาตบนเครือข่ายส่วนตัว';

  @override
  String deskOnbNodeGrowing(String free) {
    return 'และเพิ่มขึ้นช้า ๆ · $free';
  }

  @override
  String get deskOnbNodeFound => 'พบ';

  @override
  String deskOnbNodeFoundAt(String version, String address) {
    return 'Epic $version ที่ $address';
  }

  @override
  String deskOnbNodeHeight(String height) {
    return 'ความสูง $height';
  }

  @override
  String get deskOnbNodeSynced => 'ซิงค์แล้ว';

  @override
  String get deskOnbNodeNoAnswer => 'ไม่มีโหนดตอบสนอง';

  @override
  String deskOnbNodeNoAnswerAt(String address) {
    return 'ที่ $address เริ่มโหนด หรือตรวจที่อยู่และพอร์ต';
  }

  @override
  String get deskOnbNodeExisting =>
      'ใช้โหนดที่ทำงานอยู่บนคอมพิวเตอร์เครื่องนี้';

  @override
  String get deskOnbNodeExistingText =>
      'เชื่อมต่อกับโหนดของ Epic GUI หรือ CLI ที่ทำงานอยู่ในเครื่องนี้แล้ว';

  @override
  String get deskOnbNodeAddress => 'ที่อยู่ของโหนดบนคอมพิวเตอร์เครื่องนี้';

  @override
  String get deskOnbNodeCheck => 'ตรวจ';

  @override
  String get deskOnbNodeBundled => 'เริ่มโหนดในเครื่อง';

  @override
  String get deskOnbNodeBundledText =>
      'ดาวน์โหลดบล็อกเชนลงในโฟลเดอร์ของกระเป๋าเงินหลังกด บันทึก';

  @override
  String deskOnbNodeFallback(String host) {
    return 'ใช้ $host จนกว่าโหนดในเครื่องจะซิงค์เสร็จ';
  }

  @override
  String get deskOnbNodeDialogTitle => 'โหนดในเครื่อง';

  @override
  String get deskOnbNodeDialogBody =>
      'การให้โหนดทำงานบนเครื่องนี้หมายถึงอะไร และจะใช้โหนดใด';

  @override
  String get deskOnbNodeUseThis => 'ใช้โหนดนี้';

  @override
  String get deskOnbNodeStart => 'เริ่มโหนดในเครื่อง';

  @override
  String deskOnbRestorePasteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'วางแล้ว $count คำ วลีมี 12, 15, 18, 21 หรือ 24 คำ',
    );
    return '$_temp0';
  }

  @override
  String deskOnbWordN(int number) {
    return 'คำที่ $number';
  }

  @override
  String get deskOnbImportEnterOld => 'ใส่รหัสผ่านเดิม';

  @override
  String deskOnbImportNewShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ตัวอักษร',
    );
    return 'รหัสผ่านใหม่: อย่างน้อย $_temp0';
  }

  @override
  String get deskOnbImportNewDiffer => 'รหัสผ่านใหม่ไม่ตรงกัน';

  @override
  String deskOnbImportWalletsN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'กระเป๋าเงิน $count ใบ',
    );
    return '$_temp0';
  }

  @override
  String deskOnbImportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'นำเข้ากระเป๋าเงิน $count ใบแล้ว',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbImportFindingTitle => 'กำลังหากระเป๋าเงิน';

  @override
  String get deskOnbImportFindingLead =>
      'กำลังค้นหาในโฟลเดอร์ของ Epic Wallet รุ่นเก่าและโปรแกรม epic';

  @override
  String deskOnbImportFoundTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'พบกระเป๋าเงิน $count ใบ',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbImportNoneTitle => 'ไม่พบกระเป๋าเงิน';

  @override
  String get deskOnbImportNoneLead =>
      'เลือกโฟลเดอร์กระเป๋าเงิน หรือกู้คืนจากวลีกู้คืน';

  @override
  String get deskOnbImportChooseTitle => 'เลือกกระเป๋าเงิน';

  @override
  String get deskOnbImportChooseLead =>
      'กระเป๋าเงินที่เลือกจะถูกเพิ่มในแอป ประวัติจะสร้างใหม่จากการสแกน';

  @override
  String get deskOnbImportCheckTitle => 'กำลังตรวจสอบกระเป๋าเงิน';

  @override
  String get deskOnbImportCheckLead =>
      'กระเป๋าเงินที่โปรแกรมอื่นใช้อยู่จะไม่ถูกนำเข้า';

  @override
  String get deskOnbImportTitle => 'นำเข้า';

  @override
  String get deskOnbImportLead => 'แต่ละกระเป๋าเงินจะถามรหัสผ่านเดิมครั้งเดียว';

  @override
  String get deskOnbImportDoneTitle => 'นำเข้ากระเป๋าเงินแล้ว';

  @override
  String get deskOnbImportDoneLead =>
      'การปลดล็อกครั้งแรกของแต่ละกระเป๋าเงินจะสแกนบล็อกเชนหาประวัติ';

  @override
  String deskOnbImportSelected(int selected, int total) {
    return 'เลือก $selected จาก $total';
  }

  @override
  String get deskOnbImportChecking => 'กำลังตรวจสอบ…';

  @override
  String get deskOnbImportCloseOther => 'ปิดโปรแกรมอื่น หรือข้ามกระเป๋าเงินนี้';

  @override
  String deskOnbImportImportedOf(int done, int total) {
    return 'นำเข้าแล้ว $done จาก $total';
  }

  @override
  String get deskOnbImportOpen => 'เปิดกระเป๋าเงิน';

  @override
  String get deskOnbImportStepFind => 'ค้นหา';

  @override
  String get deskOnbImportStepChoose => 'เลือก';

  @override
  String get deskOnbImportStepCheck => 'ตรวจ';

  @override
  String get deskOnbImportBack => 'ย้อนกลับ';

  @override
  String get deskOnbImportSkip => 'ข้าม';

  @override
  String get deskOnbImportOlder => 'Epic Wallet รุ่นเก่า';

  @override
  String get deskOnbImportOlderSub => 'กระเป๋าเงินและโฟลเดอร์';

  @override
  String get deskOnbImportEpicProgram => 'โปรแกรม epic';

  @override
  String get deskOnbImportSearching => 'กำลังค้นหา…';

  @override
  String get deskOnbImportRestore => 'กู้คืนจากวลีกู้คืน';

  @override
  String deskOnbImportLastUsed(String date) {
    return 'ใช้ล่าสุด $date';
  }

  @override
  String deskOnbImportSecondCopy(String reason) {
    return '$reason เลือกเพื่อเพิ่มสำเนาที่สอง';
  }

  @override
  String deskOnbImportCannot(String name) {
    return '$name: นำเข้าไม่ได้';
  }

  @override
  String get deskOnbImportInApp => 'อยู่ในแอปแล้ว';

  @override
  String get deskOnbImportSameWallet => 'กระเป๋าเงินเดียวกัน';

  @override
  String get deskOnbImportNotInUse => 'ไม่ได้ใช้อยู่';

  @override
  String get deskOnbImportNotChecked => 'ไม่ได้ตรวจ';

  @override
  String get deskOnbImportSkipped => 'ข้ามแล้ว';

  @override
  String get deskOnbImportInUse => 'ใช้อยู่';

  @override
  String get deskOnbImportInUseText =>
      'โปรแกรมอื่นใช้อยู่ ปิด Epic Wallet รุ่นเก่าหรือโปรแกรม epic แล้วตรวจอีกครั้ง';

  @override
  String get deskOnbImportCheckAgain => 'ตรวจอีกครั้ง';

  @override
  String get deskOnbImportImported => 'นำเข้าแล้ว';

  @override
  String get deskOnbImportImporting => 'กำลังนำเข้า…';

  @override
  String get deskOnbImportWaiting => 'รอ';

  @override
  String get deskOnbImportOldPassword => 'รหัสผ่านเดิม';

  @override
  String deskOnbImportOldHelp(String name) {
    return 'รหัสผ่านของ $name ในแอปเดิม';
  }

  @override
  String deskOnbImportOldOf(String name) {
    return 'รหัสผ่านเดิมของ $name';
  }

  @override
  String deskOnbImportOldShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อย่างน้อย $count ตัวอักษร',
    );
    return 'รหัสผ่านเดิมสั้นไป ตั้งรหัสผ่านใหม่ $_temp0';
  }

  @override
  String get deskOnbImportNewPassword => 'รหัสผ่านใหม่';

  @override
  String get deskOnbImportRepeat => 'ใส่อีกครั้ง';

  @override
  String get deskOnbImportRepeatNew => 'ใส่รหัสผ่านใหม่อีกครั้ง';

  @override
  String get deskOnbImportUnchanged =>
      'โฟลเดอร์เดิมไม่เปลี่ยน แอปเดิมยังเปิดได้';

  @override
  String get deskOnbImportStopTitle => 'หยุดการนำเข้าไหม?';

  @override
  String get deskOnbImportStopBody =>
      'กระเป๋าเงินที่นำเข้าไปแล้วจะถูกนำออก โฟลเดอร์เดิมไม่เปลี่ยน';

  @override
  String get deskOnbImportGoBack => 'กลับไป';

  @override
  String get deskOnbImportStop => 'หยุดการนำเข้า';

  @override
  String get deskRailWaitingTor => 'รอ Tor';

  @override
  String get deskRailConnecting => 'กำลังเชื่อมต่อ';

  @override
  String get deskRailOverTor => 'ผ่าน Tor';

  @override
  String get deskRailWaitsForTor => 'รอจนกว่า Tor จะเชื่อมต่อ';

  @override
  String deskRailOpenEpicbox(String name) {
    return 'เปิด $name';
  }

  @override
  String get deskRailStarting => 'กำลังเริ่ม';

  @override
  String get deskRailPortInUse => 'พอร์ตถูกใช้อยู่';

  @override
  String get deskRailStopped => 'หยุดอยู่';

  @override
  String deskRailPortInternet(String port) {
    return 'พอร์ต $port · จากอินเทอร์เน็ต';
  }

  @override
  String deskRailPortLocal(String port) {
    return 'พอร์ต $port · เฉพาะคอมพิวเตอร์เครื่องนี้';
  }

  @override
  String get deskRailOpenHttp => 'เปิดการรับผ่าน ลิงก์ · HTTP';

  @override
  String get deskRailTorNotInBuild => 'ไม่มีในรุ่นนี้';

  @override
  String get deskRailStartingDots => 'กำลังเริ่ม…';

  @override
  String deskRailTorSlow(String problem) {
    return '$problem การส่งใช้ได้';
  }

  @override
  String get deskRailTorNoAddress => 'ยังไม่ได้เผยแพร่ที่อยู่ Tor';

  @override
  String get deskRailNode => 'โหนด';

  @override
  String get deskRailOpenNode => 'เปิดการตั้งค่าโหนด';

  @override
  String get deskAppNodeSyncedTitle => 'โหนดในเครื่องซิงค์แล้ว';

  @override
  String get deskAppNodeSyncedBody =>
      'โหนดในเครื่องมีบล็อกเชนครบแล้วและใช้ได้ทันที แอปจะรีสตาร์ทเพื่อสลับไปใช้โหนดนี้';

  @override
  String get deskAppNotNow => 'ไว้ทีหลัง';

  @override
  String get deskAppRestartNow => 'รีสตาร์ทตอนนี้';

  @override
  String get deskAppFirstScanTitle => 'การสแกนครั้งแรก';

  @override
  String get deskAppFirstScanBody =>
      'กระเป๋าเงินสแกนบล็อกเชนเพื่อหาเหรียญของตัวเอง และใช้งานได้ระหว่างนี้';

  @override
  String get deskAppScanOutput => 'ผลการสแกน';

  @override
  String get deskAppWaitingOutput => 'รอผลแรก…';

  @override
  String get deskShellNavOverview => 'หน้าแรก';

  @override
  String get deskShellNavActivity => 'ประวัติ';

  @override
  String get deskShellNavSend => 'ส่ง';

  @override
  String get deskShellNavReceive => 'รับ';

  @override
  String get deskShellNavOutputs => 'เอาต์พุต';

  @override
  String get deskShellNavContacts => 'ผู้ติดต่อ';

  @override
  String get deskShellNavSettings => 'การตั้งค่า';

  @override
  String get deskShellTitleImportTx => 'นำเข้าธุรกรรม';

  @override
  String get deskShellTitleFinalizeTx => 'ทำธุรกรรมให้เสร็จ';

  @override
  String get deskShellLocksAfterSend => 'จะล็อกเมื่อส่งการชำระเงินแล้ว';

  @override
  String get deskShellNotQuitTitle => 'ยังไม่ได้ออก';

  @override
  String get deskShellNotQuitBody =>
      'มีการชำระเงินที่กำลังดำเนินการอยู่ เลือก ออก อีกครั้งเมื่อเสร็จ';

  @override
  String get deskShellLockedTitle => 'ล็อกกระเป๋าเงินแล้ว';

  @override
  String get deskShellLockedBody =>
      'ออก จะปิดแอปเมื่อเชื่อมต่อแกนกระเป๋าเงินแล้ว';

  @override
  String deskShellLockWallet(String keys) {
    return 'ล็อกกระเป๋าเงิน ($keys)';
  }

  @override
  String get deskShellMainNav => 'เมนูหลัก';

  @override
  String deskShellOpenWalletSettingsNamed(String name) {
    return 'เปิดการตั้งค่ากระเป๋าเงิน: $name';
  }

  @override
  String get deskShellSwitchWallet => 'สลับกระเป๋าเงิน';

  @override
  String get deskTourOverviewTitle => 'หน้าแรก';

  @override
  String get deskTourOverviewText =>
      'ยอดคงเหลือและยอดที่กำลังยืนยัน ตามด้วยการชำระเงินล่าสุด ปุ่ม ส่ง และ รับ อยู่ที่นี่ ที่เหลืออยู่ในแท็บด้านบน';

  @override
  String get deskTourSendTitle => 'ส่ง';

  @override
  String get deskTourSendText =>
      'จ่ายไปยังที่อยู่ ลิงก์ชำระเงิน หรือผู้ติดต่อ หรือสร้างไฟล์ชำระเงินให้อีกฝ่ายลงนาม มีขั้นตอนตรวจสอบก่อนส่งสิ่งใดออกไป';

  @override
  String get deskTourReceiveTitle => 'รับ';

  @override
  String get deskTourReceiveText =>
      'ที่อยู่ epic1 ของกระเป๋าเงินนี้ สำหรับการชำระเงินผ่าน Epicmail แชร์เพื่อรับการชำระเงิน “ที่อยู่ Epicbox แบบเดิม” และไฟล์ชำระเงินอยู่ใน “วิธีรับแบบอื่น”';

  @override
  String get deskTourInvoicesTitle => 'ใบแจ้งหนี้';

  @override
  String get deskTourInvoicesText =>
      'ชำระใบแจ้งหนี้ที่มีคนส่งมา หรือออกใบแจ้งหนี้ให้คนที่ค้างจ่าย แท็บใช้สลับระหว่างสองอย่างนี้';

  @override
  String get deskTourActivityTitle => 'ประวัติ';

  @override
  String get deskTourActivityText =>
      'การชำระเงินทุกรายการพร้อมความคืบหน้าและรายละเอียด ตัวเลขบนแท็บนี้หมายความว่ามีบางอย่างต้องดำเนินการ';

  @override
  String get deskTourContactsTitle => 'ผู้ติดต่อ';

  @override
  String get deskTourContactsText =>
      'ที่อยู่ที่บันทึกไว้ตามชื่อ หน้า ส่ง เลือกจากที่นี่';

  @override
  String get deskTourNodeTitle => 'การตั้งค่า › โหนด';

  @override
  String get deskTourNodeText =>
      'โหนดที่กระเป๋าเงินใช้อ่านบล็อกเชน หน้าการตั้งค่าอื่น ๆ อยู่ทางซ้าย';

  @override
  String get deskTourHelpTitle => 'ความช่วยเหลือ';

  @override
  String get deskTourHelpText =>
      'หัวข้อความช่วยเหลือ รายงานปัญหา และ แสดงทัวร์อีกครั้ง';

  @override
  String deskTourCounter(int current, int total) {
    return '$current จาก $total';
  }

  @override
  String get deskTourSemantics => 'ทัวร์กระเป๋าเงิน';

  @override
  String get deskTourSkip => 'ข้ามทัวร์';

  @override
  String get deskTourBack => 'ย้อนกลับ';

  @override
  String get deskTourNext => 'ถัดไป';

  @override
  String get deskKitUnknown => 'ไม่ทราบ';

  @override
  String get deskKitRingCancelled => 'ยกเลิกแล้ว';

  @override
  String get deskKitRingConfirmed => 'ยืนยันแล้ว';

  @override
  String deskKitRingProgress(int confirmations, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      confirmations,
      locale: localeName,
      other: 'ยืนยันแล้ว $confirmations จาก $needed ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get deskKitHiddenAmount => 'จำนวนที่ซ่อนไว้';

  @override
  String get deskKitChooseFile => 'เลือกไฟล์';

  @override
  String deskKitNeedAction(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ต้องดำเนินการ $count รายการ',
    );
    return '$label, $_temp0';
  }

  @override
  String get deskKitCloseEsc => 'ปิด (Esc)';

  @override
  String get deskKitOptional => 'ไม่บังคับ';

  @override
  String get deskKitBackAlt => 'ย้อนกลับ (Alt+Left)';

  @override
  String deskKitStepOf(int current, int total) {
    return 'ขั้นตอน $current จาก $total';
  }

  @override
  String get deskKitReachCheck => 'ตรวจ';

  @override
  String get deskKitReachChecking => 'กำลังตรวจสอบจากอินเทอร์เน็ต…';

  @override
  String get deskKitReachNoIpTitle => 'ไม่พบ IP สาธารณะ';

  @override
  String get deskKitReachNoIpText =>
      'ถามจากอินเทอร์เน็ตไม่ได้ ลองอีกครั้งภายหลัง';

  @override
  String deskKitReachNoIpTextLan(String address) {
    return 'ถามจากอินเทอร์เน็ตไม่ได้ ลองอีกครั้งภายหลัง ในเครือข่ายภายใน: $address';
  }

  @override
  String get deskKitReachClosedTitle => 'เข้าถึงจากอินเทอร์เน็ตไม่ได้';

  @override
  String deskKitReachClosedText(String port) {
    return 'ส่งต่อพอร์ต TCP $port บนเราเตอร์มายังคอมพิวเตอร์เครื่องนี้ แล้วตรวจอีกครั้ง';
  }

  @override
  String deskKitReachClosedTextLan(String port, String address) {
    return 'ส่งต่อพอร์ต TCP $port บนเราเตอร์มายังคอมพิวเตอร์เครื่องนี้ ($address) แล้วตรวจอีกครั้ง';
  }

  @override
  String get deskKitReachUnknownTitle => 'ไม่ทราบว่าเข้าถึงได้ไหม';

  @override
  String get deskKitReachUnknownText =>
      'บริการตรวจพอร์ตไม่ตอบสนอง ลองอีกครั้งภายหลัง';

  @override
  String deskKitReachUnknownTextLan(String address) {
    return 'บริการตรวจพอร์ตไม่ตอบสนอง ลองอีกครั้งภายหลัง ในเครือข่ายภายใน: $address';
  }

  @override
  String get deskKitReachOpenTitle => 'เข้าถึงได้จากอินเทอร์เน็ต';

  @override
  String deskKitReachOpenText(String port) {
    return 'ส่งต่อพอร์ต $port แล้ว';
  }

  @override
  String deskKitReachOpenTextLan(String port, String address) {
    return 'ส่งต่อพอร์ต $port แล้ว ในเครือข่ายภายใน: $address';
  }

  @override
  String deskKitAgeSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วินาทีที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String deskKitAgeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count นาทีที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String deskKitAgeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ชั่วโมงที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String deskKitAgeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วันที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String get deskKitNodeBefore410 => 'โหนดก่อน 4.1.0';

  @override
  String get deskKitNodeNoAnswer => 'ไม่ตอบสนอง';

  @override
  String get deskKitNodesDisagree => 'โหนดเห็นบล็อกล่าสุดไม่ตรงกัน';

  @override
  String deskKitNodesAgree(String height) {
    return 'โหนดเห็นตรงกันที่ $height';
  }

  @override
  String deskKitNodesUp(int up, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      up,
      locale: localeName,
      other: 'โหนดทำงาน $up จาก $total',
    );
    return '$_temp0';
  }

  @override
  String deskKitEpicboxUp(int up, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      up,
      locale: localeName,
      other: 'เซิร์ฟเวอร์ Epicbox ทำงาน $up จาก $total',
    );
    return '$_temp0';
  }

  @override
  String deskKitLastBlock(String age) {
    return 'บล็อกล่าสุด $age';
  }

  @override
  String deskKitLimitedNetwork(String site) {
    return 'เข้าถึง $site ไม่ได้ ข้อมูลมาจากโหนดเท่านั้น';
  }

  @override
  String get deskKitFactHeight => 'ความสูง';

  @override
  String get deskKitFactVersion => 'เวอร์ชัน';

  @override
  String get deskKitFactAccepts => 'รับธุรกรรม';

  @override
  String get deskKitFactYes => 'ใช่';

  @override
  String get deskKitFactNotYet => 'ยังไม่รับ';

  @override
  String get deskKitFactUnknown => 'ไม่ทราบ';

  @override
  String get deskKitFactLatency => 'เวลาตอบสนอง';

  @override
  String get deskKitFactUptime => 'อัปไทม์';

  @override
  String get deskKitFactPeers => 'Peer';

  @override
  String get deskKitFactOperator => 'ผู้ดูแล';

  @override
  String get deskKitAtTip => 'ซิงค์แล้ว';

  @override
  String deskKitBehind(int count, String blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ตามหลัง $blocks บล็อก',
    );
    return '$_temp0';
  }

  @override
  String deskKitVersionOut(String version) {
    return 'มี $version แล้ว';
  }

  @override
  String get deskKitVersionLatest => 'ล่าสุด';

  @override
  String get deskKitUptimeWindow => '24 ชั่วโมงล่าสุด';

  @override
  String deskKitAtTime(String time) {
    return 'เมื่อ $time';
  }

  @override
  String get deskKitListedOfficial => 'อยู่ในรายการทางการ';

  @override
  String deskKitSourceChecked(String time, String site) {
    return '$site ตรวจเมื่อ $time';
  }

  @override
  String deskKitLatencyMeasured(String where) {
    return 'วัดเวลาตอบสนอง$where';
  }

  @override
  String deskKitSiteLastReached(String time, String site) {
    return '$site เข้าถึงล่าสุดเมื่อ $time';
  }

  @override
  String deskKitSince(String time) {
    return 'ตั้งแต่ $time';
  }

  @override
  String deskKitNodeSemantics(String status, String host) {
    return 'โหนด $status: $host';
  }

  @override
  String get deskKitNodeDownHead => 'โหนดไม่ตอบสนอง';

  @override
  String deskKitNodeDownText(String host) {
    return 'สลับไปใช้ $host ซึ่งเป็นโหนดอื่นที่ทำงานดีที่สุดไหม?';
  }

  @override
  String get deskKitSwitch => 'สลับ';

  @override
  String get deskKitLimitedInfo => 'ข้อมูลจำกัด';

  @override
  String deskKitFromStatusSite(String site) {
    return 'จาก $site';
  }

  @override
  String get deskKitOverTor => 'ผ่าน Tor';

  @override
  String get deskKitFromThisComputer => 'จากคอมพิวเตอร์เครื่องนี้';

  @override
  String deskKitNodeUse(String host) {
    return 'ใช้ $host';
  }

  @override
  String deskKitNodeUseOperator(String host, String operator) {
    return 'ใช้ $host, $operator';
  }

  @override
  String deskKitNodeUseDown(String host) {
    return 'ใช้ $host, ไม่ตอบสนอง';
  }

  @override
  String deskKitNodeUseOperatorDown(String host, String operator) {
    return 'ใช้ $host, $operator, ไม่ตอบสนอง';
  }

  @override
  String deskKitLocalNodeUse(String state) {
    return 'ใช้โหนดในเครื่อง, $state';
  }

  @override
  String get deskKitMethodWaitingTor => 'รอ Tor';

  @override
  String deskKitMethodOverTor(String host) {
    return '$host ผ่าน Tor';
  }

  @override
  String get deskKitMethodOff => 'ปิด';

  @override
  String get deskKitMethodEpicboxOffDetail =>
      'การชำระเงินที่ส่งถึงที่อยู่นี้รออยู่บนเซิร์ฟเวอร์ Epicbox';

  @override
  String get deskKitMethodSlow => 'ช้า';

  @override
  String deskKitMethodEpicboxDown(String host) {
    return '$host กระเป๋าเงินกำลังลองเชื่อมต่อใหม่';
  }

  @override
  String get deskKitMethodHttpOffDetail =>
      'โดยตรงจากกระเป๋าเงินอื่น ขณะที่กระเป๋าเงินนี้เปิดอยู่';

  @override
  String deskKitMethodHttpInternet(String port) {
    return 'จากอินเทอร์เน็ต พอร์ต $port';
  }

  @override
  String get deskKitMethodHttpLocal => 'เฉพาะคอมพิวเตอร์เครื่องนี้ (127.0.0.1)';

  @override
  String get deskKitMethodNotReceiving => 'รับไม่ได้';

  @override
  String deskKitMethodPortInUse(String port) {
    return 'พอร์ต $port ถูกโปรแกรมอื่นใช้อยู่ ปิดโปรแกรมนั้น หรือเปลี่ยนพอร์ตด้านล่าง';
  }

  @override
  String get deskKitMethodNotInBuild => 'ไม่มีในรุ่นนี้';

  @override
  String get deskKitMethodTorOffDetail =>
      'ช้ากว่าแต่เป็นส่วนตัวกว่า บางประเทศบล็อกหรือไม่อนุญาต';

  @override
  String get deskKitMethodTorNotPublished => 'ยังไม่ได้เผยแพร่';

  @override
  String deskKitMethodTorSendsWork(String reason) {
    return '$reason การส่งใช้ได้';
  }

  @override
  String get deskKitMethodTorNotReachableYet => 'ยังเข้าถึงที่อยู่ Tor ไม่ได้';

  @override
  String get deskKitMethodTorStoppedDetail => 'Tor หยุดแล้ว';

  @override
  String get deskKitMethodFiles => 'โดยตรง · โอนไฟล์';

  @override
  String get deskKitChipOverTor => 'ผ่าน Tor';

  @override
  String get deskKitChipStarting => 'Tor กำลังเริ่ม';

  @override
  String get deskKitChipNotConnected => 'Tor ไม่ได้เชื่อมต่อ';

  @override
  String get deskKitChipNotOverTor => 'ไม่ใช้ Tor';

  @override
  String get deskKitPasswordNote =>
      'ประเมินบนอุปกรณ์นี้จากความยาว คำที่พบบ่อย ชื่อ และรูปแบบ สำหรับผู้โจมตีที่เดา 100,000 ครั้งต่อวินาทีด้วยฮาร์ดแวร์ความเร็วสูง เป็นแนวทาง ไม่ใช่การรับประกัน';

  @override
  String get deskKitPasswordNoteLabel => 'วิธีประเมินเวลา';

  @override
  String get deskKitNotCopied => 'ไม่ได้คัดลอก';

  @override
  String get deskKitCopied => 'คัดลอกแล้ว';

  @override
  String deskKitQrOf(String title) {
    return 'โค้ด QR: $title';
  }

  @override
  String deskKitQrOfTag(String title, String tag) {
    return 'โค้ด QR: $title, $tag';
  }

  @override
  String deskKitQrShowOf(String title) {
    return 'แสดงโค้ดของ $title';
  }

  @override
  String get deskKitQrShow => 'แสดงโค้ด QR';

  @override
  String get deskKitQrHide => 'ซ่อนโค้ด';

  @override
  String get deskKitQrHideCode => 'ซ่อนโค้ด';

  @override
  String get deskSetAcctNotForgotten => 'ไม่ได้ลืม';

  @override
  String get deskSetAcctForgotten => 'ลืมบนคอมพิวเตอร์เครื่องนี้แล้ว';

  @override
  String get deskSetAcctForgottenText => 'ครั้งหน้าที่เปิดจะถามรหัสผ่าน';

  @override
  String get deskSetAcctLabelNotSaved => 'ไม่ได้บันทึกชื่อ';

  @override
  String get deskSetAcctEnterLabel => 'ใส่ชื่อ';

  @override
  String get deskSetAcctLabelSaved => 'บันทึกชื่อแล้ว';

  @override
  String get deskSetAcctLabel => 'ชื่อ';

  @override
  String get deskSetAcctLabelHint => 'แสดงในแอปนี้เท่านั้น';

  @override
  String get deskSetAcctSaveLabel => 'บันทึกชื่อ';

  @override
  String get deskSetAcctWalletFolder => 'โฟลเดอร์กระเป๋าเงิน';

  @override
  String get deskSetAcctAppFiles => 'ไฟล์ของแอป';

  @override
  String get deskSetAcctAppFilesHint => 'การตั้งค่าและไฟล์บันทึก';

  @override
  String get deskSetAcctNetwork => 'เครือข่าย';

  @override
  String get deskSetAcctNetworkHint => 'กำหนดตอนสร้างกระเป๋าเงิน';

  @override
  String get deskSetAcctRunSetup => 'เริ่มตั้งค่า…';

  @override
  String get deskSetAcctRemembered => 'จำไว้บนคอมพิวเตอร์เครื่องนี้แล้ว';

  @override
  String deskSetAcctRememberedHint(String who) {
    return 'เปิดตอนเริ่มโดยไม่ต้องใส่รหัสผ่าน เป็นเวลา 30 วันนับจากวันที่ตั้ง การส่งยังคงถามรหัสผ่าน $who';
  }

  @override
  String get deskSetAcctForget => 'ลืมคอมพิวเตอร์เครื่องนี้';

  @override
  String get deskSetAcctPasswordHint => 'ใช้ปลดล็อกกระเป๋าเงินนี้';

  @override
  String get deskSetAcctChangePassword => 'เปลี่ยนรหัสผ่าน…';

  @override
  String get deskSetAcctDeleteHint => 'ลบคีย์และฐานข้อมูล';

  @override
  String get deskSetAcctFolderNotFound => 'ไม่พบโฟลเดอร์';

  @override
  String deskSetAcctCopyPath(String title) {
    return 'คัดลอกพาธ: $title';
  }

  @override
  String deskSetBackupWhenToday(String time) {
    return 'วันนี้ $time';
  }

  @override
  String deskSetBackupWhenYesterday(String time) {
    return 'เมื่อวาน $time';
  }

  @override
  String deskSetBackupWhenDate(String day, String time) {
    return '$day $time';
  }

  @override
  String get deskSetBackupNeverExported => 'ยังไม่เคยส่งออก';

  @override
  String deskSetBackupLastExportNothingNew(String when) {
    return 'ส่งออกล่าสุด $when · ไม่มีอะไรใหม่ตั้งแต่นั้น';
  }

  @override
  String deskSetBackupLastExportSince(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'การชำระเงินใหม่ $count รายการ',
    );
    return 'ส่งออกล่าสุด $when · $_temp0';
  }

  @override
  String deskSetBackupWriteFailedHere(String reason) {
    return 'เขียนลงโฟลเดอร์ไม่ได้: $reason เลือกโฟลเดอร์อื่น';
  }

  @override
  String deskSetBackupWriteFailedIn(String folder, String reason) {
    return 'เขียนลง $folder ไม่ได้: $reason เลือกโฟลเดอร์อื่น';
  }

  @override
  String get deskSetBackupWriteFailed => 'เขียนไฟล์ไม่ได้ เลือกโฟลเดอร์อื่น';

  @override
  String get deskSetBackupExportTitle => 'ส่งออกข้อมูลกระเป๋าเงิน';

  @override
  String get deskSetBackupExportHint =>
      'ประวัติการชำระเงิน ผู้ติดต่อ ใบแจ้งหนี้ และการตั้งค่า ในไฟล์ที่เปิดได้เฉพาะกระเป๋าเงินที่มีวลีกู้คืนนี้ วลีอย่างเดียวนำกลับมาได้แค่ยอดคงเหลือ ไม่รวมสิ่งเหล่านี้';

  @override
  String get deskSetBackupExporting => 'กำลังส่งออก…';

  @override
  String get deskSetBackupExportButton => 'ส่งออก…';

  @override
  String get deskSetBackupImportTitle => 'นำเข้าข้อมูลกระเป๋าเงิน';

  @override
  String get deskSetBackupImportHint =>
      'นำประวัติการชำระเงิน ผู้ติดต่อ ใบแจ้งหนี้ และการตั้งค่าของกระเป๋าเงินนี้กลับมาจากไฟล์ข้อมูลกระเป๋าเงิน ไม่มีอะไรถูกลบ นำเข้าไฟล์เดิมซ้ำก็ไม่เปลี่ยนอะไร';

  @override
  String get deskSetBackupImportButton => 'นำเข้า…';

  @override
  String get deskSetBackupCsvHint =>
      'ตารางธรรมดาสำหรับสเปรดชีต ไม่ได้เข้ารหัส และนำเข้ากลับไม่ได้';

  @override
  String get deskSetBackupSaveDialogTitle => 'บันทึกข้อมูลกระเป๋าเงิน';

  @override
  String get deskSetBackupNotSaved => 'ไม่ได้บันทึก';

  @override
  String get deskSetBackupInFile => 'ในไฟล์';

  @override
  String deskSetBackupInFileCounts(int payments, int contacts) {
    String _temp0 = intl.Intl.pluralLogic(
      payments,
      locale: localeName,
      other: 'การชำระเงิน $payments รายการ',
    );
    String _temp1 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: 'ผู้ติดต่อ $contacts ราย',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get deskSetBackupInFileSub =>
      'ใครจ่ายอะไร ค่าธรรมเนียม โน้ต และป้ายกำกับ; ใบแจ้งหนี้; การตั้งค่า';

  @override
  String get deskSetBackupNotIn => 'ไม่มีในไฟล์';

  @override
  String get deskSetBackupNotInValue => 'วลีกู้คืน คีย์ รหัสผ่าน';

  @override
  String get deskSetBackupOpensWith => 'เปิดได้ด้วย';

  @override
  String get deskSetBackupOpensWithValue =>
      'กระเป๋าเงินนี้ หรือกระเป๋าเงินที่กู้คืนจากวลีกู้คืนเดียวกัน';

  @override
  String get deskSetBackupFile => 'ไฟล์';

  @override
  String get deskSetBackupFileNote => 'ไฟล์เก็บทุกอย่างถึงปัจจุบัน';

  @override
  String get deskSetBackupExportDesc =>
      'ไฟล์ที่มีประวัติการชำระเงิน ผู้ติดต่อ ใบแจ้งหนี้ และการตั้งค่าของกระเป๋าเงินนี้';

  @override
  String get deskSetBackupSaved => 'บันทึกแล้ว';

  @override
  String get deskSetBackupKeepCopy =>
      'เก็บสำเนาไว้นอกคอมพิวเตอร์เครื่องนี้ เช่น แฟลชไดรฟ์ USB ไดรฟ์อื่น หรือคลาวด์';

  @override
  String get deskSetBackupOpenFolder => 'เปิดโฟลเดอร์';

  @override
  String get deskSetBackupSaving => 'กำลังบันทึก…';

  @override
  String get deskSetBackupTryAgain => 'ลองอีกครั้ง';

  @override
  String get deskSetBackupSaveAs => 'บันทึกเป็น…';

  @override
  String get deskSetBackupOpenDialogTitle => 'เปิดไฟล์ข้อมูลกระเป๋าเงิน';

  @override
  String get deskSetBackupNothingNew => 'ไม่มีอะไรใหม่';

  @override
  String deskSetBackupNothingNewBody(String file) {
    return 'ทุกรายการใน $file มีอยู่แล้ว';
  }

  @override
  String get deskSetBackupImported => 'นำเข้าแล้ว';

  @override
  String deskSetBackupReading(String file) {
    return 'กำลังอ่าน $file…';
  }

  @override
  String get deskSetBackupNotImported => 'ไม่ได้นำเข้า';

  @override
  String get deskSetBackupBringsBack => 'นำกลับมา';

  @override
  String get deskSetBackupBringsBackValue =>
      'รายละเอียดและโน้ตของการชำระเงิน การชำระเงินเก่าที่หายไปจากรายการ ผู้ติดต่อ ใบแจ้งหนี้ และการตั้งค่า';

  @override
  String get deskSetBackupNeeds => 'ต้องใช้';

  @override
  String get deskSetBackupNeedsValue =>
      'ไฟล์จากกระเป๋าเงินนี้ (วลีกู้คืนเดียวกัน) กู้คืนกระเป๋าเงินจากวลีก่อน';

  @override
  String get deskSetBackupChooseFile => 'เลือกไฟล์…';

  @override
  String get deskSetBackupImportDesc =>
      'นำประวัติการชำระเงิน ผู้ติดต่อ ใบแจ้งหนี้ และการตั้งค่าของกระเป๋าเงินนี้กลับมา ข้อมูลที่มีอยู่ยังคงอยู่';

  @override
  String get deskSetBackupSaveCsvDialogTitle => 'บันทึกการชำระเงินเป็น CSV';

  @override
  String get deskSetBackupCsvDialogTitle => 'ส่งออก CSV';

  @override
  String get deskSetBackupCsvDialogDesc =>
      'ตารางธรรมดาของการชำระเงินในกระเป๋าเงินนี้ สำหรับสเปรดชีต';

  @override
  String deskSetBackupCsvSavedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'การชำระเงิน $count รายการ',
    );
    return '$_temp0 เรียงจากใหม่สุด จำนวนเป็น EPIC ทศนิยม 8 ตำแหน่ง วันที่เป็น UTC';
  }

  @override
  String get deskSetBackupDateError => 'ใส่วันที่แบบ 2026-01-31';

  @override
  String get deskSetBackupDateHint => 'YYYY-MM-DD';

  @override
  String get deskSetBackupRange => 'ช่วง';

  @override
  String get deskSetBackupRangeAll => 'ทั้งหมด';

  @override
  String get deskSetBackupRangeThisYear => 'ปีนี้';

  @override
  String get deskSetBackupRangeLastYear => 'ปีที่แล้ว';

  @override
  String get deskSetBackupRangeCustom => 'กำหนดเอง';

  @override
  String get deskSetBackupFrom => 'ตั้งแต่';

  @override
  String get deskSetBackupTo => 'ถึง';

  @override
  String deskSetBackupCsvInfo(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'การชำระเงิน $count รายการ',
    );
    return '$_temp0 · $file';
  }

  @override
  String deskSetBackupCsvInfoNoCount(String file) {
    return '$file';
  }

  @override
  String get deskSetBackupNotEncrypted => 'ไม่ได้เข้ารหัส';

  @override
  String get deskSetBackupNotEncryptedBody =>
      'ใครมีไฟล์ก็อ่านจำนวน วันที่ ที่อยู่ และโน้ตได้';

  @override
  String deskSetBackupReminderNever(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'การชำระเงิน $count รายการยังไม่อยู่ในข้อมูลกระเป๋าเงินที่ส่งออก',
    );
    return '$_temp0';
  }

  @override
  String deskSetBackupReminderChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'การชำระเงิน $count รายการเป็นรายการใหม่หรือเปลี่ยนไปตั้งแต่ส่งออกข้อมูลกระเป๋าเงินครั้งล่าสุด',
    );
    return '$_temp0';
  }

  @override
  String get deskSetBackupReminderBody =>
      'การกู้คืนจากวลีกู้คืนนำยอดคงเหลือกลับมา แต่ไม่รวมว่าใครจ่ายอะไร';

  @override
  String get deskSetBackupNotNow => 'ไว้ทีหลัง';

  @override
  String get deskSetDlgPwChanged => 'เปลี่ยนรหัสผ่านแล้ว';

  @override
  String get deskSetDlgPwTitle => 'เปลี่ยนรหัสผ่าน';

  @override
  String get deskSetDlgPwDescPlain =>
      'ตั้งแต่นี้รหัสผ่านใหม่จะใช้ปลดล็อกกระเป๋าเงินนี้ และคอมพิวเตอร์เครื่องนี้จะไม่จำไว้อีก';

  @override
  String get deskSetDlgPwCurrent => 'รหัสผ่านปัจจุบัน';

  @override
  String get deskSetDlgPwWrong => 'รหัสผ่านไม่ถูกต้อง';

  @override
  String get deskSetDlgPwNew => 'รหัสผ่านใหม่';

  @override
  String get deskSetDlgPwRepeat => 'ใส่รหัสผ่านใหม่อีกครั้ง';

  @override
  String deskSetDlgRemoveToastList(String name) {
    return 'นำ $name ออกจากรายการแล้ว';
  }

  @override
  String deskSetDlgRemoveToastDeleted(String name) {
    return 'ลบ $name แล้ว';
  }

  @override
  String get deskSetDlgRemoveFilesKept => 'เก็บไฟล์ไว้';

  @override
  String deskSetDlgRemoveTitle(String name) {
    return 'นำ $name ออกไหม?';
  }

  @override
  String get deskSetDlgRemoveWhat => 'สิ่งที่จะนำออก';

  @override
  String get deskSetDlgRemoveFromList => 'นำออกจากรายการ';

  @override
  String deskSetDlgRemoveFromListHint(String folder) {
    return 'ไฟล์ยังอยู่ใน $folder ใช้ เพิ่มกระเป๋าเงิน เพื่อนำกลับมา';
  }

  @override
  String get deskSetDlgDeleteWallet => 'ลบกระเป๋าเงิน';

  @override
  String deskSetDlgRemoveDeleteHint(String folder) {
    return 'ลบคีย์และฐานข้อมูลออกจาก $folder กู้คืนได้ด้วยวลีกู้คืนเท่านั้น หากไม่มีวลี เหรียญจะหายไป';
  }

  @override
  String get deskSetDlgRemoveUnlock => 'ปลดล็อกกระเป๋าเงินนี้';

  @override
  String get deskSetDlgRemoveIrreversible => 'ย้อนกลับไม่ได้';

  @override
  String get deskSetDlgRemoveIrreversibleBody =>
      'กู้คืนกระเป๋าเงินได้ด้วยวลีกู้คืนเท่านั้น หากไม่มีวลี เหรียญจะหายไปถาวร';

  @override
  String get deskSetDlgRemoveName => 'ชื่อกระเป๋าเงิน';

  @override
  String deskSetDlgRemoveTypeName(String name) {
    return 'พิมพ์ $name เพื่อยืนยัน';
  }

  @override
  String get deskSetDlgRemoveNameMismatch => 'ชื่อไม่ตรงกัน';

  @override
  String get deskSetDlgPassword => 'รหัสผ่าน';

  @override
  String get deskSetDlgPhraseWritten => 'จดวลีกู้คืนไว้แล้ว';

  @override
  String get deskSetDlgRemoving => 'กำลังนำออก…';

  @override
  String get deskSetDlgWalletLocked => 'กระเป๋าเงินล็อกอยู่';

  @override
  String get deskSetDlgDeleteTitle => 'ลบกระเป๋าเงินนี้ไหม?';

  @override
  String get deskSetDlgDeleteDesc =>
      'ลบกระเป๋าเงินและ seed ออกจากคอมพิวเตอร์เครื่องนี้ กู้คืนได้ด้วยวลีกู้คืนเท่านั้น หากไม่มีวลี เหรียญจะหายไป';

  @override
  String get deskSetFrameTitle => 'การตั้งค่า';

  @override
  String get deskSetFrameSections => 'หมวดการตั้งค่า';

  @override
  String get deskSetFrameNode => 'โหนด';

  @override
  String get deskSetFramePrivacy => 'ความเป็นส่วนตัว';

  @override
  String get deskSetFrameAppearance => 'การแสดงผล';

  @override
  String get deskSetFrameThisWallet => 'กระเป๋าเงินนี้';

  @override
  String get deskSetFrameAllWallets => 'กระเป๋าเงินทั้งหมด';

  @override
  String get deskSetFramePhrase => 'วลีกู้คืน';

  @override
  String get deskSetFrameRescan => 'ตรวจยอดใหม่';

  @override
  String get deskSetFrameAbout => 'เกี่ยวกับ';

  @override
  String get deskSetFrameHelp => 'ความช่วยเหลือ';

  @override
  String get deskSetFrameChecking => 'กำลังตรวจสอบ…';

  @override
  String get deskSetFrameNodeSynced => 'ซิงค์แล้ว';

  @override
  String get deskSetFrameNodeSyncing => 'กำลังซิงค์';

  @override
  String get deskSetFrameNever => 'ไม่เคย';

  @override
  String get deskSetFrameJustNow => 'เมื่อสักครู่';

  @override
  String deskSetFrameMinAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count นาทีที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String deskSetFrameHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ชั่วโมงที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String deskSetFrameDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วันที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String get deskSetComboOpens => 'เปิดรายการ';

  @override
  String get deskSetComboNoAnswer => 'ยังไม่ตอบสนอง';

  @override
  String deskSetComboUse(String host) {
    return 'ใช้ $host';
  }

  @override
  String get deskSetLnodeDidNotStart => 'โหนดไม่เริ่มทำงาน';

  @override
  String get deskSetLnodeDidNotStop => 'โหนดไม่หยุดทำงาน';

  @override
  String get deskSetLnodeDidNotRestart => 'โหนดไม่ได้รีสตาร์ท';

  @override
  String get deskSetLnodeMoved => 'ย้ายข้อมูลบล็อกเชนแล้ว';

  @override
  String get deskSetLnodeFolderChanged => 'เปลี่ยนโฟลเดอร์ข้อมูลแล้ว';

  @override
  String get deskSetLnodeFolderFailed => 'ไม่ได้เปลี่ยนโฟลเดอร์';

  @override
  String get deskSetLnodeStart => 'เริ่ม';

  @override
  String get deskSetLnodeStop => 'หยุด';

  @override
  String get deskSetLnodeRestart => 'รีสตาร์ท';

  @override
  String get deskSetLnodeTabStatus => 'สถานะ';

  @override
  String get deskSetLnodeTabPeers => 'Peer';

  @override
  String get deskSetLnodeWhileSyncing => 'ระหว่างซิงค์';

  @override
  String deskSetLnodeWhileSyncingText(String host) {
    return 'ใช้ $host จนกว่าโหนดในเครื่องจะซิงค์เสร็จ';
  }

  @override
  String get deskSetLnodeChange => 'เปลี่ยน…';

  @override
  String deskSetLnodeUseWhileSyncing(String host) {
    return 'ใช้ $host ระหว่างซิงค์';
  }

  @override
  String get deskSetLnodeDataFolder => 'โฟลเดอร์ข้อมูล';

  @override
  String deskSetLnodeUsed(String size) {
    return 'ใช้ไป $size';
  }

  @override
  String get deskSetLnodeFreeUnknown => 'ไม่ทราบพื้นที่ว่าง';

  @override
  String deskSetLnodeFree(String size) {
    return 'ว่าง $size';
  }

  @override
  String get deskSetLnodeOpen => 'เปิด';

  @override
  String get deskSetLnodeFolderNotOpened => 'เปิดโฟลเดอร์ไม่ได้';

  @override
  String get deskSetLnodeChainData => 'ข้อมูลบล็อกเชน';

  @override
  String get deskSetLnodeChainPointed =>
      'โหนดนี้อ่านโฟลเดอร์ของโปรแกรมอื่น ให้ลบที่โปรแกรมนั้น';

  @override
  String get deskSetLnodeChainText =>
      'ใช้ข้อมูลบล็อกเชนที่โหนด Epic อื่นทิ้งไว้บนคอมพิวเตอร์เครื่องนี้ หรือลบข้อมูลของโหนดนี้แล้วดาวน์โหลดบล็อกเชนใหม่';

  @override
  String get deskSetLnodeReuse => 'ใช้ข้อมูลที่มีอยู่…';

  @override
  String get deskSetLnodeDelete => 'ลบ…';

  @override
  String get deskSetLnodeAutostart => 'เริ่มพร้อมแอป';

  @override
  String get deskSetLnodeAutostartHint =>
      'เริ่มโหนดเมื่อเปิดแอป และซิงค์ต่อเนื่องขณะแอปเปิดอยู่';

  @override
  String get deskSetLnodeViewLog => 'ดูบันทึกโหนด';

  @override
  String get deskSetLnodeChangeFolder => 'เปลี่ยนโฟลเดอร์…';

  @override
  String deskSetLnodeUseMeanwhile(String host) {
    return 'ใช้ $host ระหว่างนี้';
  }

  @override
  String get deskSetLnodeWaitingPeers => 'รอ peer';

  @override
  String get deskSetLnodeSyncingLower => 'กำลังซิงค์';

  @override
  String deskSetLnodeStageUsing(String stage, String host) {
    return '$stage · ใช้ $host ระหว่างนี้';
  }

  @override
  String get deskSetLnodeNothingUntilSynced =>
      'ส่งหรือรับไม่ได้จนกว่าโหนดในเครื่องจะซิงค์เสร็จ';

  @override
  String get deskSetLnodeAtTip => 'ถึงบล็อกล่าสุด';

  @override
  String get deskSetLnodeStalledDetail =>
      'ไม่คืบหน้า 5 นาที รีสตาร์ทไปแล้วหนึ่งครั้ง';

  @override
  String get deskSetLnodeNoProgress => 'โหนดไม่คืบหน้า';

  @override
  String get deskSetLnodeNoProgressText =>
      'เริ่มโหนดอีกครั้ง หรือดูบันทึกของโหนด';

  @override
  String deskSetLnodePortInUse(String port) {
    return 'พอร์ต $port ถูกโปรแกรมอื่นใช้อยู่';
  }

  @override
  String get deskSetLnodePortInUseText =>
      'ปิดโปรแกรมนั้น หรือเลือกโหนดนั้นใต้ เซิร์ฟเวอร์โหนด';

  @override
  String get deskSetLnodeDiskLow => 'ไดรฟ์นี้มีพื้นที่ว่างไม่ถึง 2 GB';

  @override
  String get deskSetLnodeDiskLowText =>
      'เพิ่มพื้นที่ว่าง หรือเปลี่ยนโฟลเดอร์ข้อมูล';

  @override
  String get deskSetLnodeMissing => 'การติดตั้งนี้ไม่มีโปรแกรมโหนด';

  @override
  String get deskSetLnodeMissingText => 'ติดตั้งกระเป๋าเงินใหม่';

  @override
  String get deskSetLnodeStopped => 'โหนดหยุดทำงานเอง';

  @override
  String get deskSetLnodeStoppedText => 'บันทึกบรรทัดท้าย ๆ อาจบอกสาเหตุ';

  @override
  String deskSetLnodeUsesMeanwhile(String host) {
    return 'กระเป๋าเงินใช้ $host ระหว่างนี้';
  }

  @override
  String get deskSetLnodeNothingUntilRuns => 'ส่งไม่ได้จนกว่าโหนดจะทำงาน';

  @override
  String get deskSetLnodeTilePeers => 'Peer';

  @override
  String get deskSetLnodeTileSync => 'ซิงค์';

  @override
  String get deskSetLnodeTileDownload => 'ดาวน์โหลด';

  @override
  String deskSetLnodeSoFar(String size) {
    return 'ได้ $size แล้ว';
  }

  @override
  String get deskSetLnodeTileDisk => 'ข้อมูลบล็อกเชนบนดิสก์';

  @override
  String deskSetLnodeThisSession(String size) {
    return '+$size ในรอบนี้';
  }

  @override
  String deskSetLnodeVersion(String version) {
    return 'เวอร์ชัน $version';
  }

  @override
  String deskSetLnodeRunning(String duration) {
    return 'ทำงานมา $duration';
  }

  @override
  String deskSetLnodeStoppedAt(String time) {
    return 'หยุดเมื่อ $time';
  }

  @override
  String deskSetLnodePeersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เชื่อมต่อ $count peer',
    );
    return '$_temp0';
  }

  @override
  String deskSetLnodeMoving(String done, String total) {
    return 'กำลังย้ายข้อมูลบล็อกเชน · $done จาก $total';
  }

  @override
  String get deskSetLnodeConnectingPeers => 'กำลังเชื่อมต่อ peer';

  @override
  String deskSetLnodeStartedSecAgo(int seconds) {
    return 'เริ่มเมื่อ $seconds วินาทีที่แล้ว';
  }

  @override
  String deskSetLnodeStartedAgo(String duration) {
    return 'เริ่มเมื่อ $duration ที่แล้ว';
  }

  @override
  String get deskSetLnodeSettingsChanged => 'การตั้งค่าเปลี่ยนแล้ว';

  @override
  String get deskSetLnodeSettingsChangedText =>
      'การเปลี่ยนแปลงจะมีผลเมื่อรีสตาร์ทครั้งถัดไป';

  @override
  String get deskSetLnodeSampled => 'วัดค่าทุก 30 วินาทีขณะหน้านี้เปิดอยู่';

  @override
  String get deskSetLnodeTomlEdited =>
      'epic-server.toml ถูกแก้ด้วยมือ การตั้งค่า peer และโฟลเดอร์ที่นี่จึงไม่มีผล';

  @override
  String get deskSetLnodeSyncProgress => 'ความคืบหน้าการซิงค์';

  @override
  String get deskSetLnodeStepHeaders => 'Header';

  @override
  String get deskSetLnodeStepChainState => 'สถานะบล็อกเชน';

  @override
  String get deskSetLnodeStepBlocks => 'บล็อก';

  @override
  String get deskSetLnodeStepsNone => 'ขั้นตอนการซิงค์: ยังไม่เริ่ม';

  @override
  String deskSetLnodeStepOf(int n, String name) {
    return 'ขั้นตอนการซิงค์ $n จาก 4: $name';
  }

  @override
  String deskSetLndAskTitle(String host) {
    return 'ใช้ $host จนกว่าโหนดในเครื่องจะซิงค์เสร็จไหม?';
  }

  @override
  String deskSetLndAskDesc(String host) {
    return '$host ซึ่งเป็นโหนดสาธารณะ ใช้แทนได้จนกว่าโหนดในเครื่องจะซิงค์เสร็จ';
  }

  @override
  String get deskSetLndAskNote =>
      'ถามครั้งเดียว เปลี่ยนโหนดและตัวเลือกนี้ได้ที่ การตั้งค่า › โหนด › ระหว่างซิงค์';

  @override
  String get deskSetLndAskWait => 'รอโหนดในเครื่อง';

  @override
  String deskSetLndAskUse(String host) {
    return 'ใช้ $host';
  }

  @override
  String get deskSetLndPickTitle => 'โหนดระหว่างซิงค์';

  @override
  String get deskSetLndPickDesc =>
      'โหนดสาธารณะที่กระเป๋าเงินใช้จนกว่าโหนดในเครื่องจะซิงค์เสร็จ';

  @override
  String get deskSetLndDeleted => 'ลบข้อมูลบล็อกเชนแล้ว';

  @override
  String deskSetLndFreed(String size) {
    return 'ได้พื้นที่คืน $size';
  }

  @override
  String get deskSetLndNotDeleted => 'ไม่ได้ลบข้อมูลบล็อกเชน';

  @override
  String get deskSetLndDeleteTitle => 'ลบข้อมูลบล็อกเชน';

  @override
  String deskSetLndDeleteDesc(String size, String path) {
    return 'ลบ $size ออกจาก $path บล็อกเชนจะดาวน์โหลดใหม่เมื่อเริ่มครั้งถัดไป คีย์และประวัติยังอยู่';
  }

  @override
  String deskSetLndDeleteDescNoSize(String path) {
    return 'ลบข้อมูลบล็อกเชนออกจาก $path โหนดจะหยุด และบล็อกเชนทั้งหมดจะดาวน์โหลดใหม่เมื่อเริ่มครั้งถัดไป (หลายชั่วโมง) คีย์และประวัติของกระเป๋าเงินไม่ได้รับผลกระทบ';
  }

  @override
  String deskSetLndTypeToConfirm(String word) {
    return 'พิมพ์ “$word” เพื่อยืนยัน';
  }

  @override
  String deskSetLndTypeToConfirmLabel(String word) {
    return 'พิมพ์ $word เพื่อยืนยัน';
  }

  @override
  String get deskSetLndSourceCli => 'epic (โหนดแบบบรรทัดคำสั่ง)';

  @override
  String get deskSetLndSourceGui => 'Epic GUI';

  @override
  String get deskSetLndSourceBundled => 'Epic Wallet รุ่นก่อน';

  @override
  String get deskSetLndSourceCustom => 'โฟลเดอร์อื่น';

  @override
  String get deskSetLndInUse => 'ใช้ข้อมูลบล็อกเชนนี้แล้ว';

  @override
  String get deskSetLndNotInUse => 'ไม่ได้ใช้โฟลเดอร์นี้';

  @override
  String get deskSetLndReuseTitle => 'พบข้อมูลบล็อกเชน';

  @override
  String get deskSetLndReuseDesc =>
      'โหนด Epic อื่นทิ้งข้อมูลบล็อกเชนไว้ที่นี่ โหนดในเครื่องอ่านโฟลเดอร์นั้นแทนการดาวน์โหลดบล็อกเชนได้';

  @override
  String get deskSetLndLooking => 'กำลังค้นหา…';

  @override
  String deskSetLndLastWritten(String date) {
    return 'เขียนล่าสุด $date';
  }

  @override
  String get deskSetLndLocked => 'โปรแกรมอื่นใช้อยู่';

  @override
  String get deskSetLndNothingCopied =>
      'ไม่มีการคัดลอก: โหนดอ่านโฟลเดอร์นั้น และ ลบข้อมูลบล็อกเชน จะปิดไว้สำหรับโฟลเดอร์นั้น';

  @override
  String get deskSetLndFresh => 'ดาวน์โหลดใหม่';

  @override
  String deskSetLndFreshLine(String size) {
    return 'ลงในโฟลเดอร์ของกระเป๋าเงินเอง ประมาณ $size';
  }

  @override
  String get deskSetLndLogTitle => 'บันทึกโหนด';

  @override
  String get deskSetLndReading => 'กำลังอ่าน…';

  @override
  String get deskSetLndLogNote =>
      '200 บรรทัดสุดท้ายของ epic-server.log ในโฟลเดอร์ข้อมูล ใหม่สุดอยู่ด้านล่าง';

  @override
  String get deskSetLndBadFolder => 'โฟลเดอร์นั้นใช้ไม่ได้';

  @override
  String get deskSetLndChooseAnother => 'เลือกโฟลเดอร์อื่น';

  @override
  String deskSetLndMoveTitle(String size, String folder) {
    return 'ย้าย $size ไปที่ $folder ไหม?';
  }

  @override
  String get deskSetLndMoveDesc =>
      'โหนดจะหยุดระหว่างย้ายข้อมูล แล้วเริ่มอีกครั้งจากโฟลเดอร์ใหม่';

  @override
  String get deskSetLndStartFresh => 'เริ่มใหม่ที่นั่น';

  @override
  String get deskSetLndMove => 'ย้าย';

  @override
  String get deskSetLndProbNotEmpty => 'โฟลเดอร์ไม่ว่าง';

  @override
  String get deskSetLndProbInsideSource => 'โฟลเดอร์นี้อยู่ในโฟลเดอร์ปัจจุบัน';

  @override
  String get deskSetLndProbSourceInside => 'โฟลเดอร์ปัจจุบันอยู่ในโฟลเดอร์นี้';

  @override
  String deskSetLndProbSpace(String needed, String free) {
    return 'พื้นที่ไม่พอ: ต้องใช้ $needed มีว่าง $free';
  }

  @override
  String deskSetLndProbSpaceUnknown(String needed) {
    return 'พื้นที่ไม่พอ: ต้องใช้ $needed ไม่ทราบพื้นที่ว่าง';
  }

  @override
  String get deskSetLndProbLocked => 'โปรแกรมอื่นใช้โฟลเดอร์ปัจจุบันอยู่';

  @override
  String get deskSetLndProbMissing => 'ไม่พบข้อมูลบล็อกเชนปัจจุบัน';

  @override
  String get deskSetLndProbNotWritable => 'เขียนลงโฟลเดอร์นี้ไม่ได้';

  @override
  String get deskSetLndProbIncomplete => 'ข้อมูลบล็อกเชนปัจจุบันไม่ครบ';

  @override
  String get deskSetLndProbForeign =>
      'มีข้อมูลบล็อกเชนของโปรแกรมอื่นอยู่ที่นั่น';

  @override
  String get deskSetPeersBannedToast => 'แบน peer แล้ว';

  @override
  String get deskSetPeersUnbannedToast => 'เลิกแบน peer แล้ว';

  @override
  String deskSetPeersNotAddress(String port) {
    return 'ไม่ใช่ที่อยู่ IP และพอร์ต เช่น 203.0.113.5:$port';
  }

  @override
  String get deskSetPeersAlreadyPreferred => 'อยู่ในรายการแล้ว';

  @override
  String deskSetPeersMaxRange(int min, int max) {
    return '$min ถึง $max';
  }

  @override
  String get deskSetPeersReading => 'กำลังอ่าน peer…';

  @override
  String deskSetPeersSummary(int connected, int inbound, int outbound) {
    return 'เชื่อมต่อ $connected · เข้า $inbound · ออก $outbound';
  }

  @override
  String deskSetPeersSummaryBanned(
    int connected,
    int inbound,
    int outbound,
    int banned,
  ) {
    return 'เชื่อมต่อ $connected · เข้า $inbound · ออก $outbound · แบน $banned';
  }

  @override
  String get deskSetPeersIn => 'เข้า';

  @override
  String get deskSetPeersOut => 'ออก';

  @override
  String get deskSetPeersBan => 'แบน';

  @override
  String get deskSetPeersColAddress => 'ที่อยู่';

  @override
  String get deskSetPeersColDirection => 'ทิศทาง';

  @override
  String get deskSetPeersColVersion => 'เวอร์ชัน';

  @override
  String get deskSetPeersColHeight => 'ความสูง';

  @override
  String get deskSetPeersColFirstSeen => 'พบครั้งแรก';

  @override
  String get deskSetPeersNone => 'ไม่มี peer เชื่อมต่อ';

  @override
  String deskSetPeersMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อีก $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String deskSetPeersRefreshed(int seconds) {
    return 'รีเฟรชทุก $seconds วินาที';
  }

  @override
  String get deskSetPeersBanned => 'แบนแล้ว';

  @override
  String deskSetPeersBannedAt(String time) {
    return 'แบนเมื่อ $time';
  }

  @override
  String get deskSetPeersUnban => 'เลิกแบน';

  @override
  String get deskSetPeersPreferred => 'Peer ที่ต้องการ';

  @override
  String get deskSetPeersPreferredLabel =>
      'Peer ที่ต้องการ ที่อยู่ IP และพอร์ต';

  @override
  String get deskSetPeersAdd => 'เพิ่ม';

  @override
  String get deskSetPeersMaxIn => 'ขาเข้าสูงสุด';

  @override
  String get deskSetPeersMaxInLabel => 'Peer ขาเข้าสูงสุด';

  @override
  String get deskSetPeersMaxOut => 'ขาออกสูงสุด';

  @override
  String get deskSetPeersMaxOutLabel => 'Peer ขาออกสูงสุด';

  @override
  String deskSetPeersPreferredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ที่ต้องการ $count รายการ:',
    );
    return '$_temp0';
  }

  @override
  String deskSetPeersForget(String peer) {
    return 'ลบ $peer';
  }

  @override
  String deskSetPeersNote(int min, int max, int def) {
    return 'ขาเข้าและขาออกสูงสุด: $min ถึง $max (ค่าเริ่มต้น $def)';
  }

  @override
  String get deskSetLndDeleteQuestion => 'ลบข้อมูลบล็อกเชนไหม?';

  @override
  String get deskSetLogsMemoryOnly => 'บันทึกเก็บไว้ในหน่วยความจำเท่านั้น';

  @override
  String get deskSetLogsClearTitle => 'ล้างบันทึกไหม?';

  @override
  String get deskSetLogsClearDesc =>
      'ลบไฟล์บันทึก รายงานที่ส่งภายหลังจะมีเฉพาะสิ่งที่บันทึกตั้งแต่นี้';

  @override
  String get deskSetLogsClear => 'ล้างบันทึก';

  @override
  String get deskSetLogsCleared => 'ล้างบันทึกแล้ว';

  @override
  String deskSetLogsToday(String time) {
    return 'วันนี้ $time';
  }

  @override
  String deskSetLogsTomorrow(String time) {
    return 'พรุ่งนี้ $time';
  }

  @override
  String get deskSetLogsTitle => 'บันทึก';

  @override
  String get deskSetLogsLevel => 'ระดับบันทึก';

  @override
  String get deskSetLogsLevelNormal =>
      'ปกติ แบบละเอียดจะเก็บบรรทัดมากขึ้นบนดิสก์ 24 ชั่วโมง ที่อยู่อาจปรากฏในไฟล์ แต่รายงานจะตัดออก';

  @override
  String deskSetLogsLevelDetailed(String until) {
    return 'ละเอียดถึง $until แล้วกลับเป็นปกติ ที่อยู่อาจปรากฏในไฟล์ แต่รายงานจะตัดออก';
  }

  @override
  String deskSetLogsLevelDetailedCore(String until) {
    return 'ละเอียดถึง $until แล้วกลับเป็นปกติ ที่อยู่อาจปรากฏในไฟล์ แต่รายงานจะตัดออก บรรทัดของแกนกระเป๋าเงินจะละเอียดตั้งแต่เปิดแอปครั้งถัดไป';
  }

  @override
  String get deskSetLogsNormal => 'ปกติ';

  @override
  String get deskSetLogsDetailed => 'ละเอียด';

  @override
  String get deskSetLogsFiles => 'ไฟล์บันทึก';

  @override
  String deskSetLogsSize(String size, String max) {
    return 'ขนาดปัจจุบัน $size จาก $max เก็บไฟล์เก่าไว้หนึ่งไฟล์';
  }

  @override
  String get deskSetLogsOpenFolder => 'เปิดโฟลเดอร์บันทึก';

  @override
  String deskSetNodePortNote(String port) {
    return 'ตรวจสอบที่อยู่และพอร์ต (ปกติคือ $port)';
  }

  @override
  String deskSetNodeListNote(String site) {
    return 'สถานะจาก $site เวลาตอบสนองวัดจากคอมพิวเตอร์เครื่องนี้';
  }

  @override
  String get deskSetNodeRowNotSetUp => 'ยังไม่ได้ตั้งค่า';

  @override
  String get deskSetNodeRowStopped => 'หยุดอยู่';

  @override
  String get deskSetNodeRowStarting => 'กำลังเริ่ม';

  @override
  String deskSetNodeRowSyncingPct(String percent) {
    return 'กำลังซิงค์ $percent';
  }

  @override
  String get deskSetNodeRowStalled => 'ค้าง';

  @override
  String get deskSetNodeRowFailed => 'ล้มเหลว';

  @override
  String get deskSetNodeLocalInUse => 'ใช้โหนดในเครื่องแล้ว';

  @override
  String get deskSetNodeLocalInUseText =>
      'จะดาวน์โหลดบล็อกเชนทั้งหมด ต้องมีพื้นที่ว่าง 5 GB';

  @override
  String get deskSetNodeLocalNode => 'โหนดในเครื่อง';

  @override
  String get deskSetNodeGroupComputer => 'คอมพิวเตอร์เครื่องนี้';

  @override
  String get deskSetNodeServer => 'เซิร์ฟเวอร์โหนด';

  @override
  String get deskSetNodeServerHint =>
      'โหนดที่กระเป๋าเงินใช้อ่านบล็อกเชนและส่งธุรกรรม';

  @override
  String get deskSetNodeBackground => 'ซิงค์เบื้องหลัง';

  @override
  String get deskSetNodeBackgroundHint =>
      'เมื่อปิดหน้าต่าง โหนดยังซิงค์ต่อ และแอปจะอยู่ในถาดระบบ';

  @override
  String get deskSetPhraseNotCopied => 'ไม่ได้คัดลอก';

  @override
  String get deskSetPhraseClipboardRefused => 'คลิปบอร์ดไม่รับข้อความ';

  @override
  String get deskSetPhraseCopied => 'คัดลอกวลีแล้ว';

  @override
  String get deskSetPhraseCleared => 'คลิปบอร์ดจะถูกล้างใน 60 วินาที';

  @override
  String get deskSetPhraseEnterPassword => 'ใส่รหัสผ่าน';

  @override
  String get deskSetPhraseWrongPassword => 'รหัสผ่านไม่ถูกต้อง';

  @override
  String get deskSetPhraseIntro =>
      'จดคำเหล่านี้ลงกระดาษตามลำดับ เป็นทางเดียวที่จะกู้คืนกระเป๋าเงินนี้';

  @override
  String get deskSetPhrasePanel => 'ใส่รหัสผ่านเพื่อแสดงคำ';

  @override
  String get deskSetPhraseShowWords => 'แสดงวลีกู้คืน';

  @override
  String deskSetPhraseWordsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'วลีกู้คืน $count คำ',
    );
    return '$_temp0';
  }

  @override
  String get deskSetPhraseShowQr => 'แสดงโค้ด QR';

  @override
  String get deskSetPhraseHideWords => 'ซ่อนวลีกู้คืน';

  @override
  String deskSetPhraseHidesIn(int seconds) {
    return 'ซ่อนใน $seconds วินาที';
  }

  @override
  String get deskSetPhraseBackUp => 'สำรองวลี';

  @override
  String get deskSetPhraseBackUpText =>
      'ใครมีคำเหล่านี้ก็เอาเหรียญไปได้ ตรวจดูว่าไม่มีใครเห็นหน้าจอ';

  @override
  String get deskSetPrivTor => 'Tor';

  @override
  String deskSetPrivUseStatus(String site) {
    return 'ใช้ $site';
  }

  @override
  String get deskSetPrivUseStatusHint =>
      'แสดงว่าโหนดและเซิร์ฟเวอร์ Epicbox ใดออนไลน์อยู่ จากรายการสาธารณะบน status.btlabs.uk';

  @override
  String deskSetRecvMethodOnFailed(String method) {
    return 'ไม่ได้เปิด $method';
  }

  @override
  String deskSetRecvMethodOffFailed(String method) {
    return 'ไม่ได้ปิด $method';
  }

  @override
  String get deskSetRecvServerNotChanged => 'ไม่ได้เปลี่ยนเซิร์ฟเวอร์';

  @override
  String get deskSetRecvReceiving => 'การรับ';

  @override
  String deskSetRecvSwitching(String method) {
    return 'กำลังสลับการรับผ่าน $method';
  }

  @override
  String deskSetRecvMethodReceiving(String method) {
    return 'รับผ่าน $method';
  }

  @override
  String get deskSetRecvNotSaved => 'ไม่ได้บันทึก';

  @override
  String get deskSetRecvAutostart => 'เริ่มพร้อมกระเป๋าเงิน';

  @override
  String get deskSetRecvAutostartHint => 'เปิดเมื่อปลดล็อก';

  @override
  String deskSetRecvMethodAutostart(String method) {
    return '$method: เริ่มพร้อมกระเป๋าเงิน';
  }

  @override
  String get deskSetRecvEpicboxText =>
      'เซิร์ฟเวอร์ Epicbox เก็บการชำระเงินไว้จนกว่ากระเป๋าเงินจะเปิด';

  @override
  String get deskSetRecvEpicboxServer => 'เซิร์ฟเวอร์ Epicbox แบบเดิม';

  @override
  String get deskSetRecvEpicboxServerHint =>
      'เซิร์ฟเวอร์ที่ใช้อยู่เป็นส่วนหนึ่งของที่อยู่ Epicbox แบบเดิมของคุณ มีเพียงคุณเท่านั้นที่เปลี่ยนได้';

  @override
  String get deskSetRecvSwitchingServer => 'กำลังสลับเซิร์ฟเวอร์ Epicbox…';

  @override
  String deskSetRecvListNote(String site) {
    return 'สถานะจาก $site';
  }

  @override
  String get deskSetRecvHttpText =>
      'โดยตรงจากกระเป๋าเงินอื่น ผ่านที่อยู่เว็บของคอมพิวเตอร์เครื่องนี้ ขณะที่กระเป๋าเงินนี้เปิดอยู่';

  @override
  String get deskSetRecvHttpOffTitle => 'ปิดอยู่ขณะเปิด Tor';

  @override
  String get deskSetRecvHttpOffText =>
      'การชำระเงินที่มาโดยตรงจากกระเป๋าเงินอื่นจะเข้าทางที่อยู่ ลิงก์ · Tor แทน';

  @override
  String get deskSetHttpNotChanged => 'ไม่ได้เปลี่ยน';

  @override
  String get deskSetHttpPortError => 'พอร์ตต้องอยู่ระหว่าง 1024 ถึง 65535';

  @override
  String get deskSetHttpGuideHelp => 'รับจากอินเทอร์เน็ต: ทำงานอย่างไร';

  @override
  String get deskSetHttpPort => 'พอร์ต';

  @override
  String deskSetHttpPortHint(String port) {
    return '1024 ถึง 65535 ค่าเริ่มต้น $port';
  }

  @override
  String get deskSetHttpPortLabel => 'พอร์ต HTTP';

  @override
  String get deskSetHttpGuideTitle => 'รับจากอินเทอร์เน็ต';

  @override
  String get deskSetHttpGuideNowPublic => 'ตอนนี้: จากอินเทอร์เน็ต';

  @override
  String get deskSetHttpGuideNowLocal =>
      'ตอนนี้: ในเครื่องเท่านั้น เฉพาะโปรแกรมบนคอมพิวเตอร์เครื่องนี้ที่เข้าถึงที่อยู่ HTTP ได้';

  @override
  String get deskSetHttpStep1 => 'รอรับบนทุกอินเทอร์เฟซ';

  @override
  String deskSetHttpStep1Text(String port) {
    return 'กระเป๋าเงินจะตอบที่ 0.0.0.0 พอร์ต $port อุปกรณ์อื่นจึงส่งมาได้';
  }

  @override
  String get deskSetHttpStep2 => 'ส่งต่อพอร์ต';

  @override
  String deskSetHttpStep2Text(String port) {
    return 'ในหน้าตั้งค่าเราเตอร์ (มักเป็น 192.168.1.1) หาการส่งต่อพอร์ต (Port forwarding) แล้วส่งต่อ TCP $port มายังคอมพิวเตอร์เครื่องนี้';
  }

  @override
  String get deskSetHttpStep3 => 'แชร์ที่อยู่สาธารณะ';

  @override
  String deskSetHttpStep3Text(String port) {
    return 'ผู้ส่งใช้ http://<IP สาธารณะ>:$port โดย IP สาธารณะอาจเปลี่ยนได้';
  }

  @override
  String get deskSetHttpNoRouter => 'ไม่ได้ตั้งค่าเราเตอร์?';

  @override
  String get deskSetHttpNoRouterText =>
      'Tor ใช้ได้จากทุกที่โดยไม่ต้องส่งต่อพอร์ต';

  @override
  String get deskSetHttpTurnOnTor => 'เปิด Tor';

  @override
  String get deskSetHttpExposed =>
      'เปิดให้เข้าถึงเฉพาะ API ฝั่งรับ ส่วน HTTP ธรรมดาไม่เข้ารหัส';

  @override
  String get deskSetHttpBackLocal => 'กลับเป็นในเครื่องเท่านั้น';

  @override
  String get deskSetReportNotSent => 'ส่งรายงานไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get deskSetReportSaveDialog => 'บันทึกรายงาน';

  @override
  String get deskSetReportSaved =>
      'บันทึกแล้ว ลบข้อมูลลับออกแล้ว แต่ไม่ได้เข้ารหัส';

  @override
  String get deskSetReportNotSaved => 'บันทึกไฟล์ไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get deskSetReportText => 'ข้อความรายงาน';

  @override
  String deskSetReportAppLog(String size) {
    return 'บันทึกของแอป ($size ล่าสุด)';
  }

  @override
  String get deskSetReportSent => 'ส่งรายงานแล้ว';

  @override
  String get deskSetReportArrived => 'รายงานถึงแล้ว';

  @override
  String deskSetReportArrivedRef(String id) {
    return 'รายงานถึงแล้ว เลขอ้างอิงคือ $id';
  }

  @override
  String get deskSetReportDescribe => 'อธิบายสิ่งที่เกิดขึ้น';

  @override
  String get deskSetReportTitle => 'รายงานปัญหา';

  @override
  String get deskSetReportDesc =>
      'เข้ารหัสให้อ่านได้เฉพาะนักพัฒนา บันทึกเป็นไฟล์ จะเก็บสำเนาที่ไม่เข้ารหัส';

  @override
  String get deskSetReportWhat => 'เกิดอะไรขึ้น';

  @override
  String get deskSetReportWhatHint =>
      'ทำอะไร คาดว่าจะเกิดอะไร และเกิดอะไรขึ้นแทน';

  @override
  String get deskSetReportAttach => 'แนบบันทึก';

  @override
  String get deskSetReportAttachHint =>
      'ส่วนล่าสุดของบันทึกแอป ไม่รวมวลีกู้คืน รหัสผ่าน และข้อมูลลับอื่น ๆ';

  @override
  String get deskSetReportSentWhat => 'สิ่งที่ส่ง';

  @override
  String get deskSetReportNotSentTitle => 'ไม่ได้ส่ง';

  @override
  String get deskSetReportOff => 'รุ่นนี้ปิดการส่งรายงาน';

  @override
  String get deskSetReportSaveToFile => 'บันทึกเป็นไฟล์';

  @override
  String get deskSetReportSend => 'ส่ง';

  @override
  String get deskSetRescanComplete => 'สแกนเสร็จแล้ว';

  @override
  String get deskSetRescanStoppedLine => 'หยุดสแกนแล้ว';

  @override
  String get deskSetRescanLog => 'บันทึกการตรวจยอด';

  @override
  String get deskSetRescanText =>
      'ตรวจสอบบล็อกเชนอีกครั้งเพื่อหาเหรียญของกระเป๋าเงินนี้ ใช้เมื่อยอดคงเหลือดูไม่ถูกต้อง';

  @override
  String get deskSetRescanDeleteUnconfirmed => 'ลบรายการที่ยังไม่ยืนยัน';

  @override
  String get deskSetRescanDeleteHint =>
      'ยกเลิกการชำระเงินที่เปิดอยู่ทั้งหมดและปลดล็อกเหรียญด้วย การชำระเงินที่ส่งเข้าเครือข่ายแล้วจะยกเลิกได้โดยย้ายเหรียญกลับมายังกระเป๋าเงินนี้ ซึ่งมีค่าธรรมเนียม';

  @override
  String get deskSetRescanScanning =>
      'กำลังสแกนบล็อกเชน ระหว่างนี้ยังใช้กระเป๋าเงินได้ ยอดคงเหลือจะอัปเดตเมื่อสแกนเสร็จ';

  @override
  String get deskSetRescanStopping => 'กำลังหยุด…';

  @override
  String deskSetRescanChecking(int percent) {
    return 'กำลังตรวจสอบ… $percent%';
  }

  @override
  String get deskSetRescanFailed => 'สแกนไม่สำเร็จ';

  @override
  String get deskSetRescanNoneFound => 'ไม่พบการชำระเงินที่ยังไม่ยืนยัน';

  @override
  String get deskSetRescanCancelled =>
      'ยกเลิกการชำระเงินที่ยังไม่ยืนยันและปลดล็อกเหรียญแล้ว';

  @override
  String get deskSetRescanNotRead => 'อ่านไม่ได้';

  @override
  String get deskSetRescanFinished => 'ตรวจยอดใหม่เสร็จแล้ว';

  @override
  String get deskSetRescanUpToDate => 'ยอดคงเหลือเป็นปัจจุบันแล้ว';

  @override
  String get deskSetRescanResumed =>
      'การสแกนทำต่อจากจุดที่หยุด ตัวเลขนับเฉพาะส่วนนั้น';

  @override
  String get deskSetRescanStoppedEarly =>
      'หยุดก่อนจบ อ่านยอดคงเหลือใหม่แล้ว เริ่มใหม่เพื่อทำต่อ';

  @override
  String get deskSetRescanNotDeleted =>
      'ไม่ได้ยกเลิกการชำระเงินที่ยังไม่ยืนยัน: จะทำเฉพาะเมื่อสแกนจนจบ';

  @override
  String get deskSetRescanBefore => 'ยอดคงเหลือก่อน';

  @override
  String get deskSetRescanAfter => 'ยอดคงเหลือหลัง';

  @override
  String get deskSetRescanFound => 'เอาต์พุตที่พบ';

  @override
  String get deskSetRescanRestored => 'กู้คืนแล้ว';

  @override
  String get deskSetRescanRevived => 'ปลดล็อกอีกครั้ง';

  @override
  String get deskSetRescanUnlocked => 'ปลดล็อกแล้ว';

  @override
  String get deskSetRescanDeleted => 'ลบแล้ว';

  @override
  String deskSetWalletsAddedBack(String name) {
    return 'เพิ่ม $name กลับแล้ว';
  }

  @override
  String get deskSetWalletsNotAddedBack => 'ไม่ได้เพิ่มกลับ';

  @override
  String get deskSetWalletsOpenNow => 'เปิดอยู่';

  @override
  String get deskSetWalletsFolderMissing => 'ไม่พบโฟลเดอร์';

  @override
  String deskSetWalletsShowFolder(String name) {
    return 'แสดง $name ในโฟลเดอร์';
  }

  @override
  String deskSetWalletsRemove(String name) {
    return 'นำ $name ออก…';
  }

  @override
  String get deskSetWalletsRemovedGroup => 'นำออกจากรายการแล้ว';

  @override
  String get deskSetWalletsAddBack => 'เพิ่มกลับ';

  @override
  String get deskSetWalletsAdd => 'เพิ่มกระเป๋าเงิน';

  @override
  String get deskSetWalletsCreate => 'สร้างกระเป๋าเงิน';

  @override
  String get deskSetWalletsCreateText => 'กระเป๋าเงินใหม่พร้อมวลีกู้คืนใหม่';

  @override
  String get deskSetWalletsImport => 'นำเข้ากระเป๋าเงิน';

  @override
  String get deskSetWalletsImportText =>
      'จาก Epic Wallet รุ่นเก่า หรือจากโฟลเดอร์';

  @override
  String get deskSetWalletsRestore => 'กู้คืนจากวลีกู้คืน';

  @override
  String get deskSetWalletsRestoreText => 'จากวลีกู้คืน';

  @override
  String get deskSetupConfirmPassword => 'ยืนยันรหัสผ่าน';

  @override
  String get deskSetupPasswordShort => 'อย่างน้อย 8 ตัวอักษร';

  @override
  String get deskSetupPasswordsDiffer => 'รหัสผ่านไม่ตรงกัน';

  @override
  String get deskSetupBack => 'ย้อนกลับ';

  @override
  String get deskSetupNewWalletAdded => 'เพิ่มกระเป๋าเงินใหม่แล้ว';

  @override
  String get deskSetupCapsLock => 'Caps Lock เปิดอยู่';

  @override
  String deskSetupStepSem(int number, int total, String label) {
    return 'ขั้นตอน $number จาก $total: $label';
  }

  @override
  String get deskSetupTryAgain => 'ลองอีกครั้ง';

  @override
  String get deskSetupNotSaved => 'ไม่ได้บันทึก';

  @override
  String get deskSetupStepPrefs => 'การตั้งค่าแอป';

  @override
  String get deskSetupStepNode => 'โหนด';

  @override
  String get deskSetupStepEpicbox => 'Epicbox';

  @override
  String get deskSetupAgain =>
      'กำลังตั้งค่าใหม่ ไม่มีอะไรเปลี่ยนจนกว่าจะกด บันทึก ในขั้นตอนสุดท้าย';

  @override
  String get deskSetupNodeTitle => 'เลือกโหนด';

  @override
  String get deskSetupNodeLead =>
      'กระเป๋าเงินอ่านบล็อกเชนและส่งธุรกรรมผ่านโหนด Epic';

  @override
  String get deskSetupLocalTitle => 'โหนดในเครื่อง';

  @override
  String get deskSetupLocalLead =>
      'การรันโหนดที่นี่หมายถึงอะไร และจะใช้โหนดไหน';

  @override
  String get deskSetupEpicboxTitle => 'Epicbox';

  @override
  String get deskSetupSideTitle => 'ตั้งค่า';

  @override
  String get deskSetupBackToWallet => 'กลับไปที่กระเป๋าเงิน';

  @override
  String get deskSetupSave => 'บันทึกการตั้งค่า';

  @override
  String get deskSetupNodeServer => 'เซิร์ฟเวอร์โหนด';

  @override
  String get deskSetupCheckingNodes => 'กำลังตรวจสอบโหนด…';

  @override
  String get deskSetupPickNode => 'เลือกโหนด';

  @override
  String get deskSetupRemoteNode => 'โหนดระยะไกล';

  @override
  String get deskSetupRemoteNodeText => 'โหนดสาธารณะใดก็ได้ ใช้ได้ทันที';

  @override
  String get deskSetupLocalNodeText =>
      'ทำงานบนคอมพิวเตอร์เครื่องนี้: เป็นส่วนตัว แต่ต้องใช้พื้นที่ดิสก์และการซิงค์ครั้งแรก';

  @override
  String get deskSetupEpicboxText =>
      'เซิร์ฟเวอร์ Epicbox เก็บการชำระเงินไว้จนกว่ากระเป๋าเงินจะเปิด';

  @override
  String get deskSetupEpicboxServer => 'เซิร์ฟเวอร์ Epicbox แบบเดิม';

  @override
  String deskSetupSaveStartsFallback(String node) {
    return 'บันทึก จะเริ่มโหนด และใช้ $node แทนจนกว่าจะซิงค์เสร็จ';
  }

  @override
  String get deskSetupSaveStarts =>
      'บันทึก จะเริ่มโหนด การซิงค์ครั้งแรกใช้เวลาหลายชั่วโมง ระหว่างนั้นกระเป๋าเงินจะเปิดใช้ได้';

  @override
  String get deskSetAboutLicencesLead =>
      'ซอฟต์แวร์โอเพนซอร์สในกระเป๋าเงินนี้ แต่ละรายการมีสัญญาอนุญาตของตัวเอง';

  @override
  String get deskSetAboutLicenceApp => 'BT Wallet โดย BT Labs: Apache-2.0';

  @override
  String get deskSetAboutBrowserNotOpened => 'เปิดเบราว์เซอร์ไม่ได้';

  @override
  String get deskSetAboutOpen => 'เปิด';

  @override
  String deskSetAboutVersion(String version) {
    return 'เวอร์ชัน $version';
  }

  @override
  String deskSetAboutNode(String version) {
    return 'โหนด $version';
  }

  @override
  String get deskSetAboutLicences => 'สัญญาอนุญาต';

  @override
  String get deskSetAboutSource => 'ซอร์สโค้ด';

  @override
  String get deskSetAboutView => 'ดู';

  @override
  String deskSetAboutChecked(String ago) {
    return 'ตรวจสอบเมื่อ $ago';
  }

  @override
  String deskSetAboutLatest(String version) {
    return '$version เป็นเวอร์ชันล่าสุด';
  }

  @override
  String deskSetAboutAvailable(String version) {
    return 'มีอัปเดต: $version';
  }

  @override
  String get deskSetAboutCouldNotCheck => 'ตรวจสอบไม่ได้';

  @override
  String get deskSetAboutUpdates => 'อัปเดต';

  @override
  String get deskSetAboutCheckNow => 'ตรวจสอบ';

  @override
  String get deskSetAboutAgoNow => 'สักครู่นี้';

  @override
  String deskSetAboutAgoMin(int count) {
    return '$count นาทีที่แล้ว';
  }

  @override
  String deskSetAboutAgoHours(int count) {
    return '$count ชั่วโมงที่แล้ว';
  }

  @override
  String deskSetAboutAgoDays(int count) {
    return '$count วันที่แล้ว';
  }

  @override
  String get deskSetAboutCopyLink => 'คัดลอกลิงก์';

  @override
  String get deskSetAppearTheme => 'ธีม';

  @override
  String get deskSetAppearThemeHint => 'ระบบ จะใช้ตามการตั้งค่าของคอมพิวเตอร์';

  @override
  String get deskSetAppearSystem => 'ระบบ';

  @override
  String get deskSetAppearDark => 'มืด';

  @override
  String get deskSetAppearLight => 'สว่าง';

  @override
  String get deskSetAppearScale => 'ขนาดอินเทอร์เฟซ';

  @override
  String get deskSetAppearScaleHint =>
      'ข้อความและตัวควบคุม ใหญ่ขึ้นหรือเล็กลง มีผลทันที';

  @override
  String get deskSetAppearLanguage => 'ภาษา';

  @override
  String get deskSetAppearLanguageHint => 'มีผลทันที';

  @override
  String get deskSetAppearHideHint => 'แสดงจุดแทนยอดคงเหลือและจำนวน';

  @override
  String deskSetHelpNoMatchText(String query) {
    return 'ไม่มีหัวข้อที่ตรงกับ “$query” ลองคำอื่น';
  }

  @override
  String deskSetHelpFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'พบ $count หัวข้อ',
    );
    return '$_temp0';
  }

  @override
  String get deskSetHelpNoMatch => 'ไม่มีหัวข้อที่ตรงกัน';

  @override
  String get deskSetHelpReportText =>
      'อธิบายสิ่งที่ผิดพลาด แนบบันทึกของแอปที่ลบข้อมูลลับแล้วไปด้วยได้ โดยเข้ารหัสให้อ่านได้เฉพาะนักพัฒนา';

  @override
  String get deskSetHelpShowLess => 'ย่อ';

  @override
  String get deskSetHelpReadMore => 'อ่านต่อ';

  @override
  String get deskSetHelpEb1 =>
      'กระเป๋าเงินผู้ส่งส่งการชำระเงินให้ Epicbox และล็อกเอาต์พุต';

  @override
  String get deskSetHelpEb2 =>
      'Epicbox ส่งต่อเมื่อกระเป๋าเงินผู้รับออนไลน์ กระเป๋าเงินนั้นเพิ่มส่วนของตัวเองและลงนาม';

  @override
  String get deskSetHelpEb3 => 'กระเป๋าเงินผู้รับส่งกลับไปที่ Epicbox';

  @override
  String get deskSetHelpEb4 => 'Epicbox ส่งกลับไปยังกระเป๋าเงินผู้ส่ง';

  @override
  String get deskSetHelpSigns =>
      'กระเป๋าเงินผู้ส่งลงนามด้วย ทำธุรกรรมให้เสร็จ และส่งเข้าเครือข่าย';

  @override
  String deskSetHelpFinal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'เครือข่ายใส่ธุรกรรมลงในบล็อก หลังยืนยันครบ $count ครั้งถือเป็นที่สิ้นสุด',
    );
    return '$_temp0';
  }

  @override
  String get deskSetHelpFile1 =>
      'กระเป๋าเงินผู้ส่งบันทึกไฟล์ชำระเงินและล็อกเอาต์พุต ไฟล์ไปถึงผู้รับด้วยวิธีใดก็ได้';

  @override
  String get deskSetHelpFile2 =>
      'กระเป๋าเงินของผู้รับเปิดไฟล์ เพิ่มส่วนของตัวเอง ลงนาม และบันทึกไฟล์ตอบกลับ';

  @override
  String get deskSetHelpFile3 => 'ไฟล์ตอบกลับกลับมาถึงผู้ส่ง';

  @override
  String get deskSetHelpFile4 => 'ผู้ส่งเปิดไฟล์ตอบกลับที่ ทำให้เสร็จ';

  @override
  String get deskSetHelpSender => 'ผู้ส่ง';

  @override
  String get deskSetHelpFile => 'โอนไฟล์';

  @override
  String get deskSetHelpRecipient => 'ผู้รับ';

  @override
  String get deskSetHelpNetwork => 'เครือข่าย';

  @override
  String get deskSetHelpTravels => 'ธุรกรรมเดินทางอย่างไร';

  @override
  String get deskSetHelpOverEpicbox => 'ผ่าน Epicbox';

  @override
  String get deskSetHelpWithFile => 'ด้วยไฟล์';

  @override
  String deskSetHelpStep(int number, int total) {
    return 'ขั้นตอน $number จาก $total';
  }

  @override
  String get deskSetHelpSearch => 'ค้นหาความช่วยเหลือ';

  @override
  String get deskSetHelpSearchKeys =>
      'กด / เพื่อค้นหา กด Esc เพื่อล้างการค้นหา';

  @override
  String get deskSetHelpSearchHint => 'เช่น ไฟล์ การยืนยัน วลีกู้คืน';

  @override
  String get deskSetHelpClear => 'ล้างการค้นหา';

  @override
  String get deskSetHelpTourAgain => 'แสดงทัวร์อีกครั้ง';

  @override
  String deskSetHelpTopics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count หัวข้อ',
    );
    return '$_temp0';
  }

  @override
  String get deskErrSecretProtect =>
      'Windows ป้องกันข้อมูลลับของกระเป๋าเงินไม่ได้ (DPAPI ปฏิเสธ) จึงไม่ได้บันทึกสิ่งใด ลงชื่อเข้าใช้ Windows ที่คอมพิวเตอร์เครื่องนี้ด้วยบัญชีผู้ใช้ปกติ ไม่ใช่เซสชันระยะไกลหรือเซสชันบริการ แล้วลองอีกครั้ง';

  @override
  String get deskKeyringMissingTitle => 'ไม่พบพวงกุญแจ';

  @override
  String get deskKeyringMissingText =>
      'BT Wallet เก็บการตั้งค่าและรหัสผ่านที่ปิดผนึกของกระเป๋าเงินไว้ในพวงกุญแจของระบบ แต่ไม่มีพวงกุญแจใดตอบสนอง ติดตั้งหรือเริ่มพวงกุญแจ (GNOME Keyring หรือ KWallet) หรือใช้เซสชันเดสก์ท็อปที่มีพวงกุญแจทำงานอยู่ แล้วเลือก ลองอีกครั้ง';

  @override
  String get deskKeyringLockedTitle => 'พวงกุญแจถูกล็อก';

  @override
  String get deskKeyringLockedText =>
      'BT Wallet เก็บการตั้งค่าและรหัสผ่านที่ปิดผนึกของกระเป๋าเงินไว้ในพวงกุญแจของระบบ ซึ่งถูกล็อกอยู่ เลือก ปลดล็อกตอนนี้ เพื่อให้ระบบถามรหัสผ่านของพวงกุญแจ หรือปลดล็อกด้วยวิธีอื่นแล้วเลือก ลองอีกครั้ง';

  @override
  String get deskKeyringUnlockNow => 'ปลดล็อกตอนนี้';

  @override
  String get txStatusNotDelivered => 'ส่งไม่ถึง';

  @override
  String get txDetailsNotDeliveredBody =>
      'การชำระเงินนี้ยังไปไม่ถึงเซิร์ฟเวอร์ Epicbox ผู้รับจึงยังไม่ได้รับ เหรียญจะถูกล็อกไว้จนกว่าจะส่งอีกครั้งหรือยกเลิก';

  @override
  String get txDetailsSendAgainDone =>
      'ส่งอีกครั้งแล้ว การชำระเงินจะสำเร็จเมื่อกระเป๋าเงินของผู้รับออนไลน์';

  @override
  String get deskTxThisWallet => 'กระเป๋าเงินนี้';

  @override
  String get deskErrOldLinks =>
      'โฟลเดอร์ของกระเป๋าเงินนี้มีลิงก์อยู่ จึงไม่นำเข้า กู้คืนจากวลีกู้คืนแทน';

  @override
  String get deskErrOldIncomplete =>
      'อ่านโฟลเดอร์ของกระเป๋าเงินนี้ได้ไม่ครบ จึงไม่นำเข้า กู้คืนจากวลีกู้คืนแทน';

  @override
  String get deskErrOldSeedTooLarge =>
      'ไฟล์ wallet.seed ใหญ่เกินกว่าจะเป็น seed ของกระเป๋าเงิน';

  @override
  String get deskErrSendUnbuildable =>
      'สร้างธุรกรรมนี้จากเหรียญที่มีอยู่ไม่ได้';

  @override
  String get deskErrNothingToConsolidate =>
      'ไม่มีอะไรให้รวม: มีเอาต์พุตที่ใช้ได้น้อยกว่าสองรายการ';

  @override
  String deskSetReportFileNone(String name) {
    return '$name (ไม่ได้แนบ)';
  }

  @override
  String deskSetReportFileAll(String name, String size) {
    return '$name (ทั้งไฟล์ $size)';
  }

  @override
  String deskSetReportFilePart(String name, String part, String size) {
    return '$name ($part ล่าสุดจาก $size)';
  }

  @override
  String get deskErrTxNotFound => 'ไม่พบธุรกรรม';

  @override
  String get deskTxNowUndelivered =>
      'ส่งไม่ถึง การชำระเงินไปไม่ถึงเซิร์ฟเวอร์ Epicbox ผู้รับจึงยังไม่ได้รับ ส่งอีกครั้ง หรือยกเลิกเพื่อปลดล็อกเหรียญ';

  @override
  String get deskTxStatusUndelivered => 'ส่งไม่ถึง';

  @override
  String get deskTxSendAgain => 'ส่งอีกครั้ง';

  @override
  String get deskTxNotSent => 'ไม่ได้ส่ง';

  @override
  String get deskTxSentAgain => 'ส่งอีกครั้งแล้ว';

  @override
  String get deskTxSentAgainText => 'จะสำเร็จเมื่อกระเป๋าเงินของผู้รับออนไลน์';

  @override
  String get deskSendFeeChangedTitle => 'ค่าธรรมเนียมเปลี่ยนไป';

  @override
  String deskSendFeeChangedText(String fee, String was) {
    return 'เอาต์พุตของกระเป๋าเงินเปลี่ยนไป ค่าธรรมเนียมจึงเป็น $fee EPIC แทน $was EPIC ตรวจสอบแล้วส่งอีกครั้ง';
  }

  @override
  String deskSendMessageCount(int used, int max) {
    return '$used / $max';
  }

  @override
  String get deskSendMessageTooLongPlain => 'ข้อความยาวเกินไป ย่อให้สั้นลง';

  @override
  String get deskSetPhraseCopyTitle => 'คัดลอกวลีกู้คืนไหม?';

  @override
  String get deskSetPhraseCopyText =>
      'ใครมีคำเหล่านี้ก็เอาเหรียญไปได้ เก็บสำเนาไว้ในที่ปลอดภัย';

  @override
  String get deskOutAdvanced => 'จัดการเอาต์พุต';

  @override
  String get deskOutStrategyHint =>
      'การชำระเงินจะใช้เอาต์พุตใด เล็กสุด ใช้เอาต์พุตที่เล็กที่สุดที่ครอบคลุมจำนวน ทั้งหมด ใช้ทุกเอาต์พุตและคืนเป็นเอาต์พุตเดียว';

  @override
  String get txStatusNotPosted => 'ไม่อยู่ในเครือข่าย';

  @override
  String get txStatusStalled => 'ค้างอยู่';

  @override
  String get txDetailsStalledBody =>
      'ผู้รับยังไม่ได้ส่งการชำระเงินนี้เข้าเครือข่าย';

  @override
  String get txDetailsNotDeliveredDirectBody =>
      'การชำระเงินนี้ไปไม่ถึงกระเป๋าเงินของผู้รับ เหรียญจะถูกล็อกไว้จนกว่าจะส่งอีกครั้งหรือยกเลิก';

  @override
  String invoiceDetailsStalled(String service) {
    return '$service ยังไม่ได้ส่งการชำระเงินเข้าเครือข่าย';
  }

  @override
  String get deskTxStatusNotPosted => 'ไม่อยู่ในเครือข่าย';

  @override
  String get deskTxNowNotPosted =>
      'ไม่อยู่ในเครือข่าย โหนดไม่รับการชำระเงินนี้ ส่งเข้าเครือข่ายอีกครั้ง การชำระเงินนี้ผ่านซ้ำสองครั้งไม่ได้';

  @override
  String get deskTxBroadcastAgain => 'ส่งเข้าเครือข่ายอีกครั้ง';

  @override
  String get deskTxBroadcastDone => 'ส่งเข้าเครือข่ายแล้ว';

  @override
  String deskTxNowUndeliveredDirect(String method) {
    return 'ส่งไม่ถึง กระเป๋าเงินของผู้รับไม่รับการชำระเงิน ($method) ส่งอีกครั้ง หรือยกเลิกเพื่อปลดล็อกเหรียญ';
  }

  @override
  String get deskInvPayStalled => 'ค้างอยู่';

  @override
  String deskInvPayerStalledTitle(String service) {
    return 'การชำระเงินให้ $service ค้างอยู่';
  }

  @override
  String get deskInvPayerStalledText =>
      'ส่งไม่ถึง: การชำระเงินยังไม่เข้าเครือข่าย และเหรียญยังถูกล็อกอยู่ ส่งอีกครั้ง จะส่งซ้ำโดยไม่ต้องอนุมัติอีก';

  @override
  String get deskTxLabelAdd => 'เพิ่มป้ายกำกับ';

  @override
  String get deskTxLabelEdit => 'แก้ไขป้ายกำกับ';

  @override
  String get deskTxLabelHint => 'เพิ่มป้ายกำกับ';

  @override
  String get deskTxLabelField => 'ป้ายกำกับ';

  @override
  String get deskTxLabelAdded => 'เพิ่มป้ายกำกับแล้ว';

  @override
  String get deskTxLabelSaved => 'บันทึกป้ายกำกับแล้ว';

  @override
  String get deskTxLabelRemoved => 'ลบป้ายกำกับแล้ว';

  @override
  String get deskTxLabelNotSaved => 'ไม่ได้บันทึกป้ายกำกับ';

  @override
  String get deskTxDetailsAdd => 'เพิ่มรายละเอียด';

  @override
  String get deskTxDetailsEdit => 'แก้ไข';

  @override
  String get deskTxDetailsTitleAdd => 'เพิ่มรายละเอียด';

  @override
  String get deskTxDetailsTitleEdit => 'แก้ไขรายละเอียด';

  @override
  String get deskTxDetailsTip => 'ใช้ได้เฉพาะการชำระเงินที่พบจากการตรวจยอดใหม่';

  @override
  String get deskTxDetailsFrom => 'จาก';

  @override
  String get deskTxDetailsFromTip =>
      'ผู้จ่าย ไว้เป็นบันทึกเท่านั้น ยังไม่ได้ตรวจสอบ';

  @override
  String get deskTxDetailsFromHint => 'ที่อยู่ของผู้ส่ง';

  @override
  String get deskTxDetailsFromBad => 'ใช้ที่อยู่ Epicbox, http(s) หรือ .onion';

  @override
  String get deskTxDetailsNote => 'โน้ตส่วนตัว';

  @override
  String get deskTxDetailsAdded => 'เพิ่มรายละเอียดแล้ว';

  @override
  String get deskTxDetailsSaved => 'บันทึกรายละเอียดแล้ว';

  @override
  String get deskTxDetailsRemoved => 'ลบรายละเอียดแล้ว';

  @override
  String get deskTxDetailsNotSaved => 'ไม่ได้บันทึกรายละเอียด';

  @override
  String get deskTxManualTag => 'คุณเพิ่มเอง';

  @override
  String deskTxManualTip(String date) {
    return 'คุณเพิ่มเมื่อ $date ไม่ได้มาจากบล็อกเชน';
  }

  @override
  String get deskTxManualTipNoDate => 'คุณเพิ่มเอง ไม่ได้มาจากบล็อกเชน';

  @override
  String deskTxManualTipFrom(String date) {
    return 'คุณเพิ่มเมื่อ $date ไม่ได้มาจากบล็อกเชน ยังไม่ได้ตรวจสอบ';
  }

  @override
  String get deskTxManualTipFromNoDate =>
      'คุณเพิ่มเอง ไม่ได้มาจากบล็อกเชน ยังไม่ได้ตรวจสอบ';

  @override
  String get deskHistConflictTitle => 'รายละเอียดไม่ตรงกัน';

  @override
  String deskHistConflictLead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'ไฟล์มีรายละเอียดต่างออกไปสำหรับการชำระเงิน $n รายการ รายละเอียดปัจจุบันจะคงไว้ เลือกของไฟล์เพื่อแทนที่',
    );
    return '$_temp0';
  }

  @override
  String get deskHistConflictMine => 'ปัจจุบัน';

  @override
  String get deskHistConflictBackup => 'ไฟล์';

  @override
  String get deskHistConflictKeepAll => 'เก็บค่าปัจจุบันทั้งหมด';

  @override
  String get deskHistConflictImport => 'นำเข้า';

  @override
  String get deskHistConflictEmpty => 'ว่าง';

  @override
  String deskHistImportedReplaced(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'แทนที่รายละเอียด $n รายการ ที่เหลือคงไว้',
    );
    return '$_temp0';
  }

  @override
  String relayNoAnswer(String relay) {
    return '$relay ไม่ตอบสนอง';
  }

  @override
  String txDetailsNotDeliveredRelayBody(String relay) {
    return '$relay ไม่ตอบสนอง ผู้รับจึงยังไม่ได้รับการชำระเงินนี้ เหรียญจะถูกล็อกไว้จนกว่าจะส่งอีกครั้งหรือยกเลิก';
  }

  @override
  String deskErrNotDeliveredRelay(String relay) {
    return 'ส่งไม่ถึง: $relay ไม่ตอบสนอง การชำระเงินรออยู่ในประวัติ ยกเลิกที่นั่นเพื่อปลดล็อกเหรียญ';
  }

  @override
  String deskErrRelayNoAnswer(String relay) {
    return '$relay ไม่ตอบสนอง';
  }

  @override
  String deskTxNowUndeliveredRelay(String relay) {
    return 'ส่งไม่ถึง: เซิร์ฟเวอร์ Epicbox $relay ไม่ตอบสนอง ส่งอีกครั้ง หรือยกเลิกเพื่อปลดล็อกเหรียญ';
  }

  @override
  String get deskInvNoticeReceiveSuperseded =>
      'อุปกรณ์อีกเครื่องที่ใช้กระเป๋าเงินนี้ได้รับการชำระเงินที่อุปกรณ์นี้กำลังรับอยู่ด้วยแล้ว ใช้ ตรวจยอดใหม่ เพื่อดูที่นี่';

  @override
  String deskHistConflictLeadOldWallet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'ประวัติของกระเป๋าเงินเก่ามีรายละเอียดต่างออกไปสำหรับการชำระเงิน $n รายการ รายละเอียดปัจจุบันจะคงไว้ เลือกของกระเป๋าเงินเก่าเพื่อแทนที่',
    );
    return '$_temp0';
  }

  @override
  String get deskHistConflictOldWallet => 'กระเป๋าเงินเก่า';

  @override
  String get deskHistConflictApply => 'ใช้';

  @override
  String get deskUpdAvailable => 'มีอัปเดต';

  @override
  String deskUpdDownload(String version) {
    return 'ดาวน์โหลด $version';
  }

  @override
  String get deskUpdOpensPage => 'เปิดหน้าดาวน์โหลด';

  @override
  String deskUpdDownloading(String percent) {
    return 'กำลังดาวน์โหลด $percent%';
  }

  @override
  String get deskUpdRestart => 'รีสตาร์ทเพื่ออัปเดต';

  @override
  String deskUpdReady(String version) {
    return '$version พร้อมแล้ว';
  }

  @override
  String get deskUpdRestartHint => 'แอปจะปิด ติดตั้งอัปเดต แล้วเปิดอีกครั้ง';

  @override
  String get deskUpdFailed => 'ดาวน์โหลดอัปเดตไม่ได้';

  @override
  String get deskUpdTryAgain => 'ลองอีกครั้ง';

  @override
  String get deskUpdInstallFailed => 'ติดตั้งอัปเดตไม่ได้';

  @override
  String get deskUpdOpenPage => 'เปิดหน้าดาวน์โหลด';

  @override
  String get deskUpdErrDamaged => 'ไฟล์ไม่ตรงกับข้อมูลอัปเดตที่ลงนามไว้';

  @override
  String get deskUpdErrStopped => 'การดาวน์โหลดหยุดลง';

  @override
  String get deskUpdErrInstall => 'แทนที่ด้วยเวอร์ชันใหม่ไม่ได้';

  @override
  String get deskUpdUnfinished => 'อัปเดตไม่เสร็จ ลองอีกครั้ง';

  @override
  String get advExperimental => 'ทดลอง';

  @override
  String get advTitle => 'ขั้นสูง';

  @override
  String get advIntro =>
      'แต่ละสวิตช์จะแสดงส่วนของกระเป๋าเงินเพิ่มอีกหนึ่งส่วน ในที่ที่ส่วนนั้นอยู่';

  @override
  String get advOutputs => 'เอาต์พุต';

  @override
  String get advOutputsHint =>
      'แสดงหน้า เอาต์พุต ใต้ กระเป๋าเงินนี้ และที่ หน้าแรก หน้านี้แสดงเหรียญที่ประกอบเป็นยอดคงเหลือ และแยกหรือรวมเหรียญได้ หากกำลังแยกหรือรวมอยู่ หน้านี้จะแสดงต่อไป';

  @override
  String get advTechnical => 'รายละเอียดทางเทคนิค';

  @override
  String get advTechnicalHint =>
      'แสดงแถวทางเทคนิคในรายละเอียดของการชำระเงิน ได้แก่ kernel, slate ID, commitment และความสูงบล็อก ในการตั้งค่า ใบแจ้งหนี้ จะแสดงว่าใบแจ้งหนี้ชำระได้นานเท่าใด';

  @override
  String get advSendOptions => 'ตัวเลือกการส่ง';

  @override
  String get advSendOptionsHint =>
      'แสดง วิธีเลือกสำหรับการส่ง แยกเงินทอน และ ส่งการชำระเงินเข้าเครือข่าย ใน การตั้งค่า › การชำระเงิน: การชำระเงินใช้เอาต์พุตใด แยกเงินทอนหรือไม่ และส่งเข้าเครือข่ายอย่างไร จะแสดงอยู่ตราบใดที่ตัวใดตัวหนึ่งไม่ใช่ค่าเริ่มต้น';

  @override
  String get advServerDetails => 'รายละเอียดเซิร์ฟเวอร์';

  @override
  String get advServerDetailsHint =>
      'แสดงโฮสต์ เวลาตอบสนอง เวอร์ชัน และความสูงบล็อกในรายการเซิร์ฟเวอร์และการ์ดสถานะ และแสดงที่อยู่ Epicbox ใน รับ';

  @override
  String get advRecheckHeight => 'ตรวจยอดใหม่จากบล็อกที่กำหนด';

  @override
  String get advRecheckHeightHint =>
      'ให้ ตรวจยอดใหม่ เริ่มจากความสูงบล็อกหรือวันที่แทนการเริ่มจากบล็อกแรก เร็วกว่า และเป็นวิธีเดียวที่ข้ามประวัติช่วงแรกได้ ตอนกู้คืนมีตัวเลือกนี้เสมอ';

  @override
  String get advModeStandard => 'การเชื่อมต่อทั้งหมด';

  @override
  String get advModeTorOnly => 'Tor เท่านั้น';

  @override
  String get advModeTorOnlyLine =>
      'ทุกการเชื่อมต่อผ่าน Tor จะไม่มีการเชื่อมต่อใดจนกว่า Tor จะพร้อม';

  @override
  String get advReset => 'ซ่อนทั้งหมดอีกครั้ง';

  @override
  String get advBuiltInNode => 'โหนดในเครื่อง';

  @override
  String get advLogs => 'บันทึก';

  @override
  String get deskSetFrameAdvanced => 'ขั้นสูง';

  @override
  String get deskSetAdvShows => 'แสดงเพิ่ม';

  @override
  String get deskSetAdvOutputs => 'เอาต์พุต';

  @override
  String get deskSetAdvOutputsHint =>
      'แสดงแท็บ เอาต์พุต แท็บนี้แสดงเหรียญที่ประกอบเป็นยอดคงเหลือ และแยกหรือรวมเหรียญได้ หากกำลังแยกหรือรวมอยู่ แท็บนี้จะแสดงต่อไป';

  @override
  String get deskSetAdvTechnical => 'รายละเอียดทางเทคนิค';

  @override
  String get deskSetAdvTechnicalHint =>
      'แสดงส่วน รายละเอียดทางเทคนิค ในทุกธุรกรรม ได้แก่ kernel, slate ID, commitment และความสูงบล็อก ถ้าไม่เปิด ลิงก์ เพิ่มเติม ที่ธุรกรรมจะแสดงให้ดูครั้งเดียว ใน ใบแจ้งหนี้ จะแสดงส่วน ขั้นสูง';

  @override
  String get deskSetAdvSendOptions => 'ตัวเลือกการส่ง';

  @override
  String get deskSetAdvSendOptionsHint =>
      'เพิ่มส่วนที่พับได้ใน ส่ง เพื่อเลือกสำหรับแต่ละการชำระเงินว่าจะใช้เอาต์พุตใด (เล็กสุด หรือ ทั้งหมด) และจะแยกเงินทอนหรือไม่ ค่าเริ่มต้นอยู่ที่ การตั้งค่า › ธุรกรรม';

  @override
  String get deskSetAdvServerDetails => 'รายละเอียดเซิร์ฟเวอร์';

  @override
  String get deskSetAdvServerDetailsHint =>
      'แสดงโฮสต์ เวลาตอบสนอง เวอร์ชัน และความสูงบล็อกในรายการโหนดและ Epicbox และในแถบสถานะ';

  @override
  String get deskSetAdvRecheck => 'ตรวจยอดใหม่จากบล็อกที่กำหนด';

  @override
  String get deskSetAdvRecheckHint =>
      'ให้ ตรวจยอดใหม่ ยกเลิกการชำระเงินที่ยังไม่ยืนยันด้วย ส่วนการกู้คืนเสนอบล็อกเริ่มต้นให้ทุกคน ไม่ว่าจะตั้งค่านี้อย่างไร';

  @override
  String get deskSetAdvBuiltInNode => 'โหนดในเครื่อง';

  @override
  String get deskSetAdvBuiltInNodeHint =>
      'ให้คอมพิวเตอร์เครื่องนี้รันโหนดของตัวเอง: คอมพิวเตอร์เครื่องนี้ ใต้ โหนด แผงซิงค์ และ เริ่มโหนด ในหน้าแรก บล็อกเชนต้องใช้พื้นที่ดิสก์หลายกิกะไบต์และต้องซิงค์ก่อน โหนดที่กำลังทำงานอยู่จะคงแถวเหล่านี้ไว้';

  @override
  String get deskSetAdvLogs => 'บันทึก';

  @override
  String get deskSetAdvLogsHint =>
      'แสดงกลุ่ม บันทึก ใต้ ไฟล์และบันทึก ได้แก่ เปิดโฟลเดอร์บันทึก และ ล้างบันทึก ส่วน รายงานปัญหา จะแนบไฟล์บันทึกไม่ว่าจะเปิดไว้หรือไม่';

  @override
  String get deskSetAdvNetwork => 'เครือข่าย';

  @override
  String get deskSetAdvModeTorOnlyText =>
      'ทุกการเชื่อมต่อผ่าน Tor จะไม่มีการเชื่อมต่อใดจนกว่า Tor จะพร้อม';

  @override
  String get deskSetAdvNotInBuild => 'ไม่มีในรุ่นนี้';

  @override
  String get deskSetAdvReset => 'ซ่อนทั้งหมดอีกครั้ง';

  @override
  String deskSetAdvOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'เปิดอยู่ $n สวิตช์',
    );
    return '$_temp0';
  }

  @override
  String get deskSetAcctAutoLockHint =>
      'ล็อกกระเป๋าเงินเมื่อไม่มีการกดแป้นหรือขยับเมาส์ตามเวลานี้ ถ้าเลือก ไม่ล็อก จะล็อกได้ด้วย ล็อกกระเป๋าเงิน เท่านั้น ทุกกระเป๋าเงิน';

  @override
  String restoreScanningFrom(String month) {
    return 'สแกนตั้งแต่ $month';
  }

  @override
  String get restoreScanningFromStart => 'สแกนตั้งแต่ต้น';

  @override
  String get restoreScanFromStart => 'สแกนตั้งแต่ต้น';

  @override
  String restoreScanningFromBlock(String height) {
    return 'สแกนตั้งแต่บล็อก $height';
  }

  @override
  String get scanStartChange => 'เปลี่ยนจุดเริ่มต้น';

  @override
  String get scanStartInfoTitle => 'จุดเริ่มสแกน';

  @override
  String get scanStartInfo =>
      'จะพบเฉพาะเหรียญตั้งแต่จุดนี้เป็นต้นไป เริ่มจากจุดที่เก่ากว่าจะพบเหรียญเก่ากว่าแต่ใช้เวลานานกว่า';

  @override
  String get scanStartTip =>
      'กระเป๋าเงินที่สร้างทีหลังจะสแกนได้เร็วขึ้นถ้าเริ่มจากเดือนที่สร้าง';

  @override
  String get slNodeField => 'ที่อยู่โหนด';

  @override
  String get slRelayField => 'เซิร์ฟเวอร์ Epicbox แบบเดิม';

  @override
  String get slRestoreHint =>
      'เลือกเซิร์ฟเวอร์ที่อยู่ท้ายที่อยู่เดิมของคุณเพื่อใช้ที่อยู่นั้นต่อไป';

  @override
  String backupServerLine(String server) {
    return 'เซิร์ฟเวอร์ Epicbox แบบเดิม: $server';
  }

  @override
  String get backupServerTitle => 'การตั้งค่าจากไฟล์นี้';

  @override
  String get slFieldHint => 'วางหรือพิมพ์เพื่อกรองหรือเพิ่ม';

  @override
  String slSwitchTitle(String host) {
    return 'สลับไปที่ $host ไหม?';
  }

  @override
  String get slSwitchBody => 'การสลับจะเปลี่ยนที่อยู่ Epicbox แบบเดิม';

  @override
  String get slSwitch => 'สลับ';

  @override
  String get slHelpAddable => 'ไม่อยู่ในรายการ';

  @override
  String slHelpMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'พบ $count รายการ',
      zero: 'ไม่พบรายการที่ตรงกัน',
    );
    return '$_temp0';
  }

  @override
  String get slClear => 'ล้าง';

  @override
  String slAddRow(String host) {
    return 'เพิ่ม $host';
  }

  @override
  String get slAddTestsNode => 'ทดสอบโหนดก่อน แล้วจึงเสนอให้สลับ';

  @override
  String get slAddTestsRelay => 'ทดสอบเซิร์ฟเวอร์ก่อน แล้วจึงเสนอให้สลับ';

  @override
  String slAdded(String host) {
    return 'เพิ่ม $host แล้ว';
  }

  @override
  String get slRemove => 'นำออก';

  @override
  String slRemoved(String host) {
    return 'นำ $host ออกแล้ว';
  }

  @override
  String get slUndo => 'เลิกทำ';

  @override
  String get slInUseSwitchFirst => 'ใช้อยู่ ต้องสลับก่อน';

  @override
  String get slRelayWarning => 'การสลับจะเปลี่ยนที่อยู่ Epicbox แบบเดิม';

  @override
  String get slNotAnAddress =>
      'ไม่ใช่ที่อยู่เซิร์ฟเวอร์ ใช้ โฮสต์ หรือ โฮสต์:พอร์ต';

  @override
  String get slRelayNoAnswer => 'เซิร์ฟเวอร์นี้ไม่ตอบสนอง ไม่ได้เพิ่มอะไร';

  @override
  String deskSlRemoveHost(String host) {
    return 'นำ $host ออก';
  }

  @override
  String get deskSlInUse => 'ใช้อยู่';

  @override
  String get deskSlNodeNoAnswer => 'โหนดนี้ไม่ตอบสนอง ไม่ได้เพิ่มอะไร';

  @override
  String get deskSlTorWait => 'Tor ยังไม่ได้เชื่อมต่อ ไม่ได้เพิ่มอะไร';

  @override
  String deskSlLatency(String ms) {
    return '$ms ms';
  }

  @override
  String get deskSlDefault => 'ค่าเริ่มต้น';

  @override
  String deskSlTesting(String host) {
    return 'กำลังทดสอบ $host…';
  }

  @override
  String get deskSlSetupEpicboxOn => 'ที่อยู่ Epicbox แบบเดิม';

  @override
  String get deskSlHelpChoose =>
      'เลือกหนึ่งรายการ หรือพิมพ์เพื่อกรองรายการหรือเพิ่มเซิร์ฟเวอร์';

  @override
  String get deskNetSendFileHint => 'โอนไฟล์ยังใช้ได้';

  @override
  String get deskNetRecvWaitTorText =>
      'การรับจะเริ่มเมื่อ Tor เชื่อมต่อ โอนไฟล์ยังใช้ได้';

  @override
  String get deskTourAdvancedTitle => 'ขั้นสูง';

  @override
  String get deskTxMore => 'เพิ่มเติม';

  @override
  String get deskTxLess => 'ย่อ';

  @override
  String get settingsSectionTransactions => 'ธุรกรรม';

  @override
  String get txMethodsHeader => 'วิธีชำระเงิน';

  @override
  String get txLinkTorNeedsTorNet =>
      'ต้องใช้ Tor เปิดได้ที่ เครือข่ายและความเป็นส่วนตัว';

  @override
  String get txLastMethodNotice => 'ต้องเปิดวิธีชำระเงินไว้อย่างน้อยหนึ่งวิธี';

  @override
  String get txDefaultsHeader => 'ค่าเริ่มต้นการส่ง';

  @override
  String get outputsDefaultsMoved =>
      'ค่าเริ่มต้นการส่งอยู่ที่ การตั้งค่า › การชำระเงิน';

  @override
  String get advNodeFailover => 'สลับโหนดอัตโนมัติ';

  @override
  String get advNodeFailoverHint =>
      'เมื่อโหนดที่ใช้อยู่ไม่ตอบสนอง กระเป๋าเงินจะใช้โหนดถัดไปที่ใช้งานได้ในรายการ ตลอดการใช้งานครั้งนี้';

  @override
  String get advBalanceHeader => 'ยอดคงเหลือ';

  @override
  String get advConfirmations => 'การยืนยัน';

  @override
  String advConfirmationsHint(int byDefault, int min, int max) {
    return 'จำนวนบล็อกที่การชำระเงินที่ได้รับต้องรอก่อนที่เอาต์พุตจะใช้ได้ ค่าเริ่มต้นคือ $byDefault ตั้งได้ตั้งแต่ $min ถึง $max';
  }

  @override
  String get advConfirmationsDefault => 'ค่าเริ่มต้น';

  @override
  String advConfirmationsReset(int count) {
    return 'รีเซ็ตเป็น $count';
  }

  @override
  String get advConfirmationsFewer => 'ลดการยืนยัน';

  @override
  String get advConfirmationsMore => 'เพิ่มการยืนยัน';

  @override
  String advConfirmationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'การยืนยัน $count ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get advConfirmationsLowNote =>
      'ยิ่งยืนยันน้อยยิ่งเร็ว แต่ปลอดภัยน้อยลง';

  @override
  String nodeFailoverInsteadOf(String host) {
    return 'แทน $host';
  }

  @override
  String get deskSetAdvNodeFailover => 'สลับโหนดอัตโนมัติ';

  @override
  String get deskSetAdvNodeFailoverHint =>
      'เมื่อโหนดที่ใช้อยู่ไม่ตอบสนองหรือตามหลัง กระเป๋าเงินจะใช้โหนดถัดไปที่ใช้งานได้ในรายการ ตลอดการใช้งานครั้งนี้';

  @override
  String deskNodeFailoverInsteadOf(String host) {
    return 'แทน $host';
  }

  @override
  String get netOfflineNoPeers =>
      'โหนดไม่ได้เชื่อมต่อกับโหนดอื่น การชำระเงินจะรอจนกว่าโหนดจะเชื่อมต่อใหม่';

  @override
  String get netOfflineNodeHint =>
      'ใช้โหนดเพื่ออ่านบล็อกเชนและส่งเข้าเครือข่าย เพื่อความเป็นส่วนตัวสูงสุด ให้ใช้โหนดในเครื่อง';

  @override
  String get netOfflineNodeLine => 'ใช้โหนด';

  @override
  String get netBlockEpicboxOff =>
      'ที่อยู่ Epicbox แบบเดิมปิดอยู่ในการตั้งค่าการชำระเงิน';

  @override
  String netBlockMethodOff(String method) {
    return '$method ปิดอยู่ในการตั้งค่าการชำระเงิน';
  }

  @override
  String get txEpicboxOffTitle => 'ปิดที่อยู่ Epicbox แบบเดิมไหม?';

  @override
  String txEpicboxOffPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'การชำระเงิน $count รายการที่ส่งไปยังที่อยู่ Epicbox แบบเดิมกำลังรอคำตอบ จะมาถึงเมื่อเปิดที่อยู่ Epicbox แบบเดิมอีกครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get txEpicboxOffAction => 'ปิด';

  @override
  String sendContactOnlyEpicbox(String name) {
    return '$name มีเฉพาะที่อยู่ Epicbox';
  }

  @override
  String sendContactOnlyMethod(String name, String method) {
    return '$name มีเฉพาะที่อยู่สำหรับ $method';
  }

  @override
  String get receiveEpicboxOffText =>
      'การชำระเงินจะรออยู่ที่เซิร์ฟเวอร์ Epicbox จนกว่าจะเปิดที่อยู่ Epicbox แบบเดิมอีกครั้ง';

  @override
  String get deskNetOfflineNoPeers =>
      'โหนดไม่ได้เชื่อมต่อกับเครือข่าย การชำระเงินจะรออยู่ที่โหนดจนกว่าจะเชื่อมต่อใหม่';

  @override
  String get deskOutDefaultsMoved =>
      'วิธีเลือก และ แยกเงินทอน สำหรับการส่งตั้งได้ที่ การตั้งค่า › ธุรกรรม';

  @override
  String get deskOutDefaultsOpen => 'เปิดหน้าธุรกรรม';

  @override
  String get deskSetFrameTransactions => 'ธุรกรรม';

  @override
  String get deskSetTxMethods => 'วิธีการ';

  @override
  String get deskSetTxEpicboxHint =>
      'รับและส่งไปยังที่อยู่ Epicbox แบบเดิม ผู้ติดต่อ อุปกรณ์ที่เชื่อมโยง ลิงก์ epic1 และการจับคู่ใช้กล่องข้อความ และยังทำงานได้เมื่อปิดตัวเลือกนี้';

  @override
  String deskSetTxDirectHint(String port) {
    return 'การชำระเงินจากกระเป๋าเงินถึงกระเป๋าเงินที่ที่อยู่เว็บ (http://host:$port) โดยไม่มีเซิร์ฟเวอร์คั่นกลาง กระเป๋าเงินทั้งสองต้องเปิดอยู่ ปิดขณะเปิด Tor เพิ่ม ลิงก์ · HTTP ใน ส่ง และเพิ่มที่อยู่ของวิธีนี้ใน รับ ทุกกระเป๋าเงิน';
  }

  @override
  String get deskSetTxFileHint =>
      'จ่ายและรับชำระโดยส่งมอบไฟล์ชำระเงิน ไม่ต้องใช้เครือข่าย เพิ่ม โอนไฟล์ ใน ส่ง และเพิ่มขั้นตอนเกี่ยวกับไฟล์ใน รับ ทุกกระเป๋าเงิน';

  @override
  String get deskSetTxStart => 'วิธีเริ่มต้น';

  @override
  String get deskSetTxStartHint =>
      'วิธีที่ ส่ง เปิดขึ้นมา เปลี่ยนได้สำหรับแต่ละการชำระเงิน ทุกกระเป๋าเงิน';

  @override
  String get sendRequestCheck => 'ตรวจสอบจำนวนแล้วดำเนินการต่อ';

  @override
  String get sendRequestDismiss => 'ปิด';

  @override
  String get sendAmountFromCode => 'จำนวนตามโค้ด';

  @override
  String sendAmountCodeAsked(String amount) {
    return 'โค้ดขอ $amount';
  }

  @override
  String get sendCodeAmountInvalid => 'จำนวนในโค้ดนี้ไม่ถูกต้องและถูกข้ามไป';

  @override
  String get sendCodeAmountTooLarge => 'จำนวนในโค้ดนี้มากเกินไปและถูกข้ามไป';

  @override
  String get sendCodeTooLong => 'บางส่วนของโค้ดนี้ยาวเกินไปและถูกข้ามไป';

  @override
  String get payeeNoteLabel => 'ข้อความจากผู้รับ';

  @override
  String get sendNoteRequiredHelper => 'ผู้รับต้องใช้ข้อความนี้ คงไว้ตามเดิม';

  @override
  String sendMinimumAmount(String amount) {
    return 'ขั้นต่ำ $amount';
  }

  @override
  String get sendBelowMinimumTitle => 'ต่ำกว่าขั้นต่ำ';

  @override
  String sendBelowMinimum(String amount) {
    return 'ขั้นต่ำคือ $amount ผู้รับอาจไม่เข้าบัญชีให้หากน้อยกว่านี้';
  }

  @override
  String get sendCodeMinimumInvalid => 'ขั้นต่ำในโค้ดนี้ไม่ถูกต้องและถูกข้ามไป';

  @override
  String get sendNoteMissingTitle => 'ไม่มีข้อความ';

  @override
  String get sendNoteMissingCode =>
      'โค้ดนี้ต้องมีข้อความ หากไม่มี ผู้รับอาจไม่เข้าบัญชีให้';

  @override
  String get serviceHintExchangeCheckNote =>
      'ดูเหมือนเป็นที่อยู่ของศูนย์ซื้อขาย ตรวจสอบข้อความ ศูนย์ซื้อขายอาจเรียกว่าโน้ตบนบล็อกเชน';

  @override
  String get sendNoteFromCodeHelper => 'มาจากโค้ด ผู้รับเห็นข้อความนี้ด้วย';

  @override
  String get sendOriginQr => 'จากโค้ด QR';

  @override
  String get sendOriginLink => 'จากลิงก์';

  @override
  String get sendOriginPasted => 'จากการวาง';

  @override
  String get sendDirectHost => 'โฮสต์';

  @override
  String get scanNotEpicTitle => 'ไม่ใช่โค้ด Epic';

  @override
  String get scanNotEpicBody => 'นี่ไม่ใช่ที่อยู่ Epic หรือโค้ดชำระเงิน';

  @override
  String get scanBadAddress => 'ที่อยู่ในโค้ดนี้ไม่ถูกต้อง';

  @override
  String get scanWrongNetworkTitle => 'เครือข่ายอื่น';

  @override
  String get scanWrongNetworkBody =>
      'ที่อยู่นี้เป็นของเครือข่าย Epic อื่น กระเป๋าเงินนี้จ่ายให้ไม่ได้';

  @override
  String get scanSlateTextBody => 'นี่คือข้อความของไฟล์ชำระเงิน ไม่ใช่ที่อยู่';

  @override
  String get commonOpen => 'เปิด';

  @override
  String get scanPairingTitle => 'ลิงก์จับคู่';

  @override
  String get scanPairingUnavailable => 'การจับคู่ใช้ไม่ได้ในเวอร์ชันนี้';

  @override
  String get scanCodeTextLabel => 'ข้อความที่สแกนได้';

  @override
  String get scanCopied => 'คัดลอกแล้ว';

  @override
  String get linkWaitingPairingNotice => 'ได้รับลิงก์จับคู่';

  @override
  String get linkWaitingNotice => 'ได้รับลิงก์ชำระเงิน';

  @override
  String get linkFinishCurrentFirst => 'ทำการชำระเงินปัจจุบันให้เสร็จก่อน';

  @override
  String get deskSendToQrPayment =>
      'นี่เป็นส่วนหนึ่งของโค้ด QR แบบเคลื่อนไหว สแกนโค้ดด้วยกล้อง หรือวางข้อความการชำระเงินทั้งหมด';

  @override
  String get deskSetTxLastMethod => 'ต้องเปิดวิธีชำระเงินไว้อย่างน้อยหนึ่งวิธี';

  @override
  String get deskSetupSaveFailedTitle => 'ไม่ได้บันทึกการตั้งค่า';

  @override
  String deskSetupSaveFailedText(String reason) {
    return '$reason บันทึกอีกครั้ง หรือข้ามเพื่อใช้การตั้งค่าที่บันทึกไว้แล้ว';
  }

  @override
  String get deskSetupResumeLead =>
      'การตั้งค่าครั้งก่อนยังไม่เสร็จ กระเป๋าเงินอ่านบล็อกเชนและส่งผ่านโหนด Epic';

  @override
  String deskErrProofContactsMerged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'รวมผู้ติดต่อ $count รายเข้ากับผู้ติดต่อที่มีอยู่',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofContactsKnown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ผู้ติดต่อ $count รายบันทึกไว้แล้ว',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofContactsSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ข้ามผู้ติดต่อ $count ราย: ไม่มีที่อยู่ที่ใช้ได้',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofContactAddressesLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ไม่ได้เพิ่มที่อยู่ $count รายการ: ขัดกับผู้ติดต่อที่บันทึกไว้',
    );
    return '$_temp0';
  }

  @override
  String get deskErrProofContactsUnreadable =>
      'อ่านผู้ติดต่อเดิมบางรายไม่ได้: สมุดที่อยู่เดิมเสียหาย';

  @override
  String get deskErrProofContactsFailed =>
      'บันทึกผู้ติดต่อไม่ครบ: เขียนสมุดที่อยู่ไม่ได้';

  @override
  String get deskTxStatusSenderPosted => 'ผู้ส่งแจ้งว่าส่งเข้าเครือข่ายแล้ว';

  @override
  String get deskTxNowSenderPosted =>
      'ผู้ส่งแจ้งว่าส่งการชำระเงินนี้เข้าเครือข่ายแล้ว จะสำเร็จเมื่อเครือข่ายยืนยัน';

  @override
  String get deskImpWrongTypePasted =>
      'ข้อความที่วางไม่ใช่ข้อความการชำระเงิน วางข้อความทั้งหมดจากผู้ส่ง หรือเลือกไฟล์';

  @override
  String get pairTitle => 'จับคู่';

  @override
  String pairWithName(String name) {
    return 'จับคู่กับ $name';
  }

  @override
  String get pairOfflineHint => 'ออฟไลน์อยู่ คำเชิญและคำตอบต้องส่งด้วยตนเอง';

  @override
  String get pairNotPaired => 'ยังไม่จับคู่';

  @override
  String get pairNotPairedHint =>
      'จับคู่เพื่อปิดผนึกไฟล์ชำระเงินและอนุญาตใบแจ้งหนี้';

  @override
  String get pairShowMyCode => 'แสดงคำเชิญ';

  @override
  String get pairExpiresIn => 'คำเชิญหมดอายุใน';

  @override
  String get contactsPairHint =>
      'จับคู่กับกระเป๋าเงินอีกใบเพื่อปิดผนึกไฟล์ชำระเงินและใบแจ้งหนี้ระหว่างกัน';

  @override
  String pairInviteMessage(String link) {
    return 'จับคู่กับฉันใน BT Wallet: $link';
  }

  @override
  String pairReplyMessage(String link) {
    return 'คำตอบของฉันสำหรับการจับคู่ BT Wallet: $link';
  }

  @override
  String pairFinishLinkMessage(String link) {
    return 'ทำการจับคู่ BT Wallet ให้เสร็จ: $link';
  }

  @override
  String get pairAwaitReplyTitle => 'กำลังรอคำตอบ';

  @override
  String pairAlreadyPaired(String name) {
    return 'จับคู่กับ $name แล้ว';
  }

  @override
  String pairIncomingTitle(String name) {
    return 'คำขอจับคู่จาก $name';
  }

  @override
  String get pairIncomingServer => 'เซิร์ฟเวอร์';

  @override
  String get pairIncomingSource => 'ที่มา';

  @override
  String get pairIncomingSourceScanned => 'สแกน QR';

  @override
  String get pairIncomingSourcePasted => 'วางคำเชิญ';

  @override
  String get pairIncomingSourceOpened => 'เปิดจากแอปอื่น';

  @override
  String pairCallsThemselves(String name) {
    return 'เรียกตัวเองว่า “$name”';
  }

  @override
  String pairIncomingBody(String name) {
    return 'เมื่อจับคู่แล้ว ไฟล์ชำระเงินและใบแจ้งหนี้ระหว่างกระเป๋าเงินนี้กับ $name จะถูกปิดผนึก ขั้นต่อไปคือยืนยันด้วยกัน';
  }

  @override
  String get pairNotNow => 'ไว้ทีหลัง';

  @override
  String get pairWaitingBody =>
      'คำตอบจะมาเมื่อกระเป๋าเงินนั้นเปิดอยู่ ปิดหน้านี้ได้ คำตรวจสอบจะแสดงเมื่อได้รับคำตอบแล้ว';

  @override
  String get pairRelayUnreachableTitle => 'เข้าถึงเซิร์ฟเวอร์ไม่ได้';

  @override
  String get pairRelayUnreachableBody => 'ส่งคำตอบด้วยตนเองไหม?';

  @override
  String get pairByHandYourAnswer => 'คำตอบ';

  @override
  String get pairExpiredTitle => 'คำเชิญนี้หมดอายุแล้ว';

  @override
  String pairExpiredBody(String name) {
    return 'ขอคำเชิญใหม่';
  }

  @override
  String get pairUsedTitle => 'คำเชิญนี้ถูกใช้ไปแล้ว';

  @override
  String get pairUsedBody => 'ขอคำเชิญใหม่';

  @override
  String pairCancelledTitle(String name) {
    return '$name ยกเลิกการจับคู่นี้';
  }

  @override
  String get pairCancelledBody => 'ไม่ได้บันทึกสิ่งใด';

  @override
  String pairNoAnswerTitle(String name) {
    return 'ไม่มีคำตอบจาก $name';
  }

  @override
  String get pairNoAnswerBody =>
      'คำเชิญอาจถูกยกเลิก ขอคำเชิญใหม่ หรือจับคู่แบบพบหน้า';

  @override
  String get pairNotCompletedTitle => 'ไม่สำเร็จ';

  @override
  String pairNotCompletedBody(String name) {
    return 'กระเป๋าเงินของ $name ทำการจับคู่ไม่เสร็จทันเวลา ไม่ได้เก็บสิ่งใดไว้ ลองอีกครั้ง';
  }

  @override
  String get msgChecking => 'กำลังตรวจสอบข้อความ';

  @override
  String get msgCheckFailedPayments =>
      'เข้าถึง Epicbox ไม่ได้ · การชำระเงินอาจต้องรอ';

  @override
  String get msgCheckFailedContacts =>
      'เข้าถึงกล่องข้อความของผู้ติดต่อไม่ได้ · ข้อความอาจต้องรอ';

  @override
  String get msgCheckFailedWhatPayments => 'ที่อยู่รับชำระเงินบน Epicbox';

  @override
  String get msgCheckFailedWhatContacts => 'กล่องข้อความของผู้ติดต่อ';

  @override
  String get msgCheckGroupFailed => 'เข้าถึงไม่ได้';

  @override
  String get msgCheckedJustNow => 'ตรวจสอบเมื่อสักครู่นี้';

  @override
  String msgCheckedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ตรวจสอบเมื่อ $count นาทีที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String msgCheckedHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ตรวจสอบเมื่อ $count ชั่วโมงที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String msgCheckedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ตรวจสอบเมื่อ $count วันที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String msgCheckSumWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'รออยู่ $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String msgCheckSumProblems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ควรดู $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String get msgCheckShowDetails => 'แสดงรายละเอียด';

  @override
  String get msgCheckHideDetails => 'ซ่อนรายละเอียด';

  @override
  String get msgCheckGroupWaiting => 'กำลังรอ';

  @override
  String get msgCheckGroupProblems => 'ควรดู';

  @override
  String msgCheckItemHeld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ข้อความ $count ข้อความรอการตรวจสอบครั้งถัดไป',
    );
    return '$_temp0';
  }

  @override
  String msgCheckItemUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อ่านข้อความไม่ได้ $count ข้อความ',
    );
    return '$_temp0';
  }

  @override
  String get msgCheckWhyUnreadableOpen =>
      'เก็บไว้ในอุปกรณ์นี้ เปิดเพื่อลองอีกครั้งหรือลบ';

  @override
  String get msgCheckOpenKept => 'แสดงข้อความที่อ่านไม่ได้';

  @override
  String get msgKeptTitle => 'ข้อความที่อ่านไม่ได้';

  @override
  String msgKeptIntro(int days) {
    return 'ผู้ติดต่อที่จับคู่ไว้ส่งข้อความเหล่านี้มา แต่กระเป๋าเงินนี้อ่านไม่ได้ ข้อความจะอยู่ในอุปกรณ์นี้ $days วัน แล้วจึงถูกลบออก';
  }

  @override
  String get msgKeptEmpty => 'ตอนนี้ไม่มีข้อความรออยู่ที่นี่';

  @override
  String get msgKeptLoadFailed => 'โหลดข้อความไม่ได้ ปิดหน้านี้แล้วลองอีกครั้ง';

  @override
  String msgKeptArrived(String when) {
    return 'มาถึงเมื่อ $when';
  }

  @override
  String msgKeptFrom(String name) {
    return 'จาก $name';
  }

  @override
  String get msgKeptFromUnknown => 'จากผู้ติดต่อที่จับคู่ไว้';

  @override
  String get msgKeptKindPayment => 'การชำระเงิน';

  @override
  String get msgKeptKindSlate => 'การชำระเงินหรือใบแจ้งหนี้';

  @override
  String get msgKeptKindNotice => 'ข้อความจากผู้ติดต่อ';

  @override
  String get msgKeptKindUnknown => 'ข้อความ';

  @override
  String get msgKeptWhyHold => 'กระเป๋าเงินนี้ลองหลายครั้งแล้วแต่ทำไม่สำเร็จ';

  @override
  String get msgKeptWhySlate =>
      'แอปเวอร์ชันนี้อ่านข้อความนี้ไม่ได้ ผู้ส่งอาจใช้เวอร์ชันใหม่กว่าหรือเก่ากว่า หรือข้อความเสียหายระหว่างทาง';

  @override
  String get msgKeptWhyNotice =>
      'แอปเวอร์ชันนี้ไม่รู้จักข้อความประเภทนี้ การอัปเดตอาจทำให้อ่านได้';

  @override
  String get msgKeptWhyCap =>
      'การชำระเงินขาเข้าที่ยังไม่เสร็จมีมากเกินไป ลองอีกครั้งเมื่อบางรายการเสร็จแล้ว';

  @override
  String get msgKeptWhyRefused =>
      'กระเป๋าเงินนี้ปฏิเสธการชำระเงิน เช่น เพราะหมดอายุแล้วหรือได้รับไปแล้ว';

  @override
  String get msgKeptWhyOther => 'ไม่ได้บันทึกสาเหตุไว้';

  @override
  String get msgKeptAdvanced => 'สำหรับผู้ใช้ขั้นสูง';

  @override
  String get msgKeptReasonCode => 'โค้ดสาเหตุ';

  @override
  String get msgKeptTries => 'จำนวนครั้งที่ลอง';

  @override
  String get msgKeptSize => 'ขนาด';

  @override
  String msgKeptSizeBytes(int count) {
    return '$count ไบต์';
  }

  @override
  String get msgKeptMessageId => 'ID ข้อความ';

  @override
  String get msgKeptContactId => 'ID ผู้ติดต่อ';

  @override
  String get msgKeptAddress => 'ที่อยู่';

  @override
  String get msgKeptRetry => 'ลองอีกครั้ง';

  @override
  String get msgKeptRemove => 'ลบออกจากอุปกรณ์นี้';

  @override
  String get msgKeptCopy => 'คัดลอกรายละเอียด';

  @override
  String get msgKeptRetried => 'อ่านแล้ว ไม่ได้เก็บไว้อีกต่อไป';

  @override
  String get msgKeptStillKept => 'ยังอ่านไม่ได้ ข้อความยังอยู่ที่นี่';

  @override
  String get msgKeptActionFailed =>
      'ไม่สำเร็จ ไม่มีอะไรเปลี่ยนแปลง ลองอีกครั้ง';

  @override
  String get msgKeptRemoveTitle => 'ลบข้อความนี้ไหม?';

  @override
  String get msgKeptRemoveBody =>
      'ข้อความจะถูกลบออกจากอุปกรณ์นี้และอ่านภายหลังไม่ได้ ผู้ส่งจะไม่ได้รับแจ้ง';

  @override
  String get msgKeptRemoveConfirm => 'ลบ';

  @override
  String noticeSealedUnopenable(String name) {
    return 'เปิดข้อความจาก $name ไม่ได้';
  }

  @override
  String noticeUnpaired(String name) {
    return '$name ลบการจับคู่แล้ว';
  }

  @override
  String trustRemovedBy(String name) {
    return '$name ลบแล้ว';
  }

  @override
  String get trustRemovedShort => 'ถูกลบ';

  @override
  String get pairChangedTitle => 'คำเชิญนี้ถูกเปลี่ยนระหว่างทาง';

  @override
  String pairChangedBody(String name) {
    return 'ไม่ได้บันทึกสิ่งใด จับคู่อีกครั้งแบบพบหน้า หรือด้วยคำเชิญใหม่จาก $name';
  }

  @override
  String get pairNewerTitle => 'อัปเดต BT Wallet เพื่อเปิดสิ่งนี้';

  @override
  String get pairNewerInviteBody =>
      'คำเชิญนี้สร้างโดยกระเป๋าเงินเวอร์ชันใหม่กว่า';

  @override
  String get pairNewerFileBody =>
      'ไฟล์นี้ถูกปิดผนึกโดยกระเป๋าเงินเวอร์ชันใหม่กว่า';

  @override
  String get pairCheckForUpdates => 'ตรวจหาการอัปเดต';

  @override
  String pairSecondReplyTitle(String name) {
    return 'มีกระเป๋าเงินอื่นตอบคำเชิญนี้ด้วย';
  }

  @override
  String get sasTitle => 'ตรวจคำ';

  @override
  String sasLead(String name) {
    return 'กระเป๋าเงินของ $name แสดงสี่คำเดียวกัน เปรียบเทียบคำทั้งสี่';
  }

  @override
  String sasLeadExchange(String name) {
    return 'หน้า $name แสดงสี่คำเดียวกัน เปรียบเทียบแล้วยืนยันทั้งสองฝั่ง';
  }

  @override
  String get sasMatch => 'ตรงกัน';

  @override
  String get sasNoMatch => 'ไม่ตรงกัน';

  @override
  String get sasSkip => 'ข้ามไปก่อน';

  @override
  String get sasLater => 'ภายหลัง';

  @override
  String sasMatchedTitle(String name) {
    return 'ยืนยัน $name แล้ว';
  }

  @override
  String sasMatchedBody(String name) {
    return 'นับจากนี้ ไฟล์ชำระเงินกับ $name จะถูกปิดผนึก';
  }

  @override
  String get sasNoMatchTitle => 'คำไม่ตรงกัน';

  @override
  String get sasNoMatchBody =>
      'การจับคู่จะสิ้นสุดทั้งสองฝั่ง และสิ่งที่ส่งผ่านการจับคู่นี้จะไม่เสร็จ จับคู่อีกครั้งด้วยคำเชิญใหม่';

  @override
  String sasSkippedTitle(String name) {
    return 'จับคู่กับ $name แล้ว';
  }

  @override
  String sasSkippedBody(String name) {
    return 'ไฟล์ชำระเงินกับ $name ถูกปิดผนึก ตรวจคำจากหน้าผู้ติดต่อของ $name เมื่อสะดวก ใบแจ้งหนี้จะรอจนกว่าจะตรวจ';
  }

  @override
  String get sasCheckNow => 'ตรวจตอนนี้';

  @override
  String sasAllowInvoicesHint(String name) {
    return 'กระเป๋าเงินของ $name ส่งใบแจ้งหนี้ได้ จะไม่มีการชำระเงินหากไม่ใส่ PIN';
  }

  @override
  String get trustVerified => 'ยืนยันแล้ว';

  @override
  String get trustPaired => 'จับคู่แล้ว ยังไม่ยืนยัน';

  @override
  String get trustPairedShort => 'จับคู่แล้ว';

  @override
  String get trustKeysChanged => 'คีย์เปลี่ยน';

  @override
  String get trustSealed => 'ปิดผนึก';

  @override
  String trustSealedFor(String name) {
    return 'ปิดผนึกสำหรับ $name';
  }

  @override
  String get trustAllowsInvoices => 'อนุญาตใบแจ้งหนี้';

  @override
  String get contactTitle => 'ผู้ติดต่อ';

  @override
  String get contactAddresses => 'ที่อยู่';

  @override
  String get contactPairing => 'การจับคู่';

  @override
  String contactWordsChecked(String date) {
    return 'ยืนยันเมื่อ $date';
  }

  @override
  String get contactSealPayments => 'ปิดผนึกไฟล์ชำระเงิน';

  @override
  String contactSealTip(String name) {
    return 'ไฟล์ชำระเงินถึง $name ถูกปิดผนึกเพื่อให้กระเป๋าเงินของ $name เท่านั้นที่อ่านได้ ปิดตัวเลือกนี้เฉพาะเมื่อกระเป๋าเงินของ $name เปิดไฟล์ที่ปิดผนึกไม่ได้';
  }

  @override
  String get contactAllowInvoices => 'อนุญาตใบแจ้งหนี้';

  @override
  String contactAllowInfoDesktop(String name) {
    return 'กระเป๋าเงินของ $name ส่งใบแจ้งหนี้มายังกระเป๋าเงินนี้ได้ แต่ละรายการรอที่ ใบแจ้งหนี้ เพื่ออนุมัติด้วยรหัสผ่านกระเป๋าเงิน จะไม่มีการชำระเงินโดยอัตโนมัติ';
  }

  @override
  String contactAllowInfo(String name) {
    return 'กระเป๋าเงินของ $name ส่งใบแจ้งหนี้มายังกระเป๋าเงินนี้ได้ แต่ละรายการรอที่ ใบแจ้งหนี้ เพื่ออนุมัติด้วย PIN จะไม่มีการชำระเงินโดยอัตโนมัติ';
  }

  @override
  String get contactAllowInfoMore =>
      'อนุญาตได้เฉพาะผู้ติดต่อที่ยืนยันแล้ว การยืนยันช่วยตัดโอกาสที่คำเชิญถูกสลับ';

  @override
  String get contactCheckWordsFirst => 'ยืนยันก่อน';

  @override
  String get contactPausedUntilChecked => 'หยุดไว้จนกว่าจะยืนยัน';

  @override
  String contactDeliveredVia(String relay) {
    return 'นำส่งผ่าน $relay';
  }

  @override
  String get contactDomain => 'โดเมน';

  @override
  String get contactDomainVerified => 'ยืนยันแล้ว';

  @override
  String get contactDomainNotVerified => 'ยังไม่ได้ยืนยัน';

  @override
  String get contactDomainRefused => 'ถูกปฏิเสธ';

  @override
  String relayMoveTitle(String name) {
    return '$name ย้ายไปกล่องข้อความใหม่แล้ว';
  }

  @override
  String relayMoveBody(String name, String relay) {
    return '$name ขอให้ส่งการชำระเงินผ่าน $relay นับจากนี้ การปฏิเสธไม่เปลี่ยนแปลงสิ่งใด และ $name จะไม่ได้รับแจ้ง';
  }

  @override
  String get relayMoveAccept => 'ยอมรับ';

  @override
  String get relayMoveRefuse => 'ปฏิเสธ';

  @override
  String contactMoveAsked(String relay) {
    return 'ขอย้ายไปยัง $relay';
  }

  @override
  String contactMoveRefused(String relay) {
    return 'ปฏิเสธการย้ายไปยัง $relay แล้ว';
  }

  @override
  String contactMoveNotPublic(String relay) {
    return 'ขอย้ายไปยัง $relay ไม่ได้ย้ายตาม เพราะไม่ใช่ที่อยู่เซิร์ฟเวอร์สาธารณะ';
  }

  @override
  String contactMovedOn(String date) {
    return 'ย้ายมาที่นี่เมื่อ $date';
  }

  @override
  String contactRelayDownTitle(String name) {
    return 'กล่องข้อความของ $name ไม่ตอบสนอง';
  }

  @override
  String get contactRelayDownBody =>
      'กำลังลองอีกครั้ง ใบแจ้งหนี้และการชำระเงินจะรอจนกว่ากล่องข้อความจะตอบสนอง';

  @override
  String get contactRemovePairing => 'ลบการจับคู่';

  @override
  String contactRemovePairingTitle(String name) {
    return 'ลบการจับคู่กับ $name ไหม?';
  }

  @override
  String contactRemovePairingBody(String name) {
    return 'การชำระเงินและใบแจ้งหนี้ที่ปิดผนึกจาก $name จะหยุด ที่อยู่ของ $name ยังอยู่ในผู้ติดต่อ';
  }

  @override
  String get contactKeep => 'เก็บไว้';

  @override
  String get contactRemove => 'ลบ';

  @override
  String contactKeysChangedTitle(String name) {
    return 'คีย์ของ $name เปลี่ยนไป';
  }

  @override
  String get contactKeysChangedBody =>
      'อาจหมายถึงกระเป๋าเงินใบอื่น หรือมีคนอื่นใช้ชื่อของผู้ติดต่อนี้ ยืนยันผู้ติดต่ออีกครั้ง';

  @override
  String get contactKeysChangedStatus => 'หยุดการปิดผนึกและใบแจ้งหนี้ไว้';

  @override
  String get contactKeysChangedPaused => 'หยุดการปิดผนึกและใบแจ้งหนี้ไว้';

  @override
  String get contactKeepOldKeys => 'ใช้คีย์เดิม';

  @override
  String get contactUseNewKeys => 'ใช้คีย์ใหม่';

  @override
  String contactKeysBack(String name) {
    return 'คีย์ของ $name กลับมาแล้ว';
  }

  @override
  String get contactKeysBackBody => 'ฝั่งคุณไม่มีอะไรเปลี่ยนแปลง';

  @override
  String contactSealDegradedTitle(String name) {
    return 'ไฟล์ชำระเงินล่าสุดถึง $name ไม่ได้ปิดผนึก';
  }

  @override
  String contactSealDegradedBody(String name) {
    return 'ครั้งถัดไปจะถามว่าปิดผนึกหรือไม่ การปิดผนึกจะเปิดเองอีกครั้งเมื่อกระเป๋าเงินของ $name ตอบแบบปิดผนึก';
  }

  @override
  String get addrField => 'ที่อยู่';

  @override
  String get addrAddAnother => 'เพิ่มที่อยู่อื่น';

  @override
  String addrOneFree(String type) {
    return 'ยังเหลืออีกหนึ่งประเภท: $type';
  }

  @override
  String addrDuplicateType(String name, String type) {
    return '$name มีที่อยู่ประเภทนี้แล้ว ($type)';
  }

  @override
  String get addrKeepOld => 'ใช้อันเดิม';

  @override
  String get addrReplace => 'แทนที่';

  @override
  String get addrPasteAnother => 'วางที่อยู่อื่น หรือเว้นว่างไว้';

  @override
  String get pendingTitle => 'คำเชิญที่รออยู่';

  @override
  String get invSetTitle => 'ใบแจ้งหนี้';

  @override
  String get invSetLead =>
      'ผู้ติดต่อที่จับคู่แล้วและได้รับอนุญาต ส่งใบแจ้งหนี้มายังกระเป๋าเงินนี้ได้ แต่ละรายการรอ PIN ที่ ใบแจ้งหนี้';

  @override
  String get invSetPaired => 'ผู้ติดต่อที่จับคู่แล้ว';

  @override
  String get invSetAllowed => 'อนุญาตแล้ว';

  @override
  String get invSetOff => 'ปิด';

  @override
  String get invSetPairShop => 'จับคู่กับร้านค้าหรือศูนย์ซื้อขาย';

  @override
  String get invSetEmpty =>
      'ยังไม่มีผู้ติดต่อที่จับคู่ จับคู่กับร้านค้า ศูนย์ซื้อขาย หรือบุคคล ยืนยัน แล้วอนุญาตใบแจ้งหนี้ที่นี่';

  @override
  String invSetSwitchedOff(String name) {
    return 'ปิดใบแจ้งหนี้จาก $name แล้ว';
  }

  @override
  String invSetDeclinedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ปฏิเสธใบแจ้งหนี้ที่ค้างอยู่ $count รายการแล้ว',
    );
    return '$_temp0';
  }

  @override
  String get invSetTimeToPay => 'ระยะเวลาชำระ';

  @override
  String invSetTimeToPayHint(int hours) {
    return '$hours ชั่วโมง · ระยะเวลาที่ใบแจ้งหนี้ยังชำระได้';
  }

  @override
  String get invoicesEmptyAction => 'ผู้ติดต่อที่จับคู่แล้ว';

  @override
  String get reqTitle => 'ตรวจสอบใบแจ้งหนี้';

  @override
  String reqRequests(String name) {
    return '$name ขอ';
  }

  @override
  String reqSealedSigned(String name) {
    return 'ปิดผนึกสำหรับกระเป๋าเงินนี้และลงนามโดย $name';
  }

  @override
  String get reqReference => 'เลขอ้างอิง';

  @override
  String reqPaidWaiting(String name) {
    return 'ชำระแล้ว รอ $name ส่งเข้าเครือข่าย';
  }

  @override
  String get reqPaidWaitingBodyPerson =>
      'ส่วนของกระเป๋าเงินนี้เสร็จแล้ว กระเป๋าเงินของผู้รับจะทำให้เสร็จและส่งเข้าเครือข่าย รายการนี้จะปิดเอง';

  @override
  String get reqPaidWaitingBody =>
      'ส่วนของกระเป๋าเงินนี้เสร็จแล้ว ผู้รับจะทำให้เสร็จและส่งเข้าเครือข่าย รายการนี้จะปิดเอง';

  @override
  String get reqTlPaid => 'ชำระแล้ว';

  @override
  String get reqTlDelivered => 'ส่งถึงแล้วผ่าน Epicbox';

  @override
  String reqTlPosted(String name) {
    return 'ส่งเข้าเครือข่ายโดย $name';
  }

  @override
  String get reqTlConfirming => 'กำลังยืนยัน';

  @override
  String reqTlConfirmingHint(int n, int total) {
    return 'ยืนยันแล้ว $n จาก $total ครั้ง';
  }

  @override
  String get reqTlConfirmed => 'ยืนยันแล้ว';

  @override
  String reqNotPostedTitle(String name) {
    return '$name ยังไม่ได้ส่งเข้าเครือข่าย';
  }

  @override
  String get reqNotPostedBody =>
      'ปุ่ม ส่งอีกครั้ง จะนำส่งการชำระเงินเดิมอีกรอบ ชำระซ้ำสองครั้งไม่ได้';

  @override
  String get reqSendAgain => 'ส่งอีกครั้ง';

  @override
  String reqUnreachableTitle(String name) {
    return 'ยังติดต่อ $name ไม่ได้';
  }

  @override
  String get reqUnreachableBody =>
      'เหรียญจะปลดล็อกหากไม่ได้ส่งเข้าเครือข่าย ยังคงลองนำส่งต่อไป';

  @override
  String get reqRelayRetrying => 'เซิร์ฟเวอร์ไม่ตอบสนอง · กำลังลองอีกครั้ง';

  @override
  String reqWithdrewTitle(String name) {
    return '$name เรียกคืนใบแจ้งหนี้แล้ว';
  }

  @override
  String get reqWithdrewBody => 'เหรียญปลดล็อกแล้ว ไม่มีการชำระเงิน';

  @override
  String reqTwoSame(String name, int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$name ส่งใบแจ้งหนี้ $amount EPIC จำนวน $count รายการภายใน 10 นาที ชำระทั้งหมดไหม?',
    );
    return '$_temp0';
  }

  @override
  String get reqNewTitle => 'ใบแจ้งหนี้ใหม่';

  @override
  String get reqNewLead =>
      'ขอให้ผู้ติดต่อที่จับคู่แล้วชำระเงินให้คุณ หรือสร้างใบแจ้งหนี้สำหรับใครก็ได้';

  @override
  String get reqNewLeadContacts => 'ขอให้ผู้ติดต่อที่จับคู่แล้วชำระเงินให้คุณ';

  @override
  String get reqNewTo => 'ถึง';

  @override
  String get reqNewToHintContacts =>
      'ผู้ติดต่อที่จับคู่แล้วซึ่งกระเป๋าเงินชำระใบแจ้งหนี้ได้';

  @override
  String get reqNoPayersContacts =>
      'ยังไม่มีผู้ติดต่อที่จับคู่แล้วซึ่งชำระใบแจ้งหนี้ได้ จับคู่กับผู้ติดต่อและยืนยันก่อน';

  @override
  String get reqNewToHint =>
      'ผู้ติดต่อที่จับคู่แล้วซึ่งกระเป๋าเงินชำระใบแจ้งหนี้ได้ สำหรับคนอื่น ใช้ไฟล์หรือโค้ด QR';

  @override
  String get reqNewSend => 'ส่งใบแจ้งหนี้';

  @override
  String get sendRoutePaired => 'ที่อยู่ที่จับคู่';

  @override
  String get sendRoutePublic => 'ที่อยู่สาธารณะ';

  @override
  String get sendRoutePairedInline => 'ที่อยู่ที่จับคู่';

  @override
  String sendRoutePairedLine(String relay) {
    return 'สร้างเมื่อจับคู่ นำส่งผ่าน $relay';
  }

  @override
  String sendRoutePairedMovedLine(String relay, String date) {
    return 'สร้างเมื่อจับคู่ นำส่งผ่าน $relay ย้ายมาที่นี่เมื่อ $date';
  }

  @override
  String sendRoutePublicLine(String name) {
    return 'ที่อยู่ Epicbox สาธารณะของ $name';
  }

  @override
  String sendRouteReasonNotHeard(String name, String date) {
    return 'เลือกไว้เพราะไม่มีการติดต่อจากกระเป๋าเงินของ $name ตั้งแต่ $date';
  }

  @override
  String sendRouteReasonUnanswered(String name, String route, String date) {
    return 'เลือกไว้เพราะกระเป๋าเงินของ $name ไม่ตอบผ่าน$routeตั้งแต่ $date';
  }

  @override
  String sendRouteReasonNotAnswering(String name, String route) {
    return 'เลือกไว้เพราะกระเป๋าเงินของ $name ไม่ตอบผ่าน$route';
  }

  @override
  String sendRouteReasonRelayDown(String relay, String route) {
    return 'เลือกไว้เพราะ $relay ซึ่งเป็นเซิร์ฟเวอร์ Epicbox ของ$route ไม่ตอบสนอง';
  }

  @override
  String sendRouteServerDown(String relay) {
    return '$relay ไม่ตอบสนอง ทั้งสองที่อยู่ใช้เซิร์ฟเวอร์ Epicbox นี้';
  }

  @override
  String get sendPublicFallback => 'ส่งไปยังที่อยู่ Epicbox สาธารณะ';

  @override
  String sendSealedTitle(String name) {
    return 'ปิดผนึกสำหรับ $name';
  }

  @override
  String sendSealedBody(String name) {
    return 'มีเพียงกระเป๋าเงินของ $name ที่เปิดไฟล์นี้ได้ ส่งด้วยวิธีใดก็ได้ แล้วเปิดไฟล์ตอบกลับที่ได้รับกลับมา';
  }

  @override
  String get sendSealOrPlainTitle => 'ปิดผนึกไฟล์นี้ไหม?';

  @override
  String sendSealOrPlainBody(String name) {
    return 'ไฟล์ล่าสุดถึง $name ไม่ได้ปิดผนึก ตอนนี้ค่าเริ่มต้นกลับเป็นปิดผนึก';
  }

  @override
  String get sendSealedOption => 'ปิดผนึก';

  @override
  String sendSealedOptionHint(String name) {
    return 'มีเพียงกระเป๋าเงินของ $name ที่อ่านได้';
  }

  @override
  String get sendPlainOption => 'ไม่ปิดผนึก';

  @override
  String get sendPlainOptionHint => 'ใครที่มีไฟล์ก็อ่านได้';

  @override
  String sendNotHeardTitle(String name) {
    return 'ไม่มีการติดต่อจากกระเป๋าเงินของ $name มา 90 วัน';
  }

  @override
  String sendNotHeardBody(String name) {
    return '$name ต้องใช้ BT Wallet เพื่อเปิดไฟล์นี้';
  }

  @override
  String get sendPlainShort => 'ส่งไม่ปิดผนึก';

  @override
  String get openSealedOtherTitle =>
      'สิ่งนี้ปิดผนึกไว้สำหรับกระเป๋าเงินหรือการติดตั้งอื่น';

  @override
  String get openSealedOtherBody => 'เปิดที่นี่ไม่ได้ ขอให้ผู้ส่งส่งมาอีกครั้ง';

  @override
  String get openArrivedUnsealed => 'สิ่งนี้มาถึงโดยไม่ได้ปิดผนึก';

  @override
  String openArrivedUnsealedBody(String name) {
    return '$name เลือกส่งไฟล์นี้แบบไม่ปิดผนึก';
  }

  @override
  String noticePairingReplied(String name) {
    return '$name ตอบแล้ว ยืนยันด้วยกัน';
  }

  @override
  String noticePairingConfirmed(String name) {
    return 'จับคู่กับ $name แล้ว ยืนยันด้วยกัน';
  }

  @override
  String noticeRequest(String name, String amount) {
    return '$name ขอ $amount EPIC';
  }

  @override
  String noticeKeysChanged(String name) {
    return 'คีย์ของ $name เปลี่ยนไป ยืนยันอีกครั้ง';
  }

  @override
  String noticeRelayDown(String name) {
    return 'เข้าถึงเซิร์ฟเวอร์ Epicbox ของ $name ไม่ได้';
  }

  @override
  String noticeWithdrew(String name) {
    return '$name เรียกคืนใบแจ้งหนี้แล้ว เหรียญปลดล็อกแล้ว';
  }

  @override
  String get restoreUseContactsTitle => 'ใช้ผู้ติดต่อเหล่านี้บนอุปกรณ์นี้ไหม?';

  @override
  String restoreUseContactsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'การจับคู่ $count รายการในไฟล์นี้เคยใช้บนอุปกรณ์อื่น อุปกรณ์อีกเครื่องควรหยุดใช้',
    );
    return '$_temp0';
  }

  @override
  String get restoreUseHere => 'ใช้ที่นี่';

  @override
  String get pairInvalidLink => 'ไม่ใช่คำเชิญจับคู่';

  @override
  String get pairInvalidBody =>
      'ตรวจว่าคัดลอกคำเชิญครบทั้งหมด หรือขอคำเชิญใหม่';

  @override
  String get pairWrongNetworkBody => 'คำเชิญนี้เป็นของเครือข่ายอื่น';

  @override
  String get pairOwnCode => 'คำเชิญของกระเป๋าเงินนี้เอง';

  @override
  String get pairOwnCodeBody => 'สแกน QR บนอุปกรณ์อีกเครื่อง';

  @override
  String get pairSeenAsTooLong => 'ใช้ชื่อที่สั้นกว่านี้';

  @override
  String get pairSeenAsEdit => 'เปลี่ยนชื่อที่ผู้ติดต่อเห็น';

  @override
  String get pairCodeLabel => 'โค้ด QR คำเชิญ';

  @override
  String pairWordSlot(int n) {
    return 'คำที่ $n ยังไม่ได้ใส่';
  }

  @override
  String get pairPaste => 'วาง';

  @override
  String get pairWaitingTitleShort => 'การจับคู่';

  @override
  String get pairClosed => 'ปิด';

  @override
  String get sasWordsLabel => 'สี่คำ';

  @override
  String sasDialogTitle(String name) {
    return 'ตรวจคำกับ $name';
  }

  @override
  String get contactMore => 'เพิ่มเติม';

  @override
  String get contactEdit => 'แก้ไข';

  @override
  String get contactDelete => 'ลบผู้ติดต่อ';

  @override
  String contactCopyAddress(String type) {
    return 'คัดลอกที่อยู่ $type';
  }

  @override
  String contactDeletePaired(String name) {
    return 'การลบ $name จะลบการจับคู่ด้วย การชำระเงินและใบแจ้งหนี้ที่ปิดผนึกจาก $name จะหยุด';
  }

  @override
  String get contactNoAddresses => 'ไม่มีที่อยู่ที่บันทึกไว้';

  @override
  String addrRemove(String type) {
    return 'ลบที่อยู่ $type';
  }

  @override
  String get sendVia => 'ส่งผ่าน';

  @override
  String get invSetLeadDesktop =>
      'ผู้ติดต่อที่จับคู่แล้วซึ่งคุณอนุญาต ส่งใบแจ้งหนี้มายังกระเป๋าเงินนี้ได้ แต่ละรายการรอรหัสผ่านกระเป๋าเงินที่ ใบแจ้งหนี้';

  @override
  String get invSetRowAllowed => 'ยืนยันแล้ว · อนุญาตแล้ว';

  @override
  String get invSetRowOff => 'ยืนยันแล้ว · ปิด';

  @override
  String get invSetRowCheckFirst => 'จับคู่แล้ว ยังไม่ยืนยัน · ยืนยันก่อน';

  @override
  String invSetAllowFor(String name) {
    return 'อนุญาตใบแจ้งหนี้จาก $name';
  }

  @override
  String get reqNoPayers =>
      'ยังไม่มีผู้ติดต่อที่จับคู่แล้วซึ่งชำระใบแจ้งหนี้ได้ จับคู่และยืนยันผู้ติดต่อ หรือสร้างใบแจ้งหนี้สำหรับใครก็ได้';

  @override
  String get reqPickContact => 'เลือกผู้ติดต่อ';

  @override
  String reqSent(String name) {
    return 'ส่งใบแจ้งหนี้ถึง $name แล้ว';
  }

  @override
  String get reqFileTitle => 'ใบแจ้งหนี้';

  @override
  String noticeTooMany(String name) {
    return '$name ส่งใบแจ้งหนี้มากเกินไป';
  }

  @override
  String get noticeOpen => 'เปิด';

  @override
  String get noticeCheckWords => 'ยืนยัน';

  @override
  String get noticeView => 'ดู';

  @override
  String noticeDigestInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใบแจ้งหนี้ $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestPaid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ชำระใบแจ้งหนี้แล้ว $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestWithdrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เรียกคืนใบแจ้งหนี้แล้ว $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestExpired(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใบแจ้งหนี้หมดอายุ $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อัปเดตใหม่ $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String pairSaveContactTitle(String name) {
    return 'บันทึก $name เป็นผู้ติดต่อไหม?';
  }

  @override
  String get pairSaveNewContact => 'บันทึกเป็นผู้ติดต่อใหม่';

  @override
  String pairOtherAddressTitle(String name) {
    return 'ไม่ได้เพิ่มใน $name';
  }

  @override
  String pairOtherAddressBody(String name) {
    return '$name มีที่อยู่ Epicbox ที่การจับคู่นี้ยืนยันไม่ได้';
  }

  @override
  String get pairOtherAddress =>
      'ผู้ติดต่อนี้มีที่อยู่ Epicbox ที่การจับคู่นี้ยืนยันไม่ได้';

  @override
  String pairAddToNamed(String name) {
    return 'เพิ่มใน $name';
  }

  @override
  String get pairAddToAContact => 'เพิ่มในผู้ติดต่อ';

  @override
  String pairSavedAs(String name) {
    return 'บันทึกเป็น $name แล้ว';
  }

  @override
  String pairDurDays(int days, int hours) {
    return '$days วัน $hours ชั่วโมง';
  }

  @override
  String pairDurHours(int hours, int minutes) {
    return '$hours ชั่วโมง $minutes นาที';
  }

  @override
  String pairDurMinutes(int minutes) {
    return '$minutes นาที';
  }

  @override
  String get pairDurUnderMinute => 'ไม่ถึงหนึ่งนาที';

  @override
  String get pairBack => 'กลับ';

  @override
  String get pairNotInContacts => 'ไม่อยู่ในผู้ติดต่อ';

  @override
  String get helpPairingSection => 'การจับคู่';

  @override
  String get helpPairingLede =>
      'จับคู่ครั้งเดียว การชำระเงิน ไฟล์ชำระเงิน และใบแจ้งหนี้กับผู้ติดต่อนั้นจะถูกปิดผนึก';

  @override
  String get helpPairWhatTitle => 'การจับคู่คืออะไร';

  @override
  String get helpPairWhatShort =>
      'จับคู่กับอีกฝ่ายครั้งเดียว หลังจากนั้นการชำระเงิน ไฟล์ชำระเงิน และใบแจ้งหนี้ระหว่างสองกระเป๋าเงินจะถูกปิดผนึก';

  @override
  String get helpPairWhatP1 =>
      'การจับคู่เชื่อมกระเป๋าเงินสองใบเพียงครั้งเดียว: ด้วยคำขอถึงผู้ติดต่อที่คุณเคยจ่ายผ่าน Epicbox หรือด้วยคำเชิญที่สแกนเป็นโค้ด QR หรือเปิดเป็นลิงก์ แต่ละกระเป๋าเงินเก็บคีย์ที่สร้างขึ้นสำหรับผู้ติดต่อรายนั้นรายเดียว ไม่มีสิ่งใดแชร์กับผู้อื่น';

  @override
  String get helpPairWhatP2 =>
      'หลังจับคู่ การชำระเงิน ไฟล์ชำระเงิน และใบแจ้งหนี้ระหว่างสองกระเป๋าเงินจะถูก**ปิดผนึก** มีเพียงกระเป๋าเงินของอีกฝ่ายที่อ่านได้ และมีการตรวจสอบตัวตนของผู้ติดต่อ โดยค่าเริ่มต้น การชำระเงินถึงผู้ติดต่อที่จับคู่แล้วจะถูกปิดผนึก ดู “การชำระเงินหลังจับคู่”';

  @override
  String get helpPairWhatStep1 =>
      'เปิด [[ผู้ติดต่อ|Contacts]] แล้วเลือก **จับคู่**';

  @override
  String get helpPairWhatStep2 =>
      'จับคู่กับผู้ติดต่อ หรือแสดงคำเชิญให้กระเป๋าเงินอีกฝ่ายสแกน';

  @override
  String get helpPairWhatStep3 =>
      'เปรียบเทียบคำตรวจสอบกับผู้ติดต่อ (ไม่จำเป็นหลังคำขอ) แล้วเลือก **ตรงกัน**';

  @override
  String get helpPairWhatP3 =>
      'การจับคู่ต้องใช้ BT Wallet ทั้งสองฝั่ง ผู้ติดต่อที่ไม่ได้จับคู่ยังได้รับไฟล์ชำระเงินปกติและการชำระเงินที่ส่งไปยังที่อยู่ Epicbox สาธารณะของผู้ติดต่อนั้น';

  @override
  String get helpPairInvTitle => 'ใบแจ้งหนี้จากผู้ติดต่อที่จับคู่แล้ว';

  @override
  String get helpPairInvShortDesktop =>
      'เฉพาะผู้ติดต่อที่ยืนยันแล้วและคุณอนุญาตเท่านั้นที่ขอให้คุณชำระเงินได้ ใบแจ้งหนี้แต่ละรายการจะรอรหัสผ่านกระเป๋าเงิน';

  @override
  String get helpPairInvShort =>
      'เฉพาะผู้ติดต่อที่ยืนยันแล้วและได้รับอนุญาตเท่านั้นที่ส่งใบแจ้งหนี้ได้ ใบแจ้งหนี้แต่ละรายการจะรอการอนุมัติ';

  @override
  String get helpPairInvP1 =>
      'ร้านค้า ศูนย์ซื้อขาย หรือบุคคลที่จับคู่แล้ว ส่งใบแจ้งหนี้ได้เมื่อได้รับอนุญาต: **อนุญาตใบแจ้งหนี้** ที่หน้าผู้ติดต่อ หรือที่ [[การตั้งค่า › ใบแจ้งหนี้|Settings › Invoices]] สวิตช์นี้ใช้ได้เฉพาะกับผู้ติดต่อที่ยืนยันแล้ว';

  @override
  String get helpPairInvP2Desktop =>
      'ใบแจ้งหนี้จะแสดงที่ [[ใบแจ้งหนี้ › ชำระ|Invoices › Pay]] พร้อมชื่อผู้ติดต่อ จำนวน และเลขอ้างอิง จะไม่มีการชำระเงินจนกว่าจะอนุมัติด้วยรหัสผ่านกระเป๋าเงิน ใบแจ้งหนี้ไม่มีทางเพิ่มเหรียญเข้ากระเป๋าเงินนี้';

  @override
  String get helpPairInvP2 =>
      'ใบแจ้งหนี้จะแสดงที่ [[ใบแจ้งหนี้ › ชำระ|Invoices › Pay]] พร้อมชื่อผู้ติดต่อ จำนวน และเลขอ้างอิง จะไม่มีการชำระเงินจนกว่าจะอนุมัติด้วย PIN ใบแจ้งหนี้ไม่มีทางเพิ่มเหรียญเข้ากระเป๋าเงินนี้';

  @override
  String get helpPairInvP3 =>
      'การปิดสวิตช์มีผลทันที ใบแจ้งหนี้ใหม่จากผู้ติดต่อนั้นจะถูกทิ้ง และใบแจ้งหนี้ที่ค้างอยู่จะถูกปฏิเสธ';

  @override
  String get helpPairRestoreTitle => 'การกู้คืนทำอะไรบ้าง';

  @override
  String get helpPairRestoreShort =>
      'การกู้คืนจากวลีกู้คืนพร้อมไฟล์ข้อมูลกระเป๋าเงินจะนำการจับคู่ทั้งหมดกลับมา หากไม่มีไฟล์ การจับคู่ใหม่จะพบคีย์เดิม';

  @override
  String get helpPairRestoreP1 =>
      'เมื่อมีไฟล์ข้อมูลกระเป๋าเงิน การกู้คืนจะนำการจับคู่ทั้งหมดกลับมาโดยไม่เปลี่ยนแปลง: คีย์เดิม เครื่องหมายยืนยันแล้วเดิม การตั้งค่าเดิม ผู้ติดต่อจะไม่สังเกตเห็นอะไร';

  @override
  String get helpPairRestoreP2 =>
      'หากไม่มีไฟล์ การจับคู่จะหายไปจากกระเป๋าเงินนี้ แต่คีย์ไม่หาย เพราะมาจากวลีกู้คืน จับคู่อีกครั้งกับผู้ติดต่อที่ยังเก็บการจับคู่ไว้ แล้วกระเป๋าเงินของผู้ติดต่อจะพบคีย์เดิม แสดงว่าคีย์กลับมาแล้ว และคงเครื่องหมายยืนยันแล้วไว้ ในกระเป๋าเงินนี้ ปิดผนึกไฟล์ชำระเงิน และ อนุญาตใบแจ้งหนี้ จะเริ่มที่ค่าเริ่มต้น';

  @override
  String get helpPairRestoreP3 =>
      'ผู้ติดต่อจะเห็น **คีย์เปลี่ยน** เฉพาะเมื่อวลีเป็นวลีอื่น ซึ่งอาจหมายถึงกระเป๋าเงินใบใหม่ หรือมีคนอื่นใช้ชื่อนี้ ยืนยันอีกครั้งก่อนเชื่อถือ';

  @override
  String get helpPairRestoreP4 =>
      'ใช้การจับคู่บนอุปกรณ์เดียวในแต่ละครั้ง ข้อมูลกระเป๋าเงินที่นำเข้าบนอุปกรณ์เครื่องที่สองจะถามก่อนใช้ผู้ติดต่อที่นั่น';

  @override
  String get deskConPickForPairing =>
      'การจับคู่จะเพิ่มไปยังผู้ติดต่อที่คุณเลือก';

  @override
  String txDetailsCancelHold(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'ยกเลิกได้ในอีก $minutes นาที หากผู้ส่งยังไม่ได้ส่งเข้าเครือข่าย',
    );
    return '$_temp0';
  }

  @override
  String get txDetailsCancelRefusedOnNetwork =>
      'ไม่ได้ยกเลิก: เครือข่ายมีการชำระเงินนี้แล้ว จะสำเร็จเมื่อได้รับการยืนยัน';

  @override
  String get contactStar => 'ติดดาว';

  @override
  String get contactUnstar => 'เลิกติดดาว';

  @override
  String get contactStarred => 'ติดดาวแล้ว';

  @override
  String get contactsImport => 'นำเข้าผู้ติดต่อ';

  @override
  String get contactsExport => 'ส่งออกผู้ติดต่อ';

  @override
  String contactsExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ส่งออกผู้ติดต่อ $count รายแล้ว',
    );
    return '$_temp0';
  }

  @override
  String get contactsExportHolds =>
      'ไฟล์มีชื่อ โน้ต และที่อยู่ ไม่มีคีย์หรือการจับคู่';

  @override
  String get contactsImportTitle => 'นำเข้าผู้ติดต่อไหม?';

  @override
  String contactsImportNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ผู้ติดต่อใหม่ $count ราย',
    );
    return '$_temp0';
  }

  @override
  String contactsImportMerged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อัปเดตผู้ติดต่อ $count ราย',
    );
    return '$_temp0';
  }

  @override
  String contactsImportSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'บันทึกไว้แล้ว $count ราย',
    );
    return '$_temp0';
  }

  @override
  String contactsImportLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ข้าม $count ราย: ไม่มีที่อยู่ที่กระเป๋าเงินนี้ส่งไปได้',
    );
    return '$_temp0';
  }

  @override
  String contactsImportOtherNet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ข้าม $count ราย: ที่อยู่ของเครือข่ายอื่น',
    );
    return '$_temp0';
  }

  @override
  String get contactsImportKeeps => 'ข้อมูลที่มีอยู่จะคงไว้';

  @override
  String get contactsImportDo => 'นำเข้า';

  @override
  String get contactsImportNothing => 'ไม่มีอะไรให้นำเข้า';

  @override
  String contactsImported(int added, int same) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'เพิ่มผู้ติดต่อ $added ราย',
    );
    String _temp1 = intl.Intl.pluralLogic(
      same,
      locale: localeName,
      other: 'บันทึกไว้แล้ว $same ราย',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String contactsImportedAdded(int added) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'เพิ่มผู้ติดต่อ $added รายแล้ว',
    );
    return '$_temp0';
  }

  @override
  String get contactsImportNotFile => 'ไฟล์นี้ไม่ใช่ไฟล์ผู้ติดต่อ';

  @override
  String get contactsImportDamaged => 'อ่านไฟล์ไม่ได้ ไฟล์อาจเสียหาย';

  @override
  String get contactsImportNewer =>
      'ไฟล์นี้สร้างจาก BT Wallet เวอร์ชันใหม่กว่า อัปเดตก่อนจึงจะนำเข้าได้';

  @override
  String get contactsImportEmpty => 'ไฟล์นี้ไม่มีผู้ติดต่อ';

  @override
  String get contactsImportAllOtherNet =>
      'ผู้ติดต่อเหล่านี้เป็นของเครือข่ายอื่น ใช้ที่นี่ไม่ได้เลย';

  @override
  String get expPairing => 'การจับคู่';

  @override
  String get contactNoAddressPaired => 'ไม่มีที่อยู่สาธารณะ';

  @override
  String get contactSendKeysChanged => 'ยืนยันผู้ติดต่อก่อนส่ง';

  @override
  String contactSendNoSealed(String name) {
    return 'กระเป๋าเงินของ $name เปิดข้อความที่ปิดผนึกไม่ได้ ขอที่อยู่แทน';
  }

  @override
  String sendRecipientPairing(String name, String route) {
    return '$routeของ $name';
  }

  @override
  String get sendClearRecipient => 'ล้างผู้รับ';

  @override
  String txStatusWaitingFor(String name) {
    return 'รอ $name';
  }

  @override
  String txStepSentMailbox(String name) {
    return 'ส่งผ่านกล่องข้อความของ $name แล้ว';
  }

  @override
  String txStepAnswerFrom(String name) {
    return 'คำตอบจาก $name';
  }

  @override
  String txStepCollecting(String name) {
    return 'กำลังตรวจสอบกล่องข้อความของ $name';
  }

  @override
  String deskTxStatusWaitingFor(String name) {
    return 'รอ $name ลงนาม';
  }

  @override
  String get reqToFile => 'ใครก็ได้ ด้วยไฟล์หรือโค้ด QR';

  @override
  String get reqSaveFile => 'บันทึกเป็นไฟล์';

  @override
  String get reqCreate => 'สร้างใบแจ้งหนี้';

  @override
  String get reqCreatedTitle => 'สร้างใบแจ้งหนี้แล้ว';

  @override
  String get reqCreatedLead =>
      'ส่งให้ผู้จ่ายเป็นไฟล์หรือโค้ด QR ไม่มีการชำระเงินจนกว่ากระเป๋าเงินของผู้จ่ายจะตอบ';

  @override
  String get reqHandFile => 'ไฟล์';

  @override
  String get reqHandFileText =>
      'ส่งไฟล์ให้ผู้จ่าย เปิดไฟล์ตอบกลับที่นี่เพื่อทำให้เสร็จ';

  @override
  String get reqHandQr => 'โค้ด QR';

  @override
  String get reqHandQrText =>
      'แสดงโค้ดให้ผู้จ่าย สแกนคำตอบที่นี่เพื่อทำให้เสร็จ';

  @override
  String get reqFileLead =>
      'ส่งไฟล์นี้ให้ผู้จ่าย กระเป๋าเงินของผู้จ่ายจะตอบด้วยไฟล์ตอบกลับ เปิดไฟล์นั้นที่นี่เพื่อทำให้เสร็จ';

  @override
  String get reqByFile => 'ผ่านไฟล์';

  @override
  String get reqToAnyone => 'ใครก็ได้ที่มีไฟล์';

  @override
  String get reqToAnyoneQr => 'ใครก็ได้ที่มีโค้ดหรือไฟล์';

  @override
  String get reqToAnyoneCode => 'ใครก็ได้ที่มีโค้ด';

  @override
  String get reqFileWaitingCard =>
      'รอไฟล์ตอบกลับ เปิดได้จาก รับ หรือแตะที่ไฟล์';

  @override
  String get reqAnyoneWaitingCard =>
      'รอคำตอบ สแกนโค้ดคำตอบ หรือเปิดไฟล์ตอบกลับ';

  @override
  String get reqCodeWaitingCard => 'รอคำตอบ สแกนโค้ดคำตอบ';

  @override
  String get reqFromFileTitle => 'ใบแจ้งหนี้จากไฟล์';

  @override
  String get reqFromFileWarn =>
      'ไม่มีข้อมูลว่าใครสร้างใบแจ้งหนี้นี้ ชำระเฉพาะเมื่อคุณรอใบแจ้งหนี้นี้จากคนที่คุณรู้จัก';

  @override
  String get reqApproveSaveAnswer => 'อนุมัติและบันทึกไฟล์ตอบกลับ';

  @override
  String get reqNotNow => 'ไว้ทีหลัง';

  @override
  String get reqAnswerTitle => 'บันทึกไฟล์ตอบกลับแล้ว';

  @override
  String get reqAnswerLead =>
      'ส่งไฟล์ตอบกลับนี้คืนให้ผู้รับ กระเป๋าเงินนั้นจะทำการชำระเงินให้เสร็จและส่งเข้าเครือข่าย';

  @override
  String get reqFileAlreadyPaid => 'ใบแจ้งหนี้นี้ชำระแล้ว';

  @override
  String get reqFileEnded => 'ใบแจ้งหนี้นี้สิ้นสุดแล้ว';

  @override
  String slateIncomingRequestAnswer(String amount) {
    return 'การตอบกลับใบแจ้งหนี้ $amount';
  }

  @override
  String get reqAnswerUnknown =>
      'นี่เป็นคำตอบของใบแจ้งหนี้ที่กระเป๋าเงินนี้ไม่มีแล้ว';

  @override
  String get deskInvIssuerAnother => 'ใบแจ้งหนี้อีกรายการ';

  @override
  String get deskImpOpenAnother => 'เปิดไฟล์อื่น';

  @override
  String get deskInvIssuerToAnyone => 'ใบแจ้งหนี้ถึงใครก็ได้ที่มีไฟล์';

  @override
  String deskOnbImportRelayTitle(String name) {
    return 'เซิร์ฟเวอร์ Epicbox สำหรับ $name';
  }

  @override
  String deskOnbImportRelayLead(String old) {
    return 'แอปเดิมรับผ่าน $old';
  }

  @override
  String deskOnbImportRelayKeep(String old) {
    return 'ใช้ $old ต่อไป';
  }

  @override
  String get deskOnbImportRelayKeepHint =>
      'ที่อยู่เดิม เซิร์ฟเวอร์จะถูกเพิ่มในรายการ Epicbox';

  @override
  String deskOnbImportRelayApp(String current) {
    return 'ใช้ $current';
  }

  @override
  String get deskOnbImportRelayAppHint => 'กระเป๋าเงินจะได้ที่อยู่ใหม่';

  @override
  String get deskOnbImportUnlockOld => 'ปลดล็อกด้วยรหัสผ่านเดิม';

  @override
  String get deskOnbImportUnlockNew =>
      'ปลดล็อกด้วยรหัสผ่านใหม่ที่ตั้งไว้ที่นี่';

  @override
  String get deskOnbWelcomeOtherApps =>
      'มาจาก Stack Wallet หรือ Epic Pay: กู้คืนด้วยวลีกู้คืน';

  @override
  String get deskOnbImportCloseFirstWindows =>
      'ปิด Epic Wallet รุ่นเก่าก่อนนำเข้า บน Windows ตรวจไม่ได้ว่ายังเปิดอยู่หรือไม่';

  @override
  String get deskSetRecvEpicboxOwnHint =>
      'กระเป๋าเงินนี้มีเซิร์ฟเวอร์ Epicbox ของตัวเองที่เก็บไว้จากแอปเดิม การเปลี่ยนที่นี่มีผลกับกระเป๋าเงินนี้เท่านั้น';

  @override
  String get deskErrRestoreScanRequired =>
      'การกู้คืนยังไม่เสร็จ เมื่อสแกนบล็อกเชนเสร็จจึงรับและส่งได้';

  @override
  String get deskSetupSkip => 'ข้ามการตั้งค่า';

  @override
  String get deskOvRestoreTitle => 'การกู้คืนยังไม่เสร็จ';

  @override
  String get deskOvRestoreRunning =>
      'กำลังค้นหาเหรียญของกระเป๋าเงินนี้บนบล็อกเชน EPIC ที่ได้รับจะแสดงเมื่อพบ เมื่อสแกนเสร็จจึงรับและส่งได้';

  @override
  String deskOvRestoreAfterHeight(String height) {
    return 'เหรียญหลังบล็อก $height เข้ามาแล้ว ยังตรวจสอบบล็อกก่อนหน้าอยู่ เมื่อเสร็จจึงส่งและรับได้';
  }

  @override
  String get deskOvRestoreWaiting => 'การสแกนรอเครือข่าย';

  @override
  String get deskOvRestoreFailed =>
      'การสแกนหยุดก่อนจบ รับและส่งไม่ได้จนกว่าจะสแกนเสร็จ';

  @override
  String get deskOvRestoreProgress => 'ความคืบหน้าการสแกนกู้คืน';

  @override
  String get deskSetRescanRestoreRunning =>
      'กำลังสแกนกู้คืน ตรวจยอดใหม่ได้เมื่อสแกนเสร็จ';

  @override
  String get deskSetRescanStartHeading => 'เริ่มจากตรงไหน';

  @override
  String get deskOnbForgotLink => 'ลืมรหัสผ่าน?';

  @override
  String get deskOnbForgotTitle => 'ตั้งรหัสผ่านใหม่';

  @override
  String deskOnbForgotLead(String name) {
    return 'วลีกู้คืนของ $name ใช้แทนรหัสผ่านได้ ประวัติ โน้ต และป้ายกำกับยังอยู่ ไม่ต้องสแกน';
  }

  @override
  String get deskOnbForgotPasswordLead =>
      'วลีถูกต้อง เลือกรหัสผ่านใหม่สำหรับปลดล็อกกระเป๋าเงินนี้บนคอมพิวเตอร์เครื่องนี้';

  @override
  String get deskOnbForgotSet => 'ตั้งรหัสผ่าน';

  @override
  String deskOnbForgotOtherWallet(String name) {
    return 'วลีนี้เป็นของกระเป๋าเงินอื่น ไม่ใช่ $name ไม่มีสิ่งใดเปลี่ยนแปลง';
  }

  @override
  String get deskOnbSameNewPassword => 'ตั้งรหัสผ่านใหม่';

  @override
  String get deskOvRestoredImportTitle => 'กู้คืนกระเป๋าเงินแล้ว';

  @override
  String get deskOvRestoredImportBody =>
      'ยอดคงเหลือกลับมาแล้ว ไฟล์ข้อมูลกระเป๋าเงินของกระเป๋าเงินนี้จะนำประวัติ ผู้ติดต่อ ใบแจ้งหนี้ และการตั้งค่ากลับมา';

  @override
  String get deskOvRestoredImportButton => 'นำเข้าข้อมูลกระเป๋าเงิน';

  @override
  String get deskOvRestoredImportLater =>
      'ทำทีหลังได้ที่ การตั้งค่า › กระเป๋าเงิน › สำรองข้อมูล';

  @override
  String get deskOnbForgotNoCheck =>
      'ไฟล์ของกระเป๋าเงินนี้ยืนยันวลีไม่ได้ รหัสผ่านจึงยังเหมือนเดิม';

  @override
  String deskOnbForgotRestoreHint(String name) {
    return 'ให้กู้คืนจากวลีแทน: $name จะออกจากรายการ และไฟล์ยังอยู่บนคอมพิวเตอร์เครื่องนี้';
  }

  @override
  String get deskOnbForgotRestoreInstead => 'กู้คืนจากวลี';

  @override
  String get qrShowTitleRequest => 'ใบแจ้งหนี้';

  @override
  String get qrHiddenBodyRequest =>
      'ใครสแกนก็ชำระใบแจ้งหนี้นี้ได้ แสดงให้ผู้จ่ายเท่านั้น';

  @override
  String get qrStatusRequestHidden => 'แสดงสิ่งนี้ให้ผู้จ่าย';

  @override
  String get qrStatusRequestShowing =>
      'รอผู้จ่ายสแกนและอนุมัติ จากนั้นสแกนคำตอบ';

  @override
  String qrSemanticsRequest(String state) {
    return 'โค้ด QR ของใบแจ้งหนี้, $state';
  }

  @override
  String get qrHiddenBodyPaid =>
      'แสดงให้อุปกรณ์ที่ขอการชำระเงิน เฉพาะกระเป๋าเงินนั้นเท่านั้นที่ใช้ได้';

  @override
  String get qrStatusPaidHidden => 'แสดงสิ่งนี้ให้ผู้ที่ขอ';

  @override
  String get qrStatusPaidShowing => 'รอผู้รับสแกนและส่งเข้าเครือข่าย';

  @override
  String get qrStatusPaid => 'ชำระแล้ว';

  @override
  String get receiveQrRequest => 'ระบุจำนวนที่ขอ';

  @override
  String get reqQrPaidTitle => 'ชำระแล้ว';

  @override
  String reqQrPaidHeadline(String amount) {
    return 'ชำระ $amount แล้วและส่งเข้าเครือข่ายแล้ว';
  }

  @override
  String get reqQrNew => 'ใบแจ้งหนี้ใหม่';

  @override
  String get reqQrAlreadyPaid =>
      'ใบแจ้งหนี้นี้ชำระแล้ว ไม่มีสิ่งใดถูกหักจากกระเป๋าเงินนี้: การชำระเงินครั้งที่สองจะถูกล็อกจนกว่าผู้จ่ายจะยกเลิกในประวัติ หรือหมดอายุหลังหนึ่งวัน';

  @override
  String get reqFromQrTitle => 'ใบแจ้งหนี้จากโค้ด QR';

  @override
  String get reqFromQrWarn =>
      'ไม่ได้มาจากผู้ติดต่อที่จับคู่แล้ว ไม่มีข้อมูลในโค้ดว่าใครสร้าง ชำระให้เฉพาะคนหรือร้านที่อยู่ตรงหน้าคุณ และตรวจสอบจำนวน';

  @override
  String get reqApproveShowAnswer => 'อนุมัติและแสดงคำตอบ';

  @override
  String get reqQrAnswerTitle => 'อนุมัติแล้ว';

  @override
  String get reqQrAnswerLead =>
      'ผู้รับจะสแกนคำตอบและส่งการชำระเงินเข้าเครือข่าย ระหว่างนั้นจะรออยู่ในประวัติเป็น “รอผู้รับ”';

  @override
  String get reqExpired =>
      'ใบแจ้งหนี้นี้หมดอายุแล้ว ขอใบแจ้งหนี้ใหม่ ไม่มีการชำระเงิน';

  @override
  String get reqOtherChain =>
      'ใบแจ้งหนี้นี้เป็นของเครือข่าย Epic อื่น หรือกำหนดเวลาไม่ตรงกับเครือข่ายนี้ ไม่มีการชำระเงิน';

  @override
  String get reqQrWrongReply =>
      'คำตอบนี้เป็นของใบแจ้งหนี้อื่น สแกนคำตอบของใบแจ้งหนี้นี้';

  @override
  String get reqAnswerWaitingHelp =>
      'หากสแกนไม่สำเร็จ ให้แสดงคำตอบอีกครั้ง ไม่มีการจ่ายซ้ำ หากไม่มีการส่งเข้าเครือข่าย ให้กู้คืนเหรียญ';

  @override
  String get backupFileHolds =>
      'เก็บประวัติการชำระเงิน ผู้ติดต่อ ใบแจ้งหนี้ และการตั้งค่าของกระเป๋าเงินนี้ ถึงปัจจุบัน';

  @override
  String get backupFileRestoreOrder =>
      'การกู้คืน: ใส่วลีกู้คืนก่อน แล้วจึงนำเข้าไฟล์นี้';

  @override
  String backupRestoredSummary(String items) {
    return 'นำเข้าแล้ว: $items';
  }

  @override
  String get backupListSeparator => ', ';

  @override
  String get backupListLastSeparator => ' และ ';

  @override
  String backupRestoredPayments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'การชำระเงิน $n รายการ',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredNotes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'โน้ต $n รายการ',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredLabels(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ป้ายกำกับ $n รายการ',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredContacts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ผู้ติดต่อ $n ราย',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredStars(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ผู้ติดต่อติดดาว $n ราย',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredPairings(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'การจับคู่ $n รายการ',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredInvoices(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ใบแจ้งหนี้ $n ใบ',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoredSettings => 'การตั้งค่า';

  @override
  String get backupRestoredWalletName => 'ชื่อกระเป๋าเงิน';

  @override
  String backupRestoredAlreadyHere(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n รายการมีอยู่ที่นี่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String get backupSettingsTitle => 'ใช้การตั้งค่าจากไฟล์นี้ไหม?';

  @override
  String backupSettingsBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'การตั้งค่าที่นี่ $n รายการต่างจากไฟล์',
    );
    return '$_temp0 ส่วนที่เหลือของไฟล์นำเข้าแล้ว';
  }

  @override
  String get backupSettingsUseBackup => 'ใช้ของไฟล์';

  @override
  String get backupSettingsKeepMine => 'คงค่าปัจจุบัน';

  @override
  String get deskEpicboxBlockedWord => 'ถูกบล็อก';

  @override
  String get deskSlotHelp => 'ความช่วยเหลือ';

  @override
  String get deskSlotScanning => 'กำลังสแกนบล็อกเชน';

  @override
  String get deskSlotScanWaits => 'การสแกนรอเครือข่าย';

  @override
  String get deskSlotScanStopped => 'การสแกนหยุดแล้ว';

  @override
  String get deskSlotTryAgain => 'ลองอีกครั้ง';

  @override
  String get deskSlotSending => 'กำลังส่งการชำระเงิน';

  @override
  String get deskSlotPaymentOut => 'การชำระเงินอยู่ระหว่างทาง';

  @override
  String get deskSlotPaymentIn => 'การชำระเงินกำลังเข้ามา';

  @override
  String get deskSlotPaymentsOut => 'การชำระเงินที่อยู่ระหว่างทาง';

  @override
  String get deskSlotPaymentsMoving => 'กำลังยืนยันการชำระเงิน';

  @override
  String deskSlotOf(String done, String needed) {
    return '$done จาก $needed';
  }

  @override
  String get deskSlotWaitingBlock => 'รอบล็อก';

  @override
  String get deskSlotNodeStarting => 'โหนดในเครื่องกำลังเริ่ม';

  @override
  String get deskSlotNodeSyncing => 'โหนดในเครื่องกำลังซิงค์';

  @override
  String get deskSlotOpenRecheck => 'เปิด ตรวจยอดใหม่';

  @override
  String get deskSlotOpenSend => 'เปิด ส่ง';

  @override
  String get deskSlotOpenActivity => 'เปิดในประวัติ';

  @override
  String deskBarMenu(String app) {
    return 'เมนู $app';
  }

  @override
  String get deskBarLock => 'ล็อกกระเป๋าเงิน';

  @override
  String get deskBarShortcuts => 'แป้นพิมพ์ลัด';

  @override
  String deskBarAbout(String app) {
    return 'เกี่ยวกับ $app';
  }

  @override
  String get deskBarQuit => 'ออก';

  @override
  String get deskBarWalletsHere => 'กระเป๋าเงินในคอมพิวเตอร์เครื่องนี้';

  @override
  String get deskBarAddWallet => 'เพิ่มกระเป๋าเงิน';

  @override
  String get deskBarWalletSettings => 'การตั้งค่ากระเป๋าเงิน';

  @override
  String get deskBarStatus => 'สถานะการเชื่อมต่อ';

  @override
  String get deskBarMinimise => 'ย่อ';

  @override
  String get deskBarMaximise => 'ขยายเต็มจอ';

  @override
  String get deskBarRestore => 'คืนขนาด';

  @override
  String get deskBarClose => 'ปิด';

  @override
  String get deskBarSendRunningTitle => 'กำลังส่งการชำระเงินอยู่';

  @override
  String get deskBarSendRunningBody =>
      'หากปิดตอนนี้ จะไม่ทราบผลของการชำระเงิน กระเป๋าเงินปิดเองได้เมื่อส่งการชำระเงินแล้ว';

  @override
  String get deskBarKeepOpen => 'เปิดไว้';

  @override
  String get deskBarCloseAfterSend => 'ปิดเมื่อเสร็จ';

  @override
  String get deskBarClosesAfterSend => 'จะปิดเมื่อส่งการชำระเงินแล้ว';

  @override
  String get deskBarClosing => 'กำลังปิด';

  @override
  String get deskBarKeyBack => 'ย้อนกลับ';

  @override
  String get deskBarKeyForward => 'ไปข้างหน้า';

  @override
  String get deskBarKeyClose => 'ปิดเมนูหรือกล่องโต้ตอบ';

  @override
  String get deskBarKeySubmit => 'ทำคำสั่งหลักของแบบฟอร์ม';

  @override
  String get deskBarKeyList => 'รายการนี้';

  @override
  String get deskBarCopyBuild => 'คัดลอกข้อมูลบิลด์';

  @override
  String get deskBarKeyMenu => 'เปิดเมนูแอป';

  @override
  String get txDetailsCancelNotPostedBody =>
      'การชำระเงินนี้ยังอาจสำเร็จได้ในภายหลัง';

  @override
  String get cancelMoreInHelp => 'การยกเลิกทำงานอย่างไร';

  @override
  String deskTxCancelNotPostedBody(String amount, String who) {
    return '$amount EPIC ถึง $who การชำระเงินนี้ยังอาจสำเร็จได้ในภายหลัง';
  }

  @override
  String get deskOnbWalletNameEdit => 'แก้ไขชื่อกระเป๋าเงิน';

  @override
  String get deskOnbWalletNameField => 'ชื่อกระเป๋าเงิน';

  @override
  String deskOnbWalletNameIs(String name) {
    return 'ชื่อกระเป๋าเงิน: $name';
  }

  @override
  String sendTurnOnMethod(String method) {
    return 'เปิด $method';
  }

  @override
  String get reqPickContactOrMethod => 'เลือกผู้ติดต่อหรือวิธี';

  @override
  String deskOnbUnlockOpened(String when) {
    return 'เปิดล่าสุด $when';
  }

  @override
  String get deskOwnYourNode => 'โหนดของตัวเอง';

  @override
  String deskOwnLabel(String where) {
    return 'โหนดของตัวเอง · $where';
  }

  @override
  String get deskOwnClassThisComputer => 'คอมพิวเตอร์เครื่องนี้';

  @override
  String get deskOwnClassHome => 'เครือข่ายในบ้าน';

  @override
  String get deskOwnClassVpn => 'VPN';

  @override
  String get deskOwnFactMempool => 'Mempool';

  @override
  String get deskOwnPoolEmpty => 'ว่าง';

  @override
  String deskOwnPoolWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'รอ $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String deskOwnSourceSite(String site) {
    return 'ถามโดยตรงทุก 15 วินาที · ความสูงล่าสุดจาก $site';
  }

  @override
  String deskOwnSourceNodes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ถามโดยตรงทุก 15 วินาที · ความสูงล่าสุดจากโหนดสาธารณะ $count โหนด',
    );
    return '$_temp0';
  }

  @override
  String get deskOwnSourceNone =>
      'ถามโดยตรงทุก 15 วินาที · ไม่มีความสูงของเครือข่ายให้เปรียบเทียบ';

  @override
  String get deskOwnSyncingLine =>
      'จนกว่าจะซิงค์เสร็จ กระเป๋าเงินส่งหรือรับผ่านโหนดนี้ไม่ได้';

  @override
  String get deskOwnAccess => 'สิทธิ์เจ้าของ';

  @override
  String get deskOwnAccessHint =>
      'เมื่อมีรหัสลับเจ้าของของโหนด หน้านี้จะแสดงขั้นการซิงค์และ peer และแบน peer ได้ รหัสลับเก็บอยู่ในพวงกุญแจของคอมพิวเตอร์เครื่องนี้ ไม่อยู่ในการตั้งค่าหรือไฟล์ข้อมูลกระเป๋าเงิน';

  @override
  String get deskOwnAccessNotSet => 'ยังไม่ได้ตั้ง';

  @override
  String get deskOwnAccessOn => 'เพิ่มแล้ว';

  @override
  String deskOwnAccessRefused(String time) {
    return 'ถูกปฏิเสธตั้งแต่ $time';
  }

  @override
  String get deskOwnAccessRefusedBadge => 'ถูกปฏิเสธ';

  @override
  String get deskOwnAccessTor => 'ไม่ใช้ขณะเปิด Tor';

  @override
  String get deskOwnAccessNote =>
      'Peer และรายละเอียดการซิงค์มาจาก owner API ของโหนด';

  @override
  String get deskOwnAdd => 'เพิ่ม…';

  @override
  String get deskOwnUpdate => 'อัปเดต…';

  @override
  String get deskOwnRemove => 'ลบ';

  @override
  String get deskOwnAdded => 'เพิ่มสิทธิ์เจ้าของแล้ว';

  @override
  String get deskOwnRemoved => 'ลบสิทธิ์เจ้าของแล้ว';

  @override
  String deskOwnDlgTitle(String host) {
    return 'สิทธิ์เจ้าของสำหรับ $host';
  }

  @override
  String get deskOwnDlgWhere =>
      'รหัสลับคือบรรทัดแรกของไฟล์ .api_secret ในโฟลเดอร์ข้อมูลของโหนด (~/.epic/main บนคอมพิวเตอร์ของโหนด)';

  @override
  String get deskOwnDlgPaste => 'วางรหัสลับ';

  @override
  String get deskOwnDlgPick => 'เลือกไฟล์…';

  @override
  String deskOwnDlgFileRead(String file) {
    return 'อ่านจาก $file';
  }

  @override
  String get deskOwnDlgFileEmpty => 'ไฟล์นั้นไม่มีรหัสลับ';

  @override
  String get deskOwnDlgPlainTitle =>
      'รหัสลับจะส่งผ่านเครือข่ายในบ้านโดยไม่เข้ารหัส';

  @override
  String get deskOwnDlgPlainText =>
      'บนเครือข่ายที่ใช้ร่วมกัน ให้เข้าถึงโหนดผ่าน VPN หรือ https หรือใช้กระเป๋าเงินบนคอมพิวเตอร์ของโหนด';

  @override
  String get deskOwnDlgPlainAgain => 'ไม่ต้องแสดงอีกสำหรับโหนดนี้';

  @override
  String get deskOwnDlgRefused => 'โหนดปฏิเสธรหัสลับนี้';

  @override
  String get deskOwnDlgNoAnswer => 'โหนดไม่ตอบสนอง รหัสลับยังเก็บไว้';

  @override
  String get deskOwnDlgAdd => 'เพิ่ม';

  @override
  String get deskOwnDownTitle => 'โหนดของตัวเองไม่ตอบสนอง';

  @override
  String deskOwnDownText(String host) {
    return 'ระหว่างนี้กระเป๋าเงินใช้ $host และจะกลับมาเมื่อโหนดนี้ตอบสนองสองครั้งติดกัน';
  }

  @override
  String deskOwnUsingMeanwhile(String host) {
    return 'ระหว่างนี้ใช้ $host';
  }

  @override
  String deskOwnUsingUntilSynced(String host) {
    return 'ใช้ $host จนกว่าจะซิงค์เสร็จ';
  }

  @override
  String get deskOwnTryNow => 'ลองตอนนี้';

  @override
  String deskOwnUseForGood(String host) {
    return 'ใช้ $host ต่อ';
  }

  @override
  String get deskOwnSyncTitle => 'ใช้โหนดสาธารณะจนกว่าโหนดนี้จะซิงค์เสร็จไหม?';

  @override
  String deskOwnSyncText(String host) {
    return '$host ใช้แทนได้จนกว่าโหนดนี้จะซิงค์เสร็จ';
  }

  @override
  String get deskOwnWaitForMine => 'รอโหนดนี้';

  @override
  String deskOwnSyncUsingTitle(String host) {
    return 'ใช้ $host จนกว่าโหนดนี้จะซิงค์เสร็จ';
  }

  @override
  String get deskOwnSyncUsingText =>
      'กระเป๋าเงินจะกลับมาเมื่อโหนดนี้รับธุรกรรมได้';

  @override
  String get deskOwnMine => 'โหนดของตัวเอง';

  @override
  String deskOwnMineHint(String site) {
    return 'ถามโหนดโดยตรงแทน $site และให้เพิ่มสิทธิ์เจ้าของได้ สำหรับโหนดที่คุณดูแลเอง';
  }

  @override
  String get deskOwnSlotSyncing => 'โหนดของตัวเองกำลังซิงค์';

  @override
  String ownNodeLabel(String where) {
    return 'โหนดของตัวเอง · $where';
  }

  @override
  String get ownNodeThisPhone => 'อุปกรณ์นี้';

  @override
  String get ownNodeHome => 'เครือข่ายในบ้าน';

  @override
  String get ownNodeVpn => 'VPN';

  @override
  String get ownNodeSynced => 'ซิงค์แล้ว';

  @override
  String get ownNodeSyncing => 'กำลังซิงค์';

  @override
  String get ownNodeBehind => 'ตามหลัง';

  @override
  String get ownNodeFactBehind => 'ตามหลัง';

  @override
  String get ownNodeFactLatency => 'เวลาตอบสนอง';

  @override
  String get ownNodeFactAccepts => 'รับธุรกรรม';

  @override
  String get ownNodeFactMempool => 'Mempool';

  @override
  String get ownNodeYes => 'ใช่';

  @override
  String get ownNodeNotYet => 'ยัง';

  @override
  String get ownNodeUnknown => 'ไม่ทราบ';

  @override
  String get ownNodePoolEmpty => 'ว่าง';

  @override
  String ownNodePoolWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'รอ $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String get ownNodeAskedDirectly => 'ถามโดยตรงจากอุปกรณ์นี้ทุก 15 วินาที';

  @override
  String get deskConExportDo => 'ส่งออก';

  @override
  String get deskSetAboutDownloadPage => 'หน้าดาวน์โหลด';

  @override
  String get deskUpdManual => 'แอปชุดนี้ติดตั้งอัปเดตเองไม่ได้';

  @override
  String get deskUpdDownloadInstall => 'ดาวน์โหลดและติดตั้ง';

  @override
  String get deskUpdReadyTitle => 'รีสตาร์ทเพื่ออัปเดต';

  @override
  String get deskUpdReadyBody => 'กระเป๋าเงินจะล็อก แล้วแอปจะเปิดใหม่';

  @override
  String get deskUpdRestartNow => 'รีสตาร์ทตอนนี้';

  @override
  String get deskUpdLater => 'ภายหลัง';

  @override
  String get sendTorNotInVersion => 'เวอร์ชันนี้ส่งไปยังที่อยู่ Tor ไม่ได้';

  @override
  String get methodSendDirectLineNoTor => 'กระเป๋าเงินของผู้รับต้องเปิดอยู่';

  @override
  String get contactsAddressInvalidAnyNoTor =>
      'ที่อยู่ไม่ถูกต้อง ใช้ที่อยู่ Epicbox (es5x…@เซิร์ฟเวอร์) ที่อยู่ลิงก์ (https://…) หรือลิงก์ epic1 (epic:epic1…)';

  @override
  String get handshakeLink1NoTor =>
      'กระเป๋าเงินนี้ส่งการชำระเงินตรงไปยังกระเป๋าเงินของผู้รับผ่านอินเทอร์เน็ต เหรียญถูกล็อก';

  @override
  String get tourPhoneWalletTextNoTor =>
      'ยอดคงเหลือ พร้อมการส่งและการรับ สถานะที่มุมขวาบนแสดงการเชื่อมต่อ แตะเพื่อดูโหนดและกล่องข้อความ การชำระเงินล่าสุดอยู่ด้านล่าง';

  @override
  String deskNoTorSetTxDirectHint(String port) {
    return 'จ่ายและรับชำระจากกระเป๋าเงินถึงกระเป๋าเงินที่ที่อยู่เว็บ (http://host:$port) โดยไม่มีเซิร์ฟเวอร์คั่นกลาง กระเป๋าเงินทั้งสองต้องเปิดอยู่ เพิ่ม ลิงก์ · HTTP ใน ส่ง และเพิ่มที่อยู่ของวิธีนี้ใน รับ ทุกกระเป๋าเงิน';
  }

  @override
  String get deskNoTorTxDetailsFromBad => 'ใช้ที่อยู่ Epicbox หรือ http(s)';

  @override
  String get errorInputsSpentElsewhere =>
      'โหนดแสดงว่าเหรียญเหล่านี้ถูกใช้ไปแล้ว และอุปกรณ์นี้ไม่ได้ใช้ เป็นไปได้มากว่าอุปกรณ์อื่นที่มีกระเป๋าเงินนี้ใช้ไป';

  @override
  String get errorInputsReorged =>
      'บล็อกล่าสุดในเครือข่ายถูกแทนที่ การชำระเงินของคุณจะสำเร็จเมื่อได้รับการยืนยันอีกครั้ง โดยปกติภายในไม่กี่นาที';

  @override
  String get errorSlateTooLarge =>
      'เอาต์พุตมากเกินไปสำหรับธุรกรรมเดียว รวมเอาต์พุตด้วยปุ่ม รวม ในหน้าเอาต์พุต แล้วส่งอีกครั้ง';

  @override
  String get errorRecoveryOpen => 'กำลังกู้คืนการชำระเงินนี้อยู่แล้ว';

  @override
  String get errorNotRecoverable =>
      'การชำระเงินนี้กู้คืนไม่ได้แล้ว อาจอยู่บนเครือข่ายแล้ว';

  @override
  String get recoverNotNowRequest =>
      'ยังกู้คืนเหรียญตอนนี้ไม่ได้ หากการชำระเงินไม่สำเร็จ เหรียญจะกลับเข้ายอดคงเหลือเมื่อการชำระเงินหมดอายุ';

  @override
  String get errorResendRecovered =>
      'เริ่มกู้คืนเหรียญของการชำระเงินนี้แล้ว จึงจะไม่ส่งซ้ำ';

  @override
  String get errorOnChain =>
      'เครือข่ายมีการชำระเงินนี้อยู่ในบล็อกแล้ว จะแสดงว่ายืนยันแล้วหลังการรีเฟรชครั้งถัดไป';

  @override
  String get errorInPool =>
      'เครือข่ายยังมีการชำระเงินนี้อยู่ อาจได้รับการยืนยัน ลองอีกครั้งในอีกไม่กี่นาที';

  @override
  String get errorNeedsSpendBack =>
      'อีกฝ่ายยังอาจทำการชำระเงินนี้ให้เสร็จได้ ยกเลิกได้โดยส่งเหรียญกลับมายังกระเป๋าเงินนี้เท่านั้น ซึ่งมีค่าธรรมเนียม';

  @override
  String get errorPoolUnread => 'โหนดไม่ตอบ ไม่มีการเปลี่ยนแปลงใด';

  @override
  String get errorNotPosted =>
      'บันทึกการชำระเงินแล้ว แต่โหนดไม่รับ กระเป๋าเงินจะส่งเข้าเครือข่ายอีกครั้งในการรีเฟรชครั้งถัดไป';

  @override
  String get cancelAlreadyCancelled => 'การชำระเงินนี้ถูกยกเลิกไปแล้ว';

  @override
  String get cancelSpentElsewhere =>
      'ยกเลิกการชำระเงินแล้ว เหรียญของรายการนี้ถูกใช้ไปแล้วจากอุปกรณ์อื่นที่ใช้วลีกู้คืนเดียวกัน';

  @override
  String scanOnNetwork(String amount) {
    return 'ยอดคงเหลือบนเครือข่าย: $amount';
  }

  @override
  String get scanUndecided =>
      'สอบถามโหนดเกี่ยวกับการชำระเงินบางรายการไม่ได้ สแกนอีกครั้ง';

  @override
  String get scanOpenTitle => 'การชำระเงินที่ยังไม่ยืนยัน';

  @override
  String scanCountsChange(String amount) {
    return 'นับเงินทอน $amount';
  }

  @override
  String scanLocks(String amount) {
    return 'ล็อก $amount';
  }

  @override
  String get scanStatusOpen => 'ยังเปิดอยู่';

  @override
  String get scanStatusCancelled => 'ยกเลิกแล้ว';

  @override
  String get scanStatusConfirmed => 'ยืนยันแล้ว';

  @override
  String get scanStatusSpendingBack => 'กำลังย้ายเหรียญกลับ';

  @override
  String scanStatusKept(String reason) {
    return 'คงไว้: $reason';
  }

  @override
  String get scanKeptInPool => 'เครือข่ายยังมีอยู่';

  @override
  String get scanKeptPoolUnread => 'โหนดไม่ตอบ';

  @override
  String get scanKeptNodeUnread => 'สอบถามโหนดไม่ได้';

  @override
  String get scanKeptRecoveryOpen => 'กำลังย้ายเหรียญกลับ';

  @override
  String get scanKeptSpendBackRefused => 'โหนดปฏิเสธการย้ายเหรียญกลับ';

  @override
  String get scanKeptSpendBackFailed => 'ย้ายเหรียญกลับไม่ได้';

  @override
  String get scanKeptChanged => 'มีการเปลี่ยนแปลงระหว่างสแกน';

  @override
  String scanPaymentFallback(String id) {
    return 'การชำระเงิน $id';
  }

  @override
  String get deskErrInputsSpentElsewhere =>
      'โหนดแสดงว่าเหรียญเหล่านี้ถูกใช้ไปแล้ว และกระเป๋าเงินนี้ไม่ได้ใช้ เป็นไปได้มากว่ากระเป๋าเงินอื่นที่ใช้วลีกู้คืนเดียวกันใช้ไป';

  @override
  String get slAddedByYou => 'คุณเพิ่มเอง';

  @override
  String slCount(int n, int limit) {
    return '$n จาก $limit';
  }

  @override
  String get slKeepOne => 'ต้องเลือกอย่างน้อยหนึ่งรายการ';

  @override
  String get slResetDefaults => 'คืนค่าเริ่มต้น';

  @override
  String get slReset => 'คืนค่าเริ่มต้นแล้ว';

  @override
  String get txSentFromOtherWallet => 'ชำระจากอุปกรณ์อื่น';

  @override
  String txSpokenSentFromOtherWallet(String amount) {
    return 'ชำระจากอุปกรณ์อื่น $amount';
  }

  @override
  String get txDetailsOtherWallet =>
      'ชำระจากอุปกรณ์อื่นที่ใช้วลีกู้คืนนี้ จำนวนนี้รวมค่าธรรมเนียมแล้ว';

  @override
  String get txSentFromOtherWalletUnverified =>
      'ชำระจากอุปกรณ์อื่น · ยังไม่ตรวจสอบ';

  @override
  String get txDetailsUnverified =>
      'ยังไม่ตรวจสอบ: ตอนนี้มีเพียงโหนดที่รายงานเรื่องนี้ ใช้ ตรวจยอดใหม่ เพื่อยืนยัน';

  @override
  String get txDetailsFeeInAmount => 'รวมอยู่ในจำนวนแล้ว';

  @override
  String get txReceivedByOtherWallet => 'รับบนอุปกรณ์อื่น';

  @override
  String txSpokenReceivedByOtherWallet(String amount) {
    return 'รับบนอุปกรณ์อื่น $amount';
  }

  @override
  String get txDetailsOtherWalletIn => 'ได้รับบนอุปกรณ์อื่นที่ใช้วลีกู้คืนนี้';

  @override
  String get expLinkedDevices => 'อุปกรณ์ที่เชื่อมโยง';

  @override
  String get expLinkedDevicesHint =>
      'กระเป๋าเงินนี้บนสองอุปกรณ์: แต่ละเครื่องแสดงการชำระเงินของอีกเครื่อง ฟีเจอร์ทดลอง';

  @override
  String get devicesThisPhone => 'มือถือ';

  @override
  String get devicesThisComputer => 'คอมพิวเตอร์';

  @override
  String get devicesSeenNow => 'พบล่าสุดเมื่อสักครู่';

  @override
  String devicesSeenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'พบล่าสุด $count นาทีที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String devicesSeenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'พบล่าสุด $count ชั่วโมงที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String devicesSeenDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'พบล่าสุด $count วันที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String get devicesNotSeen => 'ยังไม่พบ';

  @override
  String get devicesThisDevice => 'อุปกรณ์นี้';

  @override
  String get devicesOthers => 'อุปกรณ์ที่เชื่อมโยง';

  @override
  String get devicesEmpty =>
      'ตั้งค่ากระเป๋าเงินนี้บนอุปกรณ์อีกเครื่องด้วยวลีกู้คืนเดียวกัน แล้วเชื่อมโยงทั้งสองที่นี่';

  @override
  String get devicesEmptyLine =>
      'หากต้องการใช้กระเป๋าเงินนี้บนอุปกรณ์เครื่องที่สอง ให้ตั้งค่าที่นั่นด้วยวลีกู้คืนเดียวกัน แล้วเชื่อมโยงทั้งสองเครื่องที่นี่ จากนั้นทั้งสองเครื่องจะแสดงทุกการชำระเงิน';

  @override
  String get devicesLink => 'เชื่อมโยงอุปกรณ์';

  @override
  String get devicesServers => 'เซิร์ฟเวอร์';

  @override
  String get devicesPause => 'หยุดแชร์ชั่วคราว';

  @override
  String get devicesPauseHint =>
      'ระหว่างหยุดชั่วคราว การชำระเงินใหม่จากเครื่องหนึ่งจะไม่แสดงบนอีกเครื่อง โหมดโหนดเท่านั้นและโหมดสวิตช์ฉุกเฉินก็หยุดเช่นกัน';

  @override
  String get devicesPauseInfo =>
      'การชำระเงินที่ทำระหว่างหยุดชั่วคราวจะแสดงบนอีกเครื่องเมื่อเปิดแชร์อีกครั้ง หากเปิดภายใน 7 วัน';

  @override
  String get devicesHeld => 'พักไว้';

  @override
  String devicesHeldBy(String name) {
    return 'สำหรับการชำระเงินบน $name';
  }

  @override
  String get devicesRelease => 'ปล่อย';

  @override
  String get txDeviceRelease => 'ปล่อย';

  @override
  String get devicesReleaseTitle => 'ปล่อยจำนวนนี้ไหม?';

  @override
  String devicesReleaseBody(String name) {
    return '$name อาจยังทำการชำระเงินนี้ให้เสร็จ ถ้าเป็นอย่างนั้น การชำระเงินที่ทำที่นี่ด้วยเงินนี้จะไม่สำเร็จ แต่ไม่มีอะไรสูญหาย มีผลกับอุปกรณ์นี้เท่านั้น';
  }

  @override
  String get devicesReleased => 'ปล่อยบนอุปกรณ์นี้แล้ว';

  @override
  String get devicesRename => 'เปลี่ยนชื่อ';

  @override
  String get devicesNameLabel => 'ชื่อ';

  @override
  String get devicesRemove => 'นำออก';

  @override
  String devicesRemoveTitle(String name) {
    return 'นำ $name ออกไหม?';
  }

  @override
  String devicesRemoveBody(String name) {
    return 'อุปกรณ์นี้และ $name จะหยุดแชร์การชำระเงิน $name ยังมีกระเป๋าเงินและจ่ายเงินจากกระเป๋าเงินได้ ถ้าอุปกรณ์นั้นหายหรืออยู่ในมือคนอื่น ให้ย้ายเงินไปยังกระเป๋าเงินใหม่';
  }

  @override
  String devicesRemoved(String name) {
    return 'นำ $name ออกแล้ว';
  }

  @override
  String devicesRemovedBy(String name) {
    return '$name นำการเชื่อมโยงกับอุปกรณ์นี้ออกแล้ว';
  }

  @override
  String get devicesRemoving =>
      'กำลังนำออก… อุปกรณ์อีกเครื่องจะได้รับแจ้งเมื่ออุปกรณ์นี้เชื่อมต่อเครือข่าย';

  @override
  String get devicesMoneyNote =>
      'การเชื่อมโยงไม่ได้จำกัดกระเป๋าเงินไว้เฉพาะสองอุปกรณ์นี้ อุปกรณ์ใดที่มีวลีกู้คืนก็จ่ายเงินจากกระเป๋าเงินนี้ได้';

  @override
  String get devicesLinkedLine =>
      'การชำระเงินที่ทำบนอุปกรณ์หนึ่งจะแสดงบนอีกเครื่อง';

  @override
  String get devicesUnsupported => 'เวอร์ชันนี้ยังเชื่อมโยงอุปกรณ์ไม่ได้';

  @override
  String get linkLead =>
      'บนอุปกรณ์อีกเครื่อง เปิด “การตั้งค่า › อุปกรณ์ที่เชื่อมโยง” แล้วเลือก “เชื่อมโยงอุปกรณ์”';

  @override
  String get linkShowLead =>
      'บนอุปกรณ์อีกเครื่อง เปิด “การตั้งค่า › อุปกรณ์ที่เชื่อมโยง” เลือก “เชื่อมโยงอุปกรณ์” แล้วสแกนโค้ด QR นี้';

  @override
  String get linkShow => 'แสดงโค้ด QR';

  @override
  String get linkScan => 'สแกนโค้ด QR';

  @override
  String get linkPaste => 'วางคำเชิญ';

  @override
  String get linkCopy => 'คัดลอกคำเชิญ';

  @override
  String linkExpires(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'คำเชิญใช้ได้อีก $count นาที',
    );
    return '$_temp0';
  }

  @override
  String get linkWaiting => 'กำลังรออุปกรณ์อีกเครื่อง…';

  @override
  String linkWaitingFor(String name) {
    return 'กำลังรอ $name…';
  }

  @override
  String get linkPasteLabel => 'คำเชิญ';

  @override
  String get linkGo => 'เชื่อมโยง';

  @override
  String get linkPicturesLabel => 'ภาพสี่ภาพ';

  @override
  String linkDone(String name) {
    return 'เชื่อมโยงกับ $name แล้ว';
  }

  @override
  String get linkFailedTitle => 'ไม่ได้เชื่อมโยง';

  @override
  String get linkFailInvalid => 'ไม่ใช่คำเชิญของอุปกรณ์';

  @override
  String get linkFailExpired => 'คำเชิญหมดเวลาแล้ว สร้างใหม่';

  @override
  String get linkFailNotFound => 'คำเชิญนี้ถูกใช้ไปแล้ว';

  @override
  String get linkFailOwn => 'คำเชิญนี้มาจากอุปกรณ์นี้ สแกนบนอีกเครื่อง';

  @override
  String get linkFailOtherWallet =>
      'อุปกรณ์ทั้งสองเปิดกระเป๋าเงินคนละใบอยู่ ทั้งสองเครื่องต้องใช้กระเป๋าเงินเดียวกันที่มีวลีกู้คืนเดียวกัน';

  @override
  String get linkFailOtherWalletCode =>
      'คำเชิญนี้มาจากกระเป๋าเงินอื่น ทั้งสองอุปกรณ์ต้องใช้กระเป๋าเงินเดียวกันที่มีวลีกู้คืนเดียวกัน';

  @override
  String get linkFailTooMany => 'มีอุปกรณ์เชื่อมโยงอยู่แล้ว นำออกก่อน';

  @override
  String get linkFailUnreachable => 'เข้าถึงอุปกรณ์อีกเครื่องไม่ได้';

  @override
  String txSentFromDevice(String device) {
    return 'ส่งจาก $device';
  }

  @override
  String sendHeldByDevice(String amount, String name) {
    return '$amount EPIC ถูกพักไว้ระหว่างที่ $name ทำการชำระเงิน';
  }

  @override
  String get offerLinkRestore =>
      'ใช้กระเป๋าเงินนี้บนอุปกรณ์อื่นด้วยไหม? เชื่อมโยงทั้งสองเครื่องเพื่อให้ทั้งสองแสดงทุกการชำระเงิน';

  @override
  String get offerLinkOtherWallet =>
      'ทำบนอุปกรณ์อีกเครื่องของคุณไหม? เชื่อมโยงทั้งสองเครื่องเพื่อให้ทั้งสองแสดงทุกการชำระเงินพร้อมรายละเอียด';

  @override
  String devicesReleasedRow(String name) {
    return 'ปล่อยที่นี่แล้ว · $name อาจยังส่งรายการนี้';
  }

  @override
  String get deskDevPausedOffline => 'หยุดชั่วคราวขณะที่ออฟไลน์เปิดอยู่';

  @override
  String deskDevHeldAmount(String amount) {
    return '$amount EPIC';
  }

  @override
  String get deskDevRenameThis => 'เปลี่ยนชื่อคอมพิวเตอร์เครื่องนี้';

  @override
  String deskDevRenameDevice(String name) {
    return 'เปลี่ยนชื่อ $name';
  }

  @override
  String get deskDevPasteLead => 'วางคำเชิญที่อุปกรณ์อีกเครื่องแสดง';

  @override
  String get deskDevMakingCode => 'กำลังสร้างคำเชิญ…';

  @override
  String get deskDevConnecting => 'กำลังเชื่อมต่อ…';

  @override
  String get deskDevTheOther => 'อุปกรณ์อีกเครื่อง';

  @override
  String get deskDevOfferReceived =>
      'รับบนอุปกรณ์อีกเครื่องของคุณไหม? เชื่อมโยงทั้งสองเครื่องเพื่อให้ทั้งสองแสดงทุกการชำระเงินพร้อมรายละเอียด';

  @override
  String devicesEndCancelled(String name) {
    return 'ยกเลิกบน $name';
  }

  @override
  String devicesEndFailed(String name) {
    return 'ไม่สำเร็จบน $name';
  }

  @override
  String devicesEndExpired(String name) {
    return 'หมดอายุบน $name';
  }

  @override
  String devicesEndLineCancelled(String name) {
    return '$name ยกเลิกการชำระเงินนี้ ไม่มีการจ่ายเงิน จำนวนนี้กลับมาใช้ได้อีกครั้ง';
  }

  @override
  String devicesEndLineExpired(String name) {
    return '$name ทำการชำระเงินนี้ไม่เสร็จทันเวลา จำนวนนี้กลับมาใช้ได้อีกครั้ง';
  }

  @override
  String devicesWhyNotDelivered(String name) {
    return '$name นำส่งรายการนี้ถึงผู้รับไม่ได้ จำนวนนี้กลับมาใช้ได้อีกครั้ง';
  }

  @override
  String get devicesWhyRefused =>
      'รายการนี้ไปไม่ถึงผู้รับ จำนวนนี้กลับมาใช้ได้อีกครั้ง';

  @override
  String get devicesWhyInputsSpent =>
      'เงินที่รายการนี้ใช้ถูกใช้ไปในการชำระเงินอื่นก่อนแล้ว';

  @override
  String devicesWhyOther(String name) {
    return '$name ทำรายการนี้ไม่สำเร็จ จำนวนนี้กลับมาใช้ได้อีกครั้ง';
  }

  @override
  String devicesStatusInfo(String name) {
    return 'สถานะนี้มาจาก $name สิ่งที่เครือข่ายยืนยันคือผลสุดท้าย';
  }

  @override
  String get syncHelpOtherDevice => 'อุปกรณ์อีกเครื่อง';

  @override
  String get syncHelpServer => 'อินเทอร์เน็ต';

  @override
  String get syncHelpChain => 'เครือข่าย';

  @override
  String get syncHelpStep1 => 'มีการชำระเงินบนอุปกรณ์นี้';

  @override
  String get syncHelpStep2 =>
      'การชำระเงินนั้นส่งไปยังอีกเครื่องแบบเข้ารหัส มีเพียงสองอุปกรณ์นี้เท่านั้นที่อ่านได้';

  @override
  String get syncHelpStep3 => 'อีกเครื่องแสดงการชำระเงินนั้น';

  @override
  String get syncHelpStep4 => 'เครือข่ายยืนยัน ทั้งสองเครื่องแสดงว่ายืนยันแล้ว';

  @override
  String get syncHelpDiagram =>
      'อุปกรณ์ที่เชื่อมโยงทำงานอย่างไร: การชำระเงินที่ทำบนอุปกรณ์นี้ส่งไปยังอีกเครื่องแบบเข้ารหัส อีกเครื่องแสดงการชำระเงินนั้น แล้วเครือข่ายยืนยัน';

  @override
  String get syncHelpStatus => 'สถานะปัจจุบัน';

  @override
  String get syncHelpPaused => 'หยุดแชร์ชั่วคราว';

  @override
  String get deskSetAdvConfirmations => 'การยืนยัน';

  @override
  String deskSetAdvConfirmationsHint(int byDefault, int min, int max) {
    return 'จำนวนบล็อกที่การชำระเงินที่ได้รับต้องรอก่อนที่เอาต์พุตจะใช้ได้ ค่าเริ่มต้นคือ $byDefault ตั้งได้ตั้งแต่ $min ถึง $max';
  }

  @override
  String get deskSetAdvConfirmationsDefault => 'ค่าเริ่มต้น';

  @override
  String deskSetAdvConfirmationsReset(int count) {
    return 'รีเซ็ตเป็น $count';
  }

  @override
  String get deskSetAdvConfirmationsFewer => 'ลดการยืนยัน';

  @override
  String get deskSetAdvConfirmationsMore => 'เพิ่มการยืนยัน';

  @override
  String get deskSetAdvConfirmationsLowNote =>
      'ยิ่งยืนยันน้อยยิ่งเร็ว แต่ปลอดภัยน้อยลง';

  @override
  String get deskSetAdvConfirmationsNotSaved => 'ไม่ได้เปลี่ยนการยืนยัน';

  @override
  String get deskSetPeersFirstSeenHint =>
      'เวลาที่แอปนี้เห็น peer เชื่อมต่อครั้งแรกในรอบนี้';

  @override
  String deskAppFirstScanProgress(int percent) {
    return 'กำลังสแกนบล็อกเชน · $percent%';
  }

  @override
  String deskAppFirstScanFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'พบ $countString เอาต์พุต',
    );
    return '$_temp0';
  }

  @override
  String get deskAppFirstScanShowLog => 'แสดงบันทึก';

  @override
  String get deskAppFirstScanHideLog => 'ซ่อนบันทึก';

  @override
  String deskNodeDurationDh(int days, int hours) {
    return '$days วัน $hours ชั่วโมง';
  }

  @override
  String deskNodeDurationH(int hours) {
    return '$hours ชั่วโมง';
  }

  @override
  String deskInvPayerAgoHoursOnly(int hours) {
    return '$hours ชั่วโมง';
  }

  @override
  String get slPlainHttpTitle => 'ใช้โหนดนี้โดยไม่เข้ารหัสไหม?';

  @override
  String slPlainHttpBody(String host) {
    return '$host อยู่ในช่วงที่อยู่ที่ใช้ร่วมกัน: tailnet ส่วนตัว (Tailscale) หรือเครือข่ายของผู้ให้บริการอินเทอร์เน็ต เมื่อใช้ http ที่ไม่เข้ารหัส ทุกคนในเครือข่ายนั้นอ่านได้ว่ากระเป๋าเงินถามอะไรจากโหนดนี้ เพิ่มเฉพาะเมื่อที่อยู่นี้อยู่ใน tailnet ที่คุณควบคุม';
  }

  @override
  String get slPlainHttpUse => 'ใช้โหนดนี้';

  @override
  String get deskOwnAccessOnPlain =>
      'เพิ่มแล้ว · ส่งไปยังโหนดโดยไม่เข้ารหัส (http) อ่านได้ในเครือข่ายนั้น';

  @override
  String get slSwitchFirst => 'สลับก่อน';

  @override
  String get contactPaymentsNone => 'ยังไม่มีการชำระเงินกับผู้ติดต่อนี้';

  @override
  String get contactPaymentsAll => 'การชำระเงินทั้งหมด';

  @override
  String restoreWordsAllOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ทั้ง $count คำถูกต้อง',
    );
    return '$_temp0';
  }

  @override
  String restoreWordsUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count คำไม่อยู่ในรายการ',
    );
    return '$_temp0';
  }

  @override
  String restoreWordNumber(int position) {
    return 'คำที่ $position';
  }

  @override
  String get deskActNoneUnderFilter => 'ไม่มีรายการในตัวกรองนี้';

  @override
  String get deskOvSendWaitsNode => 'การส่งจะดำเนินต่อเมื่อโหนดตอบสนอง';

  @override
  String get deskSetRescanRecheck => 'ตรวจใหม่';

  @override
  String get deskSetRescanRecheckAgain => 'ตรวจอีกครั้ง';

  @override
  String contactsImportAddsAddress(String name, String method, String address) {
    return '$name ได้ที่อยู่ $method: $address';
  }

  @override
  String get netStatusTurnOnHint =>
      'ปิดอยู่ เปิดได้ใน การตั้งค่า › การชำระเงิน';

  @override
  String get netStatusTurnOnHintNet =>
      'ปิดอยู่ เปิดได้ใน การตั้งค่า › เครือข่ายและความเป็นส่วนตัว';

  @override
  String get deskErrMacKeychain =>
      'macOS ไม่อนุญาตให้แอปอ่านข้อมูลที่บันทึกไว้ในพวงกุญแจ ออกจาก BT Wallet แล้วเปิดใหม่ หาก macOS ถาม ให้ใส่รหัสผ่านเข้าสู่ระบบของ Mac แล้วเลือก “อนุญาตเสมอ”';

  @override
  String get deskUpdOpenDmg => 'เปิดดิสก์อิมเมจ';

  @override
  String get deskUpdDmgHint =>
      'แอปจะปิดและดิสก์อิมเมจจะเปิดขึ้น: ลาก BT Wallet ไปไว้ในโฟลเดอร์แอปพลิเคชันแทนที่เวอร์ชันเก่า ถ้ามี Epic Cash Desktop อยู่ ให้ย้ายไปที่ถังขยะ';

  @override
  String get balanceSheetTitle => 'ยอดคงเหลือ';

  @override
  String pendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'รอดำเนินการ $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String get connectionsSheetTitle => 'การเชื่อมต่อ';

  @override
  String settingsFileSyntaxError(String file, int line) {
    return '$file บรรทัด $line: อ่านบรรทัดนี้ไม่ได้ ยังใช้การตั้งค่าล่าสุดที่ถูกต้องอยู่';
  }

  @override
  String settingsFileNotText(String file, int line) {
    return '$file บรรทัด $line: ไม่ใช่ข้อความในเครื่องหมายคำพูดคู่ ยังใช้ค่าล่าสุดที่ถูกต้องอยู่';
  }

  @override
  String settingsFileNotNumber(String file, int line) {
    return '$file บรรทัด $line: ไม่ใช่จำนวนเต็ม ยังใช้ค่าล่าสุดที่ถูกต้องอยู่';
  }

  @override
  String settingsFileNotSwitch(String file, int line) {
    return '$file บรรทัด $line: ไม่ใช่ true หรือ false ยังใช้ค่าล่าสุดที่ถูกต้องอยู่';
  }

  @override
  String settingsFileNotList(String file, int line) {
    return '$file บรรทัด $line: ไม่ใช่รายการ ยังใช้ค่าล่าสุดที่ถูกต้องอยู่';
  }

  @override
  String settingsFileNotNodeAddress(String file, int line) {
    return '$file บรรทัด $line: ไม่ใช่ที่อยู่โหนด ยังใช้ค่าล่าสุดที่ถูกต้องอยู่';
  }

  @override
  String settingsFileNotEpicboxServer(String file, int line) {
    return '$file บรรทัด $line: ไม่ใช่เซิร์ฟเวอร์ Epicbox ยังใช้ค่าล่าสุดที่ถูกต้องอยู่';
  }

  @override
  String settingsFileNotHostName(String file, int line) {
    return '$file บรรทัด $line: ไม่ใช่ชื่อโฮสต์ ยังใช้ค่าล่าสุดที่ถูกต้องอยู่';
  }

  @override
  String settingsFileNotWebAddress(String file, int line) {
    return '$file บรรทัด $line: ไม่ใช่ที่อยู่เว็บ ยังใช้ค่าล่าสุดที่ถูกต้องอยู่';
  }

  @override
  String settingsFileNotOnion(String file, int line) {
    return '$file บรรทัด $line: ไม่ใช่ที่อยู่ onion ยังใช้ค่าล่าสุดที่ถูกต้องอยู่';
  }

  @override
  String settingsFileNotPort(String file, int line) {
    return '$file บรรทัด $line: ไม่ใช่หมายเลขพอร์ต ยังใช้ค่าล่าสุดที่ถูกต้องอยู่';
  }

  @override
  String settingsFileNotEpicboxAddress(String file, int line) {
    return '$file บรรทัด $line: ไม่ใช่ที่อยู่ Epicbox ยังใช้ค่าล่าสุดที่ถูกต้องอยู่';
  }

  @override
  String settingsFileUnknownKey(String file, int line, String key) {
    return '$file บรรทัด $line: ไม่รู้จักคีย์ $key จึงข้ามไป';
  }

  @override
  String settingsFileConflict(String file, String key) {
    return 'มีการแก้ไข $file ในเวลาเดียวกัน จึงคงค่า $key ในไฟล์ไว้';
  }

  @override
  String settingsFileRecreated(String file) {
    return 'ไม่พบ $file จึงเขียนไฟล์ใหม่แล้ว';
  }

  @override
  String settingsFileWriteFailed(String file) {
    return 'เขียน $file ไม่ได้ การเปลี่ยนแปลงนี้ใช้ได้จนกว่าจะปิดแอป';
  }

  @override
  String settingsFileReadFailed(String file) {
    return 'อ่าน $file ไม่ได้ จึงใช้การตั้งค่าในตัวแอป';
  }

  @override
  String get deskSetBackupServersTitle => 'ใช้เซิร์ฟเวอร์จากไฟล์นี้ไหม?';

  @override
  String get deskSetBackupServersBody =>
      'รายการโหนดและเซิร์ฟเวอร์ Epicbox ในไฟล์ต่างจากของคอมพิวเตอร์เครื่องนี้ กระเป๋าเงินทุกใบในเครื่องนี้ใช้รายการเดียวกัน';

  @override
  String get deskSetBackupServersKeep => 'ใช้ของเครื่องนี้';

  @override
  String get deskSetBackupServersUse => 'ใช้ของไฟล์';

  @override
  String get deskSlNoNodeTitle => 'ยังไม่ได้ตั้งโหนด';

  @override
  String get deskSlNoNodeText =>
      'รายการโหนดว่างอยู่ เพิ่มโหนดเพื่อตรวจยอดคงเหลือและส่ง';

  @override
  String get deskSlNoEpicboxTitle => 'ยังไม่ได้ตั้งเซิร์ฟเวอร์ Epicbox';

  @override
  String get deskSlNoEpicboxText =>
      'รายการเซิร์ฟเวอร์ Epicbox ว่างอยู่ เพิ่มเซิร์ฟเวอร์เพื่อให้มีที่อยู่ Epicbox';

  @override
  String get devicesOneOnly =>
      'เชื่อมโยงได้หนึ่งเครื่อง นำออกก่อนจึงจะเชื่อมโยงเครื่องอื่นได้';

  @override
  String txReceivedOnDevice(String device) {
    return 'รับบน $device';
  }

  @override
  String txMovedToDevice(String device) {
    return 'ย้ายไปยัง $device';
  }

  @override
  String txMovedFromDevice(String device) {
    return 'ย้ายจาก $device';
  }

  @override
  String txMovedWithinDevice(String device) {
    return 'ย้ายภายใน $device';
  }

  @override
  String get txMovedAmount => 'ย้ายแล้ว';

  @override
  String txSpokenReceivedOnDevice(String device, String amount) {
    return 'รับบน $device $amount';
  }

  @override
  String txDetailsDeviceIn(String device) {
    return '$device ได้รับการชำระเงินนี้';
  }

  @override
  String txReceivingOnDevice(String device) {
    return 'กำลังรับบน $device';
  }

  @override
  String txDetailsDeviceReports(String device) {
    return '$device กำลังรับการชำระเงินนี้ จะนับรวมในยอดเมื่อเครือข่ายยืนยัน';
  }

  @override
  String get deskOnbNodeAdvanced => 'ขั้นสูง';

  @override
  String deskOnbNodePortsSub(String api, String p2p) {
    return 'API $api · P2P $p2p';
  }

  @override
  String get deskOnbNodeApiPort => 'พอร์ต API';

  @override
  String get deskOnbNodeP2pPort => 'พอร์ต P2P';

  @override
  String get deskOnbNodePortsWhy =>
      'จำเป็นเฉพาะเมื่อโหนดอื่นในคอมพิวเตอร์เครื่องนี้หรือในเครือข่ายใช้พอร์ตเหล่านี้';

  @override
  String deskOnbNodePortRange(String min, String max) {
    return 'ตัวเลขตั้งแต่ $min ถึง $max';
  }

  @override
  String get deskOnbNodePortsSame => 'พอร์ตทั้งสองต้องต่างกัน';

  @override
  String deskOnbNodePortTaken(String port, String next) {
    return 'พอร์ต $port ถูกโปรแกรมอื่นใช้อยู่ $next ว่าง';
  }

  @override
  String deskOnbNodePortUse(String port) {
    return 'ใช้ $port';
  }

  @override
  String get deskSetLnodePorts => 'พอร์ต';

  @override
  String get deskSetLnodePortsTitle => 'พอร์ตของโหนด';

  @override
  String get deskSetLnodePortsDesc =>
      'พอร์ตที่โหนดบนคอมพิวเตอร์เครื่องนี้รับการเชื่อมต่อ เปลี่ยนพอร์ตเฉพาะเมื่อมีโปรแกรมอื่นใช้อยู่แล้ว';

  @override
  String get deskSetLnodePortsRestart => 'โหนดจะรีสตาร์ทด้วยพอร์ตใหม่';

  @override
  String get deskSetLnodePortsSaved => 'บันทึกพอร์ตแล้ว';

  @override
  String get deskSetLnodePortsRestarting => 'โหนดกำลังรีสตาร์ท';

  @override
  String get deskSetLnodePortsNotSaved => 'ไม่ได้บันทึกพอร์ต';

  @override
  String get deskKitInfoLabel => 'ข้อมูลเพิ่มเติม';

  @override
  String get advModeNodeOnly => 'โหนดเท่านั้น';

  @override
  String get advModeKillSwitch => 'สวิตช์ฉุกเฉิน';

  @override
  String get advModeStandardHintHere =>
      'เชื่อมต่อโดยตรง เลือก Tor เท่านั้น เพื่อเชื่อมต่อผ่าน Tor';

  @override
  String get advModeStandardHintNoTor =>
      'เชื่อมต่อโดยตรงกับโหนดและบริการที่คุณใช้';

  @override
  String get advModeTorOnlyHint =>
      'ทุกอย่างผ่าน Tor จะไม่มีการเชื่อมต่อใดจนกว่า Tor จะพร้อม';

  @override
  String get advModeNodeOnlyHint =>
      'เชื่อมต่อเฉพาะโหนดที่ใช้อยู่ โดยตรง · QR และ โดยตรง · ไฟล์ ใช้ได้';

  @override
  String get advModeKillSwitchHint =>
      'ไม่มีการเชื่อมต่อใด กระเป๋าเงินทำงานออฟไลน์ด้วยยอดคงเหลือล่าสุดที่ทราบ และการชำระเงินทำผ่านไฟล์หรือโค้ด QR';

  @override
  String advModeConfirmTitle(String mode) {
    return 'สลับไปที่ $mode ไหม?';
  }

  @override
  String advModeConfirmBody(int count, String mode) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'มีการชำระเงิน $count รายการรอผู้รับผ่าน Epicbox หรือลิงก์ รายการเหล่านั้นจะหยุดชั่วคราวและดำเนินต่อเมื่อคุณออกจาก $mode ไม่มีสิ่งใดถูกยกเลิก',
    );
    return '$_temp0';
  }

  @override
  String get advModeConfirmSwitch => 'สลับ';

  @override
  String netMarkSemanticsDesk(String mode) {
    return 'โหมดการเชื่อมต่อ: $mode แสดงว่าโหมดนี้ทำอะไร';
  }

  @override
  String get netMarkLineTorOnly => 'ทุกการเชื่อมต่อผ่าน Tor';

  @override
  String get netMarkLineTorWaiting =>
      'รอ Tor จะไม่มีการเชื่อมต่อใดจนกว่า Tor จะพร้อม';

  @override
  String get netMarkLineNodeOnly =>
      'เฉพาะโหนดที่ใช้อยู่ กล่องข้อความ Epicbox ลิงก์ การอัปเดตและราคาปิดอยู่';

  @override
  String get netMarkLineKillSwitch =>
      'ไม่มีการเชื่อมต่อใด ยอดคงเหลือและประวัติเป็นข้อมูลล่าสุดที่ทราบ';

  @override
  String get netMarkChange => 'เปลี่ยน';

  @override
  String statusOffByMode(String mode) {
    return 'ปิด ($mode)';
  }

  @override
  String get statusOffByModeDetailNet =>
      'ปิดโดยโหมดการเชื่อมต่อ เปลี่ยนได้ที่ การตั้งค่า › เครือข่ายและความเป็นส่วนตัว';

  @override
  String get netBlockEpicboxNodeOnly =>
      'โหมดโหนดเท่านั้นเปิดอยู่: Epicbox ปิด โดยตรง · ชำระด้วย QR และ โดยตรง · โอนไฟล์ ใช้ได้';

  @override
  String get netBlockLinkNodeOnly =>
      'โหมดโหนดเท่านั้นเปิดอยู่: ลิงก์ปิด โดยตรง · ชำระด้วย QR และ โดยตรง · โอนไฟล์ ใช้ได้';

  @override
  String get netBlockSendKillSwitch =>
      'สวิตช์ฉุกเฉินเปิดอยู่: ไม่มีการเชื่อมต่อใด โดยตรง · ชำระด้วย QR และ โดยตรง · โอนไฟล์ ใช้ได้';

  @override
  String get netBlockNodeOnly => 'ปิดในโหมดโหนดเท่านั้น';

  @override
  String get netBlockKillSwitch =>
      'ปิดในโหมดสวิตช์ฉุกเฉิน: ไม่มีการเชื่อมต่อใด';

  @override
  String get netBlockWaitingForTorLong =>
      'รอ Tor จะไม่มีการเชื่อมต่อใดจนกว่า Tor จะพร้อม';

  @override
  String receiveEpicboxOffMode(String mode) {
    return 'กล่องข้อความและ Epicbox ปิดใน $mode';
  }

  @override
  String receiveEpicboxOffModeBody(String mode) {
    return 'การชำระเงินที่ส่งมายังที่อยู่นี้จะรออยู่บนเซิร์ฟเวอร์ และมาถึงเมื่อคุณออกจาก $mode';
  }

  @override
  String receiveLinkOffMode(String mode) {
    return 'การรับผ่านลิงก์ปิดใน $mode';
  }

  @override
  String updatesOffMode(String mode) {
    return 'การตรวจหาอัปเดตปิดใน $mode';
  }

  @override
  String reportOffMode(String mode) {
    return 'ปิดใน $mode ให้บันทึกรายงานเป็นไฟล์แทน';
  }

  @override
  String get recheckOffKill => 'ตรวจยอดใหม่ต้องใช้โหนด ปิดในโหมดสวิตช์ฉุกเฉิน';

  @override
  String get postFinishedOffKill =>
      'ปิดในโหมดสวิตช์ฉุกเฉิน: ที่นี่ไม่มีการเชื่อมต่อใด';

  @override
  String get postFinishedOffTor => 'รอ Tor การส่งเข้าเครือข่ายต้องใช้โหนด';

  @override
  String get browserOffTorOnly => 'จะเปิดนอก Tor ให้คัดลอกลิงก์แทน';

  @override
  String browserOffMode(String mode) {
    return 'ปิดใน $mode ให้คัดลอกลิงก์แทน';
  }

  @override
  String get netChangeLink => 'เปลี่ยน';

  @override
  String get lastKnownCaption => 'ล่าสุดที่ทราบ';

  @override
  String get lastKnownList => 'ล่าสุดที่ทราบ · สวิตช์ฉุกเฉิน';

  @override
  String lastKnownConfirming(String text) {
    return '$text · ล่าสุดที่ทราบ';
  }

  @override
  String get coldNeedsOnlineCheck => 'ต้องตรวจยอดแบบออนไลน์หนึ่งครั้งก่อน';

  @override
  String get finalizeNotPostedTitle => 'เสร็จแล้ว ยังไม่ส่งเข้าเครือข่าย';

  @override
  String finalizeNotPostedBody(String amount) {
    return '$amount เสร็จแล้ว สวิตช์ฉุกเฉินเปิดอยู่ อุปกรณ์นี้จึงส่งเข้าเครือข่ายไม่ได้: ให้บันทึกไว้หรือแสดงเป็นโค้ด QR สำหรับอุปกรณ์ที่ออนไลน์';
  }

  @override
  String get finishedSaveFile => 'บันทึกไฟล์';

  @override
  String get finishedShowQr => 'แสดงโค้ด QR';

  @override
  String finishedSaved(String name) {
    return 'บันทึก $name แล้ว';
  }

  @override
  String get finishedQrTitle => 'การชำระเงินที่เสร็จแล้ว';

  @override
  String get finishedUnavailable =>
      'เวอร์ชันนี้ยังบันทึกการชำระเงินที่เสร็จแล้วไม่ได้';

  @override
  String get finishedFailed => 'อ่านการชำระเงินที่เสร็จแล้วไม่ได้';

  @override
  String get txPostElsewhere => 'รอส่งเข้าเครือข่ายที่อื่น';

  @override
  String get txPostElsewhereKill =>
      'เสร็จแล้วในโหมดสวิตช์ฉุกเฉิน บันทึกไว้หรือแสดง QR แล้วส่งเข้าเครือข่ายจากอุปกรณ์ที่ออนไลน์';

  @override
  String get txPostElsewhereAfter =>
      'เสร็จแล้วในโหมดสวิตช์ฉุกเฉิน ยังไม่อยู่บนบล็อกเชน ส่งเข้าเครือข่ายจากที่นี่ หรือรออุปกรณ์ที่ส่งเข้าเครือข่ายไว้';

  @override
  String get txPostNow => 'ส่งเข้าเครือข่ายตอนนี้';

  @override
  String get txModeFinishedKill => 'เสร็จแล้วในโหมดสวิตช์ฉุกเฉิน';

  @override
  String get txModeRow => 'โหมด';

  @override
  String get postFinishedTitle => 'ส่งการชำระเงินที่เสร็จแล้วเข้าเครือข่าย';

  @override
  String get postFinishedIntroOffline =>
      'นำการชำระเงินที่อุปกรณ์อื่นทำเสร็จขณะไม่มีการเชื่อมต่อ มาส่งเข้าเครือข่าย';

  @override
  String get postFinishedOpenFile => 'เปิดไฟล์';

  @override
  String get postFinishedScanQr => 'สแกนโค้ด';

  @override
  String get postFinishedPaste => 'วาง';

  @override
  String get postFinishedChooseFile => 'เลือกไฟล์';

  @override
  String get postFinishedSummary => 'การชำระเงินที่เสร็จแล้ว';

  @override
  String get postFinishedAmount => 'จำนวน';

  @override
  String get postFinishedFee => 'ค่าธรรมเนียม';

  @override
  String get postFinishedKernel => 'Kernel';

  @override
  String get postFinishedNote =>
      'การส่งจะนำรายการเข้าสู่เครือข่าย กระเป๋าเงินที่สร้างรายการจะแสดงว่ากำลังยืนยันเมื่อเห็นรายการบนบล็อกเชน';

  @override
  String get postFinishedPost => 'ส่งเข้าเครือข่าย';

  @override
  String get postFinishedPosting => 'กำลังส่งเข้าเครือข่าย…';

  @override
  String get postFinishedDone => 'ส่งเข้าเครือข่ายแล้ว';

  @override
  String get postFinishedDoneBody =>
      'โหนดรับไว้แล้ว กระเป๋าเงินที่สร้างรายการจะแสดงว่ากำลังยืนยันเมื่อเห็นรายการบนบล็อกเชน';

  @override
  String get postFinishedNotFinished =>
      'ไม่ใช่การชำระเงินที่เสร็จแล้ว เปิดไฟล์ที่บันทึกไว้ใน รอส่งเข้าเครือข่ายที่อื่น หรือสแกน QR ของไฟล์นั้น';

  @override
  String get postFinishedFailed => 'โหนดไม่รับไว้ ลองอีกครั้ง';

  @override
  String get postFinishedUnreachable => 'โหนดไม่ตอบสนอง';

  @override
  String deskFinNotPostedKillBody(String amount) {
    return '$amount เสร็จแล้ว แต่สวิตช์ฉุกเฉินเปิดอยู่ คอมพิวเตอร์เครื่องนี้จึงส่งเข้าเครือข่ายไม่ได้ บันทึกหรือคัดลอกไว้ แล้วส่งเข้าเครือข่ายจากอุปกรณ์ที่ออนไลน์: รับ › ไฟล์ชำระเงิน › เปิด';
  }

  @override
  String netMarkRowLabel(String mode) {
    return 'โหมดการเชื่อมต่อ: $mode';
  }

  @override
  String get qrStatusFinishedHidden => 'ซ่อนอยู่';

  @override
  String get qrStatusFinishedShowing => 'รออุปกรณ์ที่ออนไลน์มาสแกน';

  @override
  String qrSemanticsFinished(String state) {
    return 'โค้ด QR ของการชำระเงินที่เสร็จแล้ว, $state';
  }

  @override
  String get qrHiddenBodyFinished =>
      'แสดงให้อุปกรณ์ที่ออนไลน์ดู อุปกรณ์นั้นจะส่งการชำระเงินเข้าเครือข่าย ไม่ต้องใช้คีย์';

  @override
  String get qrScanFinished => 'สแกนการชำระเงินที่เสร็จแล้ว';

  @override
  String get qrScanNotFinished => 'โค้ดนั้นไม่ใช่การชำระเงินที่เสร็จแล้ว';

  @override
  String get qrScanAimFinished => 'หันกล้องไปที่โค้ดบนอุปกรณ์อีกเครื่อง';

  @override
  String get cancelStoppedWaitingText =>
      'เหรียญกลับมาใช้ได้อีกครั้ง การชำระเงินยังอาจสำเร็จได้ หากสำเร็จจะแสดงว่าชำระแล้ว';

  @override
  String get errorPaymentCancelledCoinsMoved =>
      'การชำระเงินนี้ถูกยกเลิกแล้ว และเหรียญของรายการถูกย้ายไปแล้ว จึงสำเร็จไม่ได้อีก';

  @override
  String get errorPinKeyLost =>
      'กระเป๋าเงินนี้เปิดด้วยวลีกู้คืนแล้ว แตะ “ลืม PIN?” แล้วกู้คืน พร้อมวลีรหัสผ่านหากตั้งไว้';

  @override
  String get errorKeystoreRefused =>
      'อุปกรณ์ไม่ได้ปล่อยคีย์ของกระเป๋าเงิน ปลดล็อกอุปกรณ์ด้วย PIN หรือลายนิ้วมือของอุปกรณ์เอง แล้วลองอีกครั้ง';

  @override
  String get errorBiometricsChanged =>
      'ลายนิ้วมือหรือใบหน้าในอุปกรณ์นี้เปลี่ยนไป การปลดล็อกด้วยไบโอเมตริกปิดอยู่ เปิดอีกครั้งได้ในการตั้งค่า';

  @override
  String get unlockTryAgain => 'ลองอีกครั้ง';

  @override
  String get settingsChangePassphrase => 'เปลี่ยนวลีรหัสผ่าน';

  @override
  String get passphraseLabel => 'วลีรหัสผ่าน';

  @override
  String passphraseChoose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เลือกวลีรหัสผ่านอย่างน้อย $count ตัวอักษร ที่ไม่ใช่ตัวเลขล้วน',
    );
    return '$_temp0';
  }

  @override
  String get passphraseRepeat => 'ใส่วลีรหัสผ่านอีกครั้ง';

  @override
  String get passphraseMismatch => 'วลีรหัสผ่านทั้งสองไม่ตรงกัน';

  @override
  String get passphraseSet => 'ตั้งวลีรหัสผ่านแล้ว';

  @override
  String get passphraseSetBiometricsOff =>
      'ตั้งวลีรหัสผ่านแล้ว เปิดการปลดล็อกด้วยไบโอเมตริกอีกครั้งได้ด้านล่าง';

  @override
  String get passphraseForgot => 'ลืมวลีรหัสผ่าน?';

  @override
  String get passphrasePromptTitle => 'ใส่วลีรหัสผ่าน';

  @override
  String get passphraseEnterCurrent => 'ใส่วลีรหัสผ่านปัจจุบัน';

  @override
  String get passphraseCurrentLabel => 'วลีรหัสผ่านปัจจุบัน';

  @override
  String get passphraseChooseTitle => 'เลือกวลีรหัสผ่าน';

  @override
  String passphraseRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อย่างน้อย $count ตัวอักษร และไม่ใช่ตัวเลขล้วน',
    );
    return '$_temp0';
  }

  @override
  String passwordCharacterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ตัวอักษร',
    );
    return '$_temp0';
  }

  @override
  String get passwordCrackUnderMinute => 'ใช้เวลาเจาะไม่ถึงหนึ่งนาที';

  @override
  String passwordCrackMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใช้เวลาเจาะประมาณ $count นาที',
    );
    return '$_temp0';
  }

  @override
  String passwordCrackHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใช้เวลาเจาะประมาณ $count ชั่วโมง',
    );
    return '$_temp0';
  }

  @override
  String passwordCrackDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใช้เวลาเจาะประมาณ $count วัน',
    );
    return '$_temp0';
  }

  @override
  String passwordCrackMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใช้เวลาเจาะประมาณ $count เดือน',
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
      other: 'ใช้เวลาเจาะประมาณ $countString ปี',
    );
    return '$_temp0';
  }

  @override
  String get passwordCrackOverThousandYears => 'ใช้เวลาเจาะมากกว่า 1,000 ปี';

  @override
  String get passphraseUsePinInstead => 'ใช้ PIN แทน';

  @override
  String get passphraseUsePassphraseInstead => 'ใช้วลีรหัสผ่านแทน';

  @override
  String get restoreReplacePassphraseReason =>
      'ใส่วลีรหัสผ่านเพื่อแทนที่กระเป๋าเงินนี้ กระเป๋าเงินที่กู้คืนจะใช้วลีรหัสผ่านเดิม';

  @override
  String get backupPassphraseReason => 'ใส่วลีรหัสผ่านเพื่อแสดงวลีกู้คืน';

  @override
  String sendQrPassphraseReason(String amount) {
    return 'ใส่วลีรหัสผ่านเพื่อสร้างโค้ดชำระเงิน $amount';
  }

  @override
  String get settingsBiometricsPassphraseReason =>
      'ใส่วลีรหัสผ่านเพื่อเปิดการปลดล็อกด้วยไบโอเมตริก';

  @override
  String get settingsDeletePassphraseReason =>
      'ใส่วลีรหัสผ่านเพื่อลบกระเป๋าเงินนี้';

  @override
  String sendFilePassphraseReason(String amount) {
    return 'ใส่วลีรหัสผ่านเพื่อสร้างไฟล์ชำระเงิน $amount';
  }

  @override
  String get passphraseSetTitle => 'ตั้งวลีรหัสผ่าน';

  @override
  String get deskSetReportFullDetails => 'รวมรายละเอียดเต็ม';

  @override
  String get deskSetReportPartFullDetails => 'รายละเอียดเต็ม';

  @override
  String get deskSetReportFullDetailsInfo =>
      'ส่งบันทึกฉบับเต็มของแอปแทนฉบับที่สั้นกว่า ที่อยู่ยังคงถูกย่อ และจำนวนจะแสดงเป็นช่วง วลีกู้คืน คีย์ และรหัสผ่านจะถูกลบออก ตรวจสอบตัวอย่างก่อนส่ง';

  @override
  String get deskOutNoteWaitingRecipient => 'รอผู้รับ';

  @override
  String get deskSlotNotPosted => 'การชำระเงินไม่อยู่ในเครือข่าย';

  @override
  String get txOtherWalletMore => 'ไม่ใช่อุปกรณ์ของคุณ?';

  @override
  String get finalizeNotPostedHelp => 'จ่ายจากโหมดสวิตช์ฉุกเฉิน';

  @override
  String get deskActSearchHintFull => 'โน้ต ผู้ติดต่อ ที่อยู่ หรือจำนวน';

  @override
  String deskSendHintNeedsMethod(String method) {
    return 'การตรวจสอบต้องใช้ $method';
  }

  @override
  String get deskSetAboutVersionLabel => 'เวอร์ชัน';

  @override
  String get deskSetAboutNodeLabel => 'โหนด';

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
      other: 'ยืนยันแล้ว $confirmationsString ครั้ง · บล็อก $block',
    );
    return '$_temp0';
  }

  @override
  String deskKitNoAnswerSince(String time) {
    return 'ไม่ตอบสนองตั้งแต่ $time';
  }

  @override
  String get deskKitMoreInHelp => 'เพิ่มเติมในความช่วยเหลือ';

  @override
  String txDeviceStatusMadeOn(String device) {
    return 'ทำบน $device';
  }

  @override
  String txDeviceStatusHeld(String device) {
    return '$device กำลังทำการชำระเงินนี้ จำนวนนี้ถูกพักไว้ที่นี่จนกว่าจะเสร็จสิ้น';
  }

  @override
  String get undercoverTitle => 'Tor เท่านั้น';

  @override
  String get undercoverHelp =>
      'Tor เท่านั้น ตั้งแต่การเชื่อมต่อแรก ทุกการเชื่อมต่อผ่าน Tor การเริ่มต้นจึงนานขึ้น\n\nยังไม่มีการเชื่อมต่อใด ๆ เหมือนกับ โหมดการเชื่อมต่อ › Tor เท่านั้น ปิดได้ภายหลังที่ การตั้งค่า › เครือข่ายและความเป็นส่วนตัว';

  @override
  String get torWaitTitle => 'กำลังเชื่อมต่อผ่าน Tor';

  @override
  String get torWaitLead => 'การเชื่อมต่อผ่าน Tor ครั้งแรกอาจใช้เวลาราว 1 นาที';

  @override
  String get torWaitBusy => 'กำลังสร้างเส้นทาง…';

  @override
  String get torWaitBlocked =>
      'ถ้า Tor ถูกบล็อกในที่ที่คุณอยู่ กระเป๋าเงินจะเชื่อมต่อไม่ได้จนกว่าจะปิดโหมด Tor เท่านั้น';

  @override
  String get torWaitOff => 'ปิดโหมด Tor เท่านั้น';

  @override
  String get torWaitOffDone => 'ปิดโหมด Tor เท่านั้นแล้ว กำลังเชื่อมต่อโดยตรง';

  @override
  String get payArriving => 'กำลังมาถึง';

  @override
  String payConfirming(int count, int target) {
    return 'กำลังยืนยัน $count จาก $target';
  }

  @override
  String payConfirmingOf(int count, int target) {
    return 'กำลังยืนยัน $count จาก $target';
  }

  @override
  String paySigned(String name) {
    return '$name ลงนามแล้ว';
  }

  @override
  String payArrivalFrom(String amount, String name) {
    return '$amount จาก $name';
  }

  @override
  String get payOpen => 'เปิด';

  @override
  String get payStarted => 'เริ่มเมื่อ';

  @override
  String get payCopyDetails => 'คัดลอกรายละเอียด';

  @override
  String statusTip(String name, String state) {
    return '$name · $state';
  }

  @override
  String get statusStateBehind => 'ตามหลัง';

  @override
  String get statusOpensDetails => 'แสดงรายละเอียด';

  @override
  String get statusNotChecked => 'ยังไม่ได้ตรวจสอบ';

  @override
  String get statusBoxListening => 'เชื่อมต่อแล้ว · รอรับการชำระเงิน';

  @override
  String get statusBoxNotReachable => 'เข้าถึงไม่ได้ · กำลังลองต่อ';

  @override
  String statusSwitchedNotice(String name) {
    return 'ตอนนี้ใช้ $name แล้ว ที่อยู่ใหม่พร้อมแล้ว';
  }

  @override
  String get statusShowNewAddress => 'แสดงที่อยู่ใหม่';

  @override
  String statusPairNotice(String name) {
    return '$name ต้องการจับคู่กับกระเป๋าเงินนี้';
  }

  @override
  String statusQuietArriving(String amount) {
    return '+$amount กำลังมาถึง';
  }

  @override
  String get payPosted => 'ส่งเข้าเครือข่ายแล้ว';

  @override
  String get deskUndercoverAbout => 'เกี่ยวกับโหมด Tor เท่านั้น';

  @override
  String get deskSendNothingLeaves =>
      'ไม่มีสิ่งใดออกไปจนกว่าจะกด ส่ง หลังจากนั้นเรียกคืนไม่ได้';

  @override
  String deskPayOnItsWayTo(String name) {
    return 'อยู่ระหว่างทางไปยัง $name';
  }

  @override
  String deskPayArrivingFrom(String name) {
    return 'กำลังมาถึงจาก $name';
  }

  @override
  String deskPayStartedAt(String amount, String time) {
    return '$amount EPIC · เริ่มเมื่อ $time';
  }

  @override
  String get deskPayTileConfirming => 'ยังอยู่ระหว่างยืนยัน';

  @override
  String get deskPayTileMining => 'เพิ่งขุดได้';

  @override
  String get deskPayTileAwaiting => 'รอคำตอบ';

  @override
  String get deskPayTileLocked => 'กันไว้สำหรับการส่ง';

  @override
  String get deskPayMaturing => 'เพิ่งขุดได้ ยังใช้ไม่ได้';

  @override
  String get deskStatusFailover => 'สลับโหนดอัตโนมัติ';

  @override
  String get deskStatusOn => 'เปิด';

  @override
  String get deskStatusHeight => 'ความสูง';

  @override
  String get deskStatusVersion => 'เวอร์ชัน';

  @override
  String get deskStatusRecheckHint =>
      'ถ้าจำนวนดูไม่ถูกต้อง กระเป๋าเงินจะอ่านบล็อกเชนอีกครั้ง';

  @override
  String get deskLastSessionFroze => 'ครั้งที่แล้วแอปไม่ตอบสนอง ส่งบันทึกไหม?';

  @override
  String get deskLastSessionClosed =>
      'ครั้งที่แล้วแอปปิดลงโดยไม่คาดคิด ส่งบันทึกไหม?';

  @override
  String get deskLastSessionSend => 'ส่ง';

  @override
  String get deskLastSessionNotNow => 'ไว้ทีหลัง';

  @override
  String get deskLastSessionReportFroze => 'แอปไม่ตอบสนอง';

  @override
  String get deskLastSessionReportClosed => 'แอปปิดลงโดยไม่คาดคิด';

  @override
  String get deskLastSessionAttached => 'พร้อมบันทึกของการใช้งานครั้งล่าสุด';

  @override
  String get deskNodeEtaCalculating => 'กำลังคำนวณเวลาที่เหลือ…';

  @override
  String deskNodeEtaLeft(String time) {
    return 'เหลืออีกประมาณ $time';
  }

  @override
  String get deskNodeEtaMinute => '1 นาที';

  @override
  String deskNodeEtaMinutes(int minutes) {
    return '$minutes นาที';
  }

  @override
  String deskNodeEtaHours(int hours) {
    return '$hours ชั่วโมง';
  }

  @override
  String deskNodeEtaHoursMinutes(int hours, int minutes) {
    return '$hours ชั่วโมง $minutes นาที';
  }

  @override
  String deskNodeSwitchConnecting(String host) {
    return 'กำลังเชื่อมต่อ $host…';
  }

  @override
  String get deskNodeSwitchStarting => 'กำลังเริ่มโหนดในเครื่อง…';

  @override
  String get deskNodeSwitchStopping => 'กำลังหยุดโหนดในเครื่อง…';

  @override
  String get deskNodeSwitchStoppingWord => 'กำลังหยุด';

  @override
  String get deskOnbFailedTitle => 'ไม่เสร็จสิ้น';

  @override
  String deskOnbRestoreBadWords(String positions) {
    return 'คำที่ $positions ไม่อยู่ในรายการคำ';
  }

  @override
  String get deskPayOnEpicbox => 'อยู่บน Epicbox';

  @override
  String get deskRailReceivingInternet => 'กำลังรับ · อินเทอร์เน็ต';

  @override
  String get deskRailReceivingLocal => 'กำลังรับ · ในเครื่อง';

  @override
  String get deskOnbImportFoundLead =>
      'ดำเนินการต่อเพื่อเลือกกระเป๋าเงินที่จะเพิ่ม';

  @override
  String get deskOnbForgotFailedTitle => 'ไม่ได้เปลี่ยนรหัสผ่าน';

  @override
  String get deskOnbForgotFailedLead =>
      'รหัสผ่านปัจจุบันยังคงเปิดกระเป๋าเงินได้';

  @override
  String get deskSetHelpSupportHead => 'การสนับสนุน';

  @override
  String deskKitPasswordRule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อย่างน้อย $count ตัวอักษร',
    );
    return '$_temp0';
  }

  @override
  String trustLineNotHeard(Object name, Object date) {
    return 'ไม่มีการติดต่อจากกระเป๋าเงินของ $name ตั้งแต่ $date';
  }

  @override
  String get mailboxNotAnswered => 'ยังไม่มีคำตอบ';

  @override
  String get mailboxNotPickedUp => 'ไม่มีการมารับ';

  @override
  String mailboxNeverPickedUp(Object name) {
    return 'กระเป๋าเงินของ $name ไม่เคยมารับรายการนี้';
  }

  @override
  String get mailboxResendTitle => 'ยกเลิกและส่งไปยังที่อยู่ Epicbox สาธารณะ';

  @override
  String get mailboxResendTitleShort => 'ยกเลิกและส่งไปยังที่อยู่สาธารณะ';

  @override
  String mailboxResendBody(Object name) {
    return 'การชำระเงินที่รออยู่จะถูกยกเลิก และจำนวนเท่าเดิมจะส่งไปยังที่อยู่ Epicbox สาธารณะของ $name เป็นการชำระเงินปกติ ในประวัติจะมีสองแถว';
  }

  @override
  String get mailboxResendAction => 'ยกเลิกและส่ง';

  @override
  String get mailboxKeepWaiting => 'รอต่อ';

  @override
  String get mailboxResent => 'ยกเลิกและส่งไปยังที่อยู่ Epicbox สาธารณะแล้ว';

  @override
  String get torRelayCaption =>
      'เมื่อเปิด Tor การเชื่อมต่อกับเซิร์ฟเวอร์ Epicbox จะผ่าน Tor';

  @override
  String get inviteLinkUnreadable => 'เปิดลิงก์นี้ไม่ได้';

  @override
  String inviteLinkNoHandler(String feature) {
    return '$feature ปิดอยู่หรือใช้ไม่ได้ในกระเป๋าเงินนี้';
  }

  @override
  String get linkShowMine => 'แสดงโค้ด QR';

  @override
  String get linkPasteAnother => 'วางคำเชิญอื่น';

  @override
  String linkLinkingWith(String name) {
    return 'กำลังเชื่อมโยงกับ $name…';
  }

  @override
  String linkLinkingSame(String name) {
    return '$name แสดงภาพสี่ภาพเดียวกัน ไม่ต้องแตะอะไร';
  }

  @override
  String linkFailFull(String name) {
    return '$name เชื่อมโยงกับอุปกรณ์อื่นอยู่แล้ว นำเครื่องนั้นออกบน $name ก่อน';
  }

  @override
  String get linkFailUpdate =>
      'อุปกรณ์อีกเครื่องมีแอปเวอร์ชันใหม่กว่า อัปเดตเครื่องนี้แล้วลองอีกครั้ง';

  @override
  String linkFailUpdateOther(String name) {
    return '$name มีแอปเวอร์ชันเก่ากว่า อัปเดตอุปกรณ์นั้นแล้วลองอีกครั้ง';
  }

  @override
  String linkReplaceTitle(String name) {
    return 'แทนที่ $name ไหม?';
  }

  @override
  String linkReplaceBody(String name) {
    return 'อุปกรณ์ใหม่ขอเชื่อมโยง เชื่อมโยงได้เพียงเครื่องเดียว $name จึงจะถูกนำออก';
  }

  @override
  String get linkReplace => 'แทนที่';

  @override
  String linkKeep(String name) {
    return 'เก็บ $name ไว้';
  }

  @override
  String devicesUpdateOther(String name) {
    return 'อัปเดตแอปบน $name เพื่อให้ทั้งสองเครื่องแสดงทุกการชำระเงินต่อไป';
  }

  @override
  String devicesOffline(String name) {
    return 'โหมดโหนดเท่านั้นหรือสวิตช์ฉุกเฉินเปิดอยู่: $name มองไม่เห็นการชำระเงินของอุปกรณ์นี้';
  }

  @override
  String get devicesAbout => 'เกี่ยวกับอุปกรณ์ที่เชื่อมโยง';

  @override
  String offerLinkThird(String name) {
    return '$name ไม่มีบันทึกการชำระเงินนี้ อุปกรณ์เครื่องที่สามมีกระเป๋าเงินนี้ เชื่อมโยงได้เพียงสองเครื่อง';
  }

  @override
  String devicesForwardedInvoice(String name) {
    return '$name ได้รับคำขอชำระเงิน ชำระบนอุปกรณ์นั้น';
  }

  @override
  String get linkConfirmInvite =>
      'เชื่อมโยงอุปกรณ์นี้กับเครื่องที่ส่งคำเชิญมาไหม?';

  @override
  String get pairYourCode => 'คำเชิญของกระเป๋าเงินนี้';

  @override
  String get pairCodeCaption => 'ให้กระเป๋าเงินอีกฝ่ายสแกน QR หรือส่งคำเชิญไป';

  @override
  String pairCodeCaptionFor(String name) {
    return 'ให้ $name สแกน QR หรือส่งคำเชิญไป';
  }

  @override
  String pairSeenAsLine(String name) {
    return 'แสดงเป็น $name';
  }

  @override
  String get pairChange => 'เปลี่ยน';

  @override
  String get pairSeenAsField => 'แสดงต่อผู้ติดต่อเป็น';

  @override
  String get pairCopyLink => 'คัดลอกคำเชิญ';

  @override
  String get pairHaveTheirCode => 'มีคำเชิญไหม?';

  @override
  String pairHaveNamesCode(String name) {
    return 'มีคำเชิญของ $name ไหม?';
  }

  @override
  String get pairScan => 'สแกนโค้ด QR';

  @override
  String get pairPasteField => 'วางคำเชิญ';

  @override
  String get pairNotACode => 'ไม่ใช่คำเชิญจับคู่';

  @override
  String get pairWaitingAnswer => 'กำลังรอคำตอบ…';

  @override
  String pairAnsweredFinishing(String name) {
    return '$name ตอบคำเชิญแล้ว กำลังรอให้กระเป๋าเงินของ $name ทำให้เสร็จ';
  }

  @override
  String get pairFinishCodeTitle => 'การยืนยัน';

  @override
  String pairFinishCodeBody(String name) {
    return 'ส่งสิ่งนี้ให้ $name การตรวจคำจะเปิดเมื่อกระเป๋าเงินนั้นอ่านแล้ว';
  }

  @override
  String get pairYourAnswerBody =>
      'ส่งกลับทางเดียวกับที่คำเชิญมา แล้ววางสิ่งที่ได้รับกลับมา';

  @override
  String get pairPasteFinishField => 'วางการยืนยัน';

  @override
  String pairPairingWith(String name) {
    return 'กำลังจับคู่กับ $name…';
  }

  @override
  String pairWaitingFor(String name) {
    return 'กำลังรอกระเป๋าเงินของ $name';
  }

  @override
  String get pairAnsweredNotHeard => 'ตอบคำเชิญแล้ว · ยังไม่มีการติดต่อ';

  @override
  String pairNotChecked(String name) {
    return '$name ยังไม่ได้ตรวจ';
  }

  @override
  String get pairIsService => 'บริการอัตโนมัติ';

  @override
  String pairConfirmedToo(String name) {
    return '$name ยืนยันแล้วเช่นกัน';
  }

  @override
  String get pairEndedShort => 'การจับคู่สิ้นสุดแล้ว';

  @override
  String get pairEndedMismatch => 'คุณรายงานว่าคำไม่ตรงกัน';

  @override
  String pairEndedPeerMismatch(String name) {
    return '$name รายงานว่าคำไม่ตรงกัน';
  }

  @override
  String pairEndedNeverFinished(String name) {
    return 'กระเป๋าเงินของ $name ไม่เคยทำเสร็จ';
  }

  @override
  String get pairEndedRowPeerMismatch => 'รายงานว่าคำไม่ตรงกัน';

  @override
  String get pairEndedRowNeverFinished => 'กระเป๋าเงินไม่เคยทำเสร็จ';

  @override
  String get pairEndedRowUnpaired => 'ลบการจับคู่แล้ว';

  @override
  String pairNoAnswerFrom(String name) {
    return 'ไม่มีคำตอบจากกระเป๋าเงินของ $name';
  }

  @override
  String get pairAgain => 'จับคู่อีกครั้ง';

  @override
  String get pairAddressNotConfirmed =>
      'ที่อยู่ยังไม่ได้รับการยืนยันจากการจับคู่';

  @override
  String get pairHeldSend => 'รอผู้รับ';

  @override
  String pairProvesOther(String name) {
    return 'กระเป๋าเงินของ $name พิสูจน์ที่อยู่อื่น';
  }

  @override
  String get pairUpdateAddress => 'อัปเดตที่อยู่ของผู้ติดต่อ';

  @override
  String get pairDetach => 'แยกออก';

  @override
  String get pairCheckWords => 'ตรวจคำ';

  @override
  String pairPairedWith(String name) {
    return 'จับคู่กับ $name แล้ว';
  }

  @override
  String get pairEndedNotice =>
      'การจับคู่สิ้นสุดแล้ว จับคู่อีกครั้งด้วยคำเชิญใหม่';

  @override
  String get pairOtherWalletTitle => 'คำตอบนี้มาจากกระเป๋าเงินอื่น';

  @override
  String get pairOtherWalletBody => 'ไม่ได้บันทึกสิ่งใด';

  @override
  String get pairKindDiffersTitle => 'คำตอบนี้ไม่ตรงกับคำเชิญ';

  @override
  String get pairKindDiffersBody =>
      'ระบุประเภทผู้ติดต่อต่างจากคำเชิญ ไม่ได้บันทึกสิ่งใด จับคู่อีกครั้ง';

  @override
  String pairInProgressTitle(String name) {
    return 'การจับคู่กับ $name กำลังดำเนินอยู่';
  }

  @override
  String pairCrossedTitle(String name) {
    return 'กระเป๋าเงินของ $name ก็เริ่มจับคู่เช่นกัน กำลังรอคำตอบของฝ่ายนั้น';
  }

  @override
  String get pairEndedBody =>
      'จะไม่มีสิ่งใหม่ผ่านการจับคู่นี้อีก ลบการจับคู่นี้ หรือจับคู่อีกครั้งด้วยคำเชิญใหม่';

  @override
  String get pairWaitingSendBody => 'ส่งผ่าน Epicbox แทน';

  @override
  String get pairNotFoundTitle => 'ไม่มีการจับคู่ที่ตรงกับสิ่งนี้';

  @override
  String get trustWaiting => 'กำลังรอ';

  @override
  String get trustEnded => 'สิ้นสุดแล้ว';

  @override
  String get trustNotAnswering => 'ไม่ตอบสนอง';

  @override
  String get contactNotAnsweringBody =>
      'ใบแจ้งหนี้และการชำระเงินอาจไปไม่ถึงผู้ติดต่อนี้';

  @override
  String get pairCancelPairingTitle => 'ยกเลิกการจับคู่นี้ไหม?';

  @override
  String pairCancelPairingBody(String name) {
    return 'กระเป๋าเงินของ $name จะได้รับแจ้งหากตอบช้า ไม่มีการเก็บสิ่งใดไว้';
  }

  @override
  String get pairCancelPairing => 'ยกเลิกการจับคู่';

  @override
  String get helpPairRouteTitle => 'การชำระเงินหลังจับคู่';

  @override
  String helpPairRouteShort(String paired) {
    return 'จ่ายให้ผู้ติดต่อที่จับคู่แล้วได้ด้วยตัวเลือก $paired หรือที่ที่อยู่ Epicbox สาธารณะ';
  }

  @override
  String helpPairRouteP1(String paired) {
    return 'หลังจับคู่ ในหน้า [[ส่ง|Send]] ผู้ติดต่อนั้นจะมีสองตัวเลือก: **$paired** และ **ที่อยู่สาธารณะ** โดยเริ่มที่ **$paired** และการชำระเงินจะถูกปิดผนึก มีเพียงผู้ติดต่อนั้นที่อ่านได้';
  }

  @override
  String get helpPairRouteP2 =>
      'การชำระเงินที่จับคู่ส่งผ่านกล่องข้อความ การจับคู่จะแนะนำเซิร์ฟเวอร์ กระเป๋าเงินจะรับไว้ก็ต่อเมื่อเซิร์ฟเวอร์นั้นอยู่ในรายการเซิร์ฟเวอร์อยู่แล้ว มิฉะนั้นจะถามก่อน สำหรับเซิร์ฟเวอร์ การชำระเงินที่จับคู่คือข้อความเข้ารหัสเหมือนข้อความอื่น';

  @override
  String helpPairRouteP3(String paired) {
    return 'ตัวเลือก **$paired** ใช้คีย์แยกต่างหาก และไม่มีการแสดงที่อยู่นี้ มีเพียงผู้ติดต่อที่จับคู่แล้วเท่านั้นที่ส่งใบแจ้งหนี้ถึงคุณได้';
  }

  @override
  String helpPairRouteP4(String paired) {
    return 'จะเลือก **ที่อยู่สาธารณะ** แทน เมื่อ: ผู้ติดต่อตอบล่าสุดจากแอปกระเป๋าเงินอื่น; ไม่มีการติดต่อจากผู้ติดต่อมานาน; การชำระเงินด้วย **$paired** ไม่มีการตอบกลับ; หรือเซิร์ฟเวอร์ของผู้ติดต่อล่ม การชำระเงินที่ยังไม่มีการตอบกลับจะแสดง **ยกเลิกและส่งไปยังที่อยู่ Epicbox สาธารณะ** กระเป๋าเงินจะถามก่อน';
  }

  @override
  String get helpPairRouteP5 =>
      '**ปิดผนึกไฟล์ชำระเงิน** ในหน้าผู้ติดต่อ จะเข้ารหัสไฟล์ที่ส่งถึงผู้ติดต่อนั้น สวิตช์นี้ครอบคลุมเฉพาะไฟล์ ไม่เปลี่ยนที่อยู่ ผู้ติดต่อที่จับคู่ด้วยคำเชิญหรือ QR ไม่มีที่อยู่ Epicbox สาธารณะ เว้นแต่คุณเพิ่มใน [[ผู้ติดต่อ|Contacts]]';

  @override
  String get helpPairTwoWaysTitle => 'สองวิธีในการจับคู่';

  @override
  String get helpPairTwoWaysShort => 'ส่งคำขอถึงผู้ติดต่อ หรือใช้คำเชิญ';

  @override
  String get helpPairTwoWaysP1 =>
      '**จับคู่กับผู้ติดต่อ** สำหรับผู้ติดต่อที่คุณเคยจ่ายหรือเคยรับการชำระเงินผ่าน Epicbox ปุ่ม จับคู่ จะส่งคำขอไปยังที่อยู่นั้น กระเป๋าเงินของผู้ติดต่อจะแสดงคำขอเมื่อเปิดอยู่ แตะครั้งเดียวเพื่อตอบ ทั้งสองกระเป๋าเงินจะเป็น ยืนยันแล้ว โดยไม่ต้องเปรียบเทียบคำตรวจสอบ เพราะคำขอและคำตอบต่างพิสูจน์ที่อยู่ซึ่งอยู่ใน ผู้ติดต่อ ของอีกฝ่ายอยู่แล้ว';

  @override
  String get helpPairTwoWaysP2 =>
      '**จับคู่ด้วยคำเชิญ** ผู้ติดต่อ › จับคู่ แสดงคำเชิญของกระเป๋าเงินนี้ ใช้ได้ 7 วัน กระเป๋าเงินอีกฝ่ายสแกนคำเชิญหรือเปิดลิงก์ ทั้งสองฝ่ายทำให้เสร็จผ่านกล่องข้อความ แล้วเปรียบเทียบคำตรวจสอบสี่คำ หากฝ่ายใดฝ่ายหนึ่งใช้โหมดโหนดเท่านั้น หน้าจอเดียวกันจะส่งคำตอบและการยืนยันด้วยมือ: แชร์ และ วาง';

  @override
  String get helpPairTwoWaysP3 =>
      'คำขอจะส่งไปยังกระเป๋าเงินที่แสดงแล้วว่าใช้ BT Wallet เท่านั้น นั่นคือมีการชำระเงินที่ทำเครื่องหมายไว้ระหว่างสองที่อยู่ภายใน 30 วันที่ผ่านมา สำหรับรายอื่น ปุ่ม จับคู่ จะแสดงคำเชิญของกระเป๋าเงินนี้';

  @override
  String get helpPairWhyTitle2 => 'ทำไมต้องตรวจคำ';

  @override
  String get helpPairWhyShort2 => 'เปรียบเทียบคำแบบพบหน้า ทางเสียง หรือวิดีโอ';

  @override
  String get helpPairWhyP1b =>
      'หลังจับคู่ด้วยคำเชิญ ทั้งสองกระเป๋าเงินจะแสดงภาพและชื่อสี่ชุดเหมือนกัน เปรียบเทียบกันแบบพบหน้า ทางเสียง หรือทางวิดีโอคอล ห้ามเปรียบเทียบในแชตที่ใช้ส่งคำเชิญ เพราะผู้ที่เปลี่ยนคำเชิญได้ก็เปลี่ยนแชตนั้นได้เช่นกัน';

  @override
  String get helpPairWhyP2b =>
      '**ตรงกัน** ทำให้ผู้ติดต่อมีสถานะ ยืนยันแล้ว กระเป๋าเงินอีกฝ่ายจะรับรู้และแสดง “ยืนยันแล้วเช่นกัน” **ไม่ตรงกัน** จะสิ้นสุดการจับคู่ทั้งสองฝ่าย และสิ่งที่ส่งผ่านการจับคู่นั้นจะไม่เสร็จ การเลือกโดยพลาดก็สิ้นสุดการจับคู่เช่นกัน: จับคู่อีกครั้งด้วยคำเชิญใหม่';

  @override
  String get helpPairWhyP3b =>
      'ยืนยันแล้ว หมายความว่าผู้ติดต่อคือกระเป๋าเงินที่อยู่เบื้องหลังที่อยู่ใน ผู้ติดต่อ หลังคำขอระหว่างผู้ติดต่อสองราย สถานะนี้จะตั้งโดยไม่ต้องใช้คำตรวจสอบ เพราะคำขอและคำตอบต่างพิสูจน์ที่อยู่นั้นแล้ว';

  @override
  String get helpPairWhyP4b =>
      '“พิสูจน์แล้ว” หมายถึงมีการชำระเงินที่ทั้งสองกระเป๋าเงินทำเครื่องหมายไว้ ผ่านระหว่างสองที่อยู่ Epicbox ภายใน 30 วัน ผู้ติดต่อที่มีแอปกระเป๋าเงินอื่นตอบมาหลังจากนั้น จะไม่นับว่าพิสูจน์แล้วจนกว่าจะมีการชำระเงินที่ทำเครื่องหมายครั้งถัดไป';

  @override
  String get pairStandingFootnote =>
      'ใช้ได้ 7 วัน คำเชิญใหม่จะปรากฏเมื่อคำเชิญนี้ถูกใช้แล้ว';

  @override
  String get storeEncrypting => 'กำลังเข้ารหัสข้อมูลกระเป๋าเงิน…';

  @override
  String get storeRecordsPlain =>
      'ข้อมูลกระเป๋าเงินยังไม่ได้เข้ารหัสในตอนนี้ จะลองอีกครั้งในครั้งถัดไป';

  @override
  String get errorStoreWrongKey =>
      'ไม่สามารถเปิดข้อมูลของกระเป๋าเงินนี้ด้วยวลีนี้ได้ ไม่มีสิ่งใดเปลี่ยนแปลง';

  @override
  String get contactsClosedTitle => 'สมุดที่อยู่ปิดอยู่';

  @override
  String get contactsClosedText => 'จะเปิดเมื่อปลดล็อกกระเป๋าเงินที่ใช้สมุดนี้';

  @override
  String get pairSeenAsHint => 'ไม่บังคับ';

  @override
  String devicesNameWithCode(String name, String code) {
    return '$name $code';
  }

  @override
  String get deskSetDlgRemoveUnlockHintSecurity =>
      'ถ้าจะลบไฟล์ด้วย ให้ปลดล็อกกระเป๋าเงินนี้ แล้วใช้ ลบกระเป๋าเงิน ที่ การตั้งค่า › กระเป๋าเงิน';

  @override
  String get deskRecvHttpTorHintNet =>
      'เปิด ลิงก์ · Tor ที่ การตั้งค่า › ธุรกรรม เพื่อใช้ที่อยู่ Tor แทน';

  @override
  String get deskRecvTorIntroNet =>
      'โดยตรงจากกระเป๋าเงินอื่นผ่าน Tor ขณะที่กระเป๋าเงินนี้เปิดอยู่ ตั้งค่า ลิงก์ · Tor ได้ที่ การตั้งค่า › ธุรกรรม';

  @override
  String get deskRailOpenNetworkPrivacy => 'เปิด เครือข่ายและความเป็นส่วนตัว';

  @override
  String get deskSetSearchHint => 'ค้นหาการตั้งค่า';

  @override
  String get deskSetSearchKeyHint => 'Ctrl K';

  @override
  String get deskSetSearchClear => 'ล้างการค้นหา';

  @override
  String deskSetSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ผลลัพธ์',
    );
    return '$_temp0';
  }

  @override
  String deskSetSearchFor(String query) {
    return 'สำหรับ “$query”';
  }

  @override
  String get deskSetSearchKeysMove => 'เลื่อน';

  @override
  String get deskSetSearchKeysGo => 'ไปที่การตั้งค่า';

  @override
  String get deskSetSearchKeysClear => 'ล้าง';

  @override
  String deskSetSearchMatches(String word) {
    return 'ตรงกับ “$word”';
  }

  @override
  String get deskSetSearchHelpTopics => 'หัวข้อความช่วยเหลือ';

  @override
  String get deskSetSearchHidden => 'ซ่อนอยู่ที่นี่';

  @override
  String get deskSetSearchHiddenLine =>
      'มุมมองอื่นหรือสวิตช์ใน ขั้นสูง จะแสดงรายการเหล่านี้';

  @override
  String get deskSetSearchTurnOn => 'เปิด';

  @override
  String get deskSetSearchOpen => 'เปิด';

  @override
  String get deskSetSearchRead => 'อ่าน';

  @override
  String deskSetSearchNone(String query) {
    return 'ไม่มีการตั้งค่าที่ตรงกับ “$query”';
  }

  @override
  String get deskSetSearchTry => 'ลอง';

  @override
  String get deskSetSearchTryWords =>
      'รหัสผ่าน,tor,วลีกู้คืน,สำรอง,ค่าธรรมเนียม,โหนด,ล็อก';

  @override
  String get deskSetSearchNoResults => 'ไม่มีผลลัพธ์';

  @override
  String get deskSetSearchResults => 'ผลการค้นหา';

  @override
  String deskSetSearchFeatGate(String feature) {
    return 'ขั้นสูง › $feature';
  }

  @override
  String deskSetSearchGateJoin(String first, String last) {
    return '$first และ $last';
  }

  @override
  String deskSetSearchMore(int count, String gates) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อีก $count ตัวเลือก · แสดงเมื่อใช้ $gates',
    );
    return '$_temp0';
  }

  @override
  String deskSetSearchLess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ซ่อนตัวเลือกเพิ่มเติม $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String deskSetSearchFeatApplied(String feature) {
    return 'ขั้นสูง › $feature: เปิด';
  }

  @override
  String deskSetSearchFallbackFeat(String page, String feature) {
    return '$page แสดงเมื่อเปิด ขั้นสูง › $feature';
  }

  @override
  String get deskSetSecWallet => 'กระเป๋าเงิน';

  @override
  String get deskSetSecDevices => 'อุปกรณ์ที่เชื่อมโยง';

  @override
  String get deskSetSecWallets => 'กระเป๋าเงินทั้งหมด';

  @override
  String get deskSetSecFiles => 'ไฟล์และบันทึก';

  @override
  String get deskSetNavApp => 'แอป';

  @override
  String get deskSetNavComputer => 'คอมพิวเตอร์เครื่องนี้';

  @override
  String get deskSetGrpBackup => 'สำรองข้อมูล';

  @override
  String get deskSetGrpBalance => 'ยอดคงเหลือ';

  @override
  String get deskSetGrpRemove => 'ลบ';

  @override
  String get deskSetGrpMethods => 'วิธีการ';

  @override
  String get deskSetGrpSending => 'การส่ง';

  @override
  String get deskSetGrpReceiving => 'การรับ';

  @override
  String get deskSetGrpThisDevice => 'อุปกรณ์นี้';

  @override
  String get deskSetGrpLinkedDevice => 'อุปกรณ์ที่เชื่อมโยง';

  @override
  String get deskSetGrpSync => 'การแชร์';

  @override
  String get deskSetGrpConnection => 'การเชื่อมต่อ';

  @override
  String get deskSetGrpLocalNode => 'โหนดบนคอมพิวเตอร์เครื่องนี้';

  @override
  String get deskSetGrpConnections => 'การเชื่อมต่อ';

  @override
  String get deskSetGrpServerStatus => 'สถานะเซิร์ฟเวอร์';

  @override
  String get deskSetGrpShowsMore => 'แสดงเพิ่มเติม';

  @override
  String get deskSetGrpOnComputer => 'บนคอมพิวเตอร์เครื่องนี้';

  @override
  String get deskSetGrpAddWallet => 'เพิ่มกระเป๋าเงิน';

  @override
  String get deskSetGrpFolders => 'โฟลเดอร์';

  @override
  String get deskSetGrpLogs => 'บันทึก';

  @override
  String get deskSetGrpSupport => 'การสนับสนุน';

  @override
  String get deskSetGrpStartAgain => 'เริ่มใหม่';

  @override
  String get deskSetGrpLinks => 'ลิงก์';

  @override
  String get deskSetRowNameHint => 'แสดงเฉพาะในแอปนี้';

  @override
  String get deskSetSynName => 'เปลี่ยนชื่อ, ชื่อวอลเล็ต, ป้ายชื่อ, ชื่อ';

  @override
  String get deskSetRowExportDataHint =>
      'ประวัติ ผู้ติดต่อ ใบแจ้งหนี้ และการตั้งค่า ในไฟล์เข้ารหัสไฟล์เดียว';

  @override
  String get deskSetRowExportDataInfo =>
      'มีเพียงกระเป๋าเงินที่ใช้วลีกู้คืนนี้เท่านั้นที่เปิดไฟล์ได้ ส่วนเหรียญกู้คืนได้จากวลีกู้คืน';

  @override
  String get deskSetSynExportData =>
      'สำรอง, แบ็กอัป, บันทึก, ประวัติ, รายชื่อติดต่อ, ไฟล์';

  @override
  String get deskSetRowImportDataHint =>
      'นำประวัติ ผู้ติดต่อ ใบแจ้งหนี้ และการตั้งค่ากลับมาจากไฟล์ส่งออก';

  @override
  String get deskSetSynImportData => 'กู้คืน, สำรอง, ประวัติ, โหลด';

  @override
  String get deskSetRowExportCsvHint => 'ตารางธรรมดาสำหรับสเปรดชีต ไม่เข้ารหัส';

  @override
  String get deskSetSynExportCsv =>
      'csv, excel, สเปรดชีต, ภาษี, ประวัติ, รายงาน';

  @override
  String get deskSetRowRecheckGoHint =>
      'อ่านบล็อกเชนอีกครั้งเพื่อหาเหรียญของกระเป๋าเงินนี้';

  @override
  String get deskSetSynRecheckGo =>
      'สแกนใหม่, สแกน, ยอดผิด, หายไป, ซิงค์ใหม่, รีเฟรช, ซ่อม';

  @override
  String get deskSetRowDeleteWalletHint =>
      'ลบคีย์และฐานข้อมูลของกระเป๋าเงินออกจากคอมพิวเตอร์เครื่องนี้';

  @override
  String get deskSetSynDeleteWallet => 'ลบออก, ลบ, ล้าง';

  @override
  String get deskSetSynRecheckFrom => 'เริ่ม, วันที่, ความสูง, บล็อก';

  @override
  String get deskSetRowRecheckDropHint =>
      'ยกเลิกการชำระเงินที่ยังไม่ยืนยันด้วย การชำระเงินที่อยู่ระหว่างทางอาจไม่สำเร็จ';

  @override
  String get deskSetSynRecheckDrop => 'ยังไม่ยืนยัน, ค้าง, ยกเลิก, ปลดล็อก';

  @override
  String get deskSetRowPhraseGoHint => '24 คำที่ใช้กู้คืนกระเป๋าเงินนี้';

  @override
  String get deskSetSynPhraseGo =>
      'seed, วลีกู้คืน, mnemonic, คำ, สำรอง, ความลับ, กู้คืน, 24 คำ, คีย์ส่วนตัว';

  @override
  String get deskSetRowPasswordHint => 'ปลดล็อกกระเป๋าเงินนี้';

  @override
  String get deskSetSynPassword => 'รหัสผ่าน, เปลี่ยนรหัสผ่าน, ปลดล็อก, pin';

  @override
  String get deskSetRowRememberedHint =>
      'เปิดได้โดยไม่ต้องใช้รหัสผ่านเมื่อเริ่มแอป การส่งยังต้องใช้รหัสผ่าน';

  @override
  String get deskSetSynRemembered =>
      'จดจำ, รหัสผ่าน, ปลดล็อก, ปลดล็อกอัตโนมัติ, ลืม';

  @override
  String get deskSetRowAutolockHint =>
      'ล็อกเมื่อไม่มีการกดแป้นหรือขยับเมาส์ ทุกกระเป๋าเงิน';

  @override
  String get deskSetSynAutolock => 'ล็อก, หมดเวลา, ไม่ได้ใช้งาน, ล็อกหน้าจอ';

  @override
  String get deskSetRowEpicboxHint =>
      'จ่ายและรับชำระด้วยที่อยู่ Epicbox แบบเดิม ผ่านเซิร์ฟเวอร์ Epicbox';

  @override
  String get deskSetSynEpicbox =>
      'รีเลย์, เซิร์ฟเวอร์, ที่อยู่, รับ, ส่ง, วิธีการ';

  @override
  String get deskSetSynEpicboxRecv => 'รอรับ, ขาเข้า, รับ';

  @override
  String get deskSetRowEpicboxServerHint => 'ส่วนหนึ่งของที่อยู่กระเป๋าเงินนี้';

  @override
  String get deskSetSynEpicboxServer => 'รีเลย์, เซิร์ฟเวอร์, โฮสต์, ที่อยู่';

  @override
  String get deskSetSynEpicboxStart => 'เริ่มอัตโนมัติ, ตอนเริ่ม';

  @override
  String get deskSetRowHttpHint =>
      'จากกระเป๋าเงินถึงกระเป๋าเงินผ่านที่อยู่เว็บ ขณะที่ทั้งสองฝ่ายเปิดอยู่ ทุกกระเป๋าเงิน';

  @override
  String get deskSetSynHttp => 'http, ip, พอร์ต, โดยตรง, ตัวรับฟัง, วิธีการ';

  @override
  String get deskSetSynHttpReach =>
      'อินเทอร์เน็ต, เราเตอร์, ส่งต่อพอร์ต, สาธารณะ';

  @override
  String get deskSetSynHttpPort => 'พอร์ต, tcp';

  @override
  String get deskSetRowTorPayHint =>
      'จากกระเป๋าเงินถึงกระเป๋าเงินผ่านที่อยู่ Tor ของกระเป๋าเงินนี้ ขณะที่ทั้งสองฝ่ายเปิดอยู่ ทุกกระเป๋าเงิน';

  @override
  String get deskSetRowTorPayInfo =>
      'Tor ทำงานเพื่อส่งและรับการชำระเงินที่ที่อยู่ Tor เท่านั้น โหนด ราคา และการอัปเดตยังคงใช้การตั้งค่าใน เครือข่ายและความเป็นส่วนตัว';

  @override
  String get deskSetSynTorPay =>
      'tor, onion, hidden service, ความเป็นส่วนตัว, วิธีการ';

  @override
  String get deskSetRowFileHint =>
      'โดยส่งมอบไฟล์ชำระเงิน ไม่ต้องใช้เครือข่าย ทุกกระเป๋าเงิน';

  @override
  String get deskSetSynFile =>
      'ไฟล์, ออฟไลน์, slate, ไฟล์ธุรกรรม, usb, วิธีการ, ด้วยตนเอง';

  @override
  String get deskSetRowDefaultMethodHint =>
      'วิธีการที่หน้า ส่ง เปิดขึ้นมา ทุกกระเป๋าเงิน';

  @override
  String get deskSetSynDefaultMethod => 'ส่ง, วิธีการ, ค่าเริ่มต้น';

  @override
  String get deskSetRowStrategy => 'เอาต์พุตที่การชำระเงินใช้';

  @override
  String get deskSetRowStrategyHint =>
      'เล็กสุด ใช้เท่าที่ครอบคลุมจำนวน ทั้งหมด ใช้ทุกเอาต์พุต';

  @override
  String get deskSetRowStrategyInfo =>
      'ใช้เอาต์พุตมากขึ้น ค่าธรรมเนียมก็สูงขึ้น';

  @override
  String get deskSetSynStrategy =>
      'ค่าธรรมเนียม, กลยุทธ์, เลือกเหรียญ, อินพุต, utxo, เอาต์พุต';

  @override
  String get deskSetRowSplitChangeHint =>
      'เงินทอนกลับมาเป็นสูงสุด 4 เอาต์พุต เมื่อเหลือน้อย';

  @override
  String get deskSetRowSplitChangeInfo =>
      'เฉพาะเมื่อการชำระเงินจะทำให้เหลือเอาต์พุตที่ใช้ได้น้อยกว่า 3 และเงินทอนอย่างน้อย 1 EPIC แต่ละเอาต์พุตที่เพิ่มมีค่าใช้จ่าย 0.004 EPIC';

  @override
  String get deskSetSynSplitChange =>
      'ค่าธรรมเนียม, เงินทอน, เอาต์พุต, utxo, แบ่ง';

  @override
  String get deskSetRowConfirmationsHint =>
      'จำนวนบล็อกที่การชำระเงินที่ได้รับต้องรอก่อนจะใช้ได้';

  @override
  String get deskSetSynConfirmations =>
      'ยืนยัน, บล็อก, ใช้ได้, ล็อก, รอดำเนินการ, รอ';

  @override
  String get deskSetRowPairShopHint =>
      'ผู้ติดต่อที่จับคู่แล้วซึ่งคุณอนุญาต ส่งใบแจ้งหนี้มาที่กระเป๋าเงินนี้ได้';

  @override
  String get deskSetSynPairShop =>
      'จับคู่, การจับคู่, ใบแจ้งหนี้, ร้านค้า, ศูนย์ซื้อขาย, กระดานเทรด, ผู้ขาย';

  @override
  String get deskSetRowTimeToPayHint => 'ใบแจ้งหนี้ชำระได้นานเท่าใด';

  @override
  String get deskSetSynTimeToPay => 'ใบแจ้งหนี้, หมดอายุ, กำหนด';

  @override
  String get deskSetSynDeviceName => 'ชื่ออุปกรณ์, เปลี่ยนชื่อ';

  @override
  String get deskSetRowLinkDeviceHint =>
      'ใช้กระเป๋าเงินนี้บนสองอุปกรณ์ จ่ายจากเครื่องไหนก็ได้ ทั้งสองเครื่องแสดงทุกการชำระเงิน';

  @override
  String get deskSetRowLinkDeviceInfo =>
      'ทั้งสองอุปกรณ์ต้องมีกระเป๋าเงินเดียวกันที่ตั้งค่าด้วยวลีกู้คืนเดียวกัน เชื่อมโยงอุปกรณ์อื่นได้หนึ่งเครื่อง';

  @override
  String get deskSetSynLinkDevice =>
      'เชื่อมโยงอุปกรณ์, จับคู่โทรศัพท์, อุปกรณ์ที่สอง, โทรศัพท์, ซิงค์, มือถือ, หลายอุปกรณ์';

  @override
  String get deskSetRowPauseSyncHint =>
      'การชำระเงินใหม่จะยังไม่แสดงบนอีกเครื่อง';

  @override
  String get deskSetSynPauseSync => 'ซิงค์, หยุดชั่วคราว, เชื่อมโยง, แชร์';

  @override
  String get deskSetSynTheme => 'โหมดมืด, โหมดสว่าง, สี, กลางคืน, dark mode';

  @override
  String get deskSetSynLanguage => 'ภาษา, แปล, ไทย, english, polski';

  @override
  String get deskSetRowScaleHint => 'ข้อความและตัวควบคุม ใหญ่ขึ้นหรือเล็กลง';

  @override
  String get deskSetSynScale =>
      'ซูม, ขนาด, ขนาดตัวอักษร, ใหญ่ขึ้น, เล็กลง, dpi';

  @override
  String get deskSetRowHideAmountsHint => 'จุดแทนยอดคงเหลือและจำนวน';

  @override
  String get deskSetSynHideAmounts =>
      'ความเป็นส่วนตัว, ซ่อนยอดเงิน, ปิดบัง, แชร์หน้าจอ, สตรีม';

  @override
  String get deskSetRowNodeServerHint =>
      'อ่านบล็อกเชนและส่งธุรกรรมของกระเป๋าเงินนี้';

  @override
  String get deskSetSynNodeServer => 'โหนด, เซิร์ฟเวอร์, โฮสต์, rpc, api, url';

  @override
  String get deskSetRowFailover => 'สลับโหนดอัตโนมัติ';

  @override
  String get deskSetRowFailoverHint =>
      'เมื่อโหนดหยุดตอบสนอง ใช้โหนดถัดไปที่ใช้งานได้';

  @override
  String get deskSetSynFailover => 'failover, สำรอง, อัตโนมัติ';

  @override
  String get deskSetRowMyNodeHint =>
      'ถามสถานะจากโหนดโดยตรง และให้เพิ่มสิทธิ์เจ้าของได้';

  @override
  String get deskSetSynMyNode =>
      'โหนดของตัวเอง, โหนดของฉัน, โฮสต์เอง, เจ้าของ, api secret';

  @override
  String get deskSetRowLocalNode => 'โหนดบนคอมพิวเตอร์เครื่องนี้';

  @override
  String get deskSetRowLocalNodeHint =>
      'รันโหนดของตัวเองที่นี่ ใช้พื้นที่ดิสก์หลายกิกะไบต์';

  @override
  String get deskSetSynLocalNode =>
      'โหนดภายในเครื่อง, โหนดในตัว, ฟูลโหนด, รันโหนด, ซิงค์เชน';

  @override
  String get deskSetRowLocalStartHint => 'ทำให้โหนดซิงค์อยู่ขณะที่แอปเปิด';

  @override
  String get deskSetSynLocalStart => 'เริ่มอัตโนมัติ, โหนดภายในเครื่อง';

  @override
  String get deskSetRowNetMode => 'โหมดการเชื่อมต่อ';

  @override
  String get deskSetSynNetMode =>
      'tor เท่านั้น, undercover, ออฟไลน์, kill switch, สวิตช์ฉุกเฉิน, โหนดเท่านั้น, vpn, ip, ความเป็นส่วนตัว, โหมดเครื่องบิน';

  @override
  String get deskSetRowStatusSiteHint =>
      'แสดงว่าโหนดและเซิร์ฟเวอร์ Epicbox ใดออนไลน์อยู่';

  @override
  String get deskSetSynStatusSite => 'สถานะ, สุขภาพ, ออนไลน์, ตรวจสอบ';

  @override
  String get deskSetRowAdvOutputsHint =>
      'หน้า เอาต์พุต: เหรียญที่รวมกันเป็นยอดคงเหลือ';

  @override
  String get deskSetSynAdvOutputs => 'utxo, เหรียญ, เอาต์พุต, แบ่ง, รวม';

  @override
  String get deskSetRowAdvTechHint =>
      'Kernel, slate ID และ commitment ในทุกธุรกรรม';

  @override
  String get deskSetSynAdvTech =>
      'kernel, slate, commitment, tx id, รายละเอียด';

  @override
  String get deskSetRowAdvSendoptsHint =>
      'ตัวเลือกเอาต์พุตและเงินทอนในหน้า ส่ง และใน ธุรกรรม';

  @override
  String get deskSetSynAdvSendopts =>
      'ค่าธรรมเนียม, เลือกเหรียญ, เอาต์พุต, เงินทอน';

  @override
  String get deskSetRowAdvServersHint =>
      'โฮสต์ เวลาตอบสนอง เวอร์ชัน และความสูง ในรายการเซิร์ฟเวอร์';

  @override
  String get deskSetSynAdvServers =>
      'เวลาตอบสนอง, เวลาแฝง, ping, ความสูง, เวอร์ชัน, โฮสต์';

  @override
  String get deskSetRowAdvHeightHint =>
      'เริ่มจากตรงไหน และ ลบรายการที่ยังไม่ยืนยัน ใน ตรวจยอดใหม่';

  @override
  String get deskSetSynAdvHeight => 'สแกนใหม่, ความสูง, บล็อก';

  @override
  String get deskSetRowAdvLocalHint =>
      'การรันโหนดบนคอมพิวเตอร์เครื่องนี้ ใน โหนด';

  @override
  String get deskSetSynAdvLocal => 'ฟูลโหนด, โหนดภายในเครื่อง';

  @override
  String get deskSetRowAdvLogsHint =>
      'ระดับบันทึกและไฟล์บันทึก ใน ไฟล์และบันทึก';

  @override
  String get deskSetSynAdvLogs => 'บันทึก, log, ดีบัก, วินิจฉัย';

  @override
  String get deskSetRowWalletRows => 'รายการกระเป๋าเงิน';

  @override
  String get deskSetRowWalletRowsHint =>
      'กระเป๋าเงินบนคอมพิวเตอร์เครื่องนี้ เปิดหรือนำออก';

  @override
  String get deskSetSynWalletRows =>
      'วอลเล็ต, สลับวอลเล็ต, วอลเล็ตอื่น, รายการ';

  @override
  String get deskSetRowCreateWalletHint => 'กระเป๋าเงินใหม่พร้อมวลีกู้คืนใหม่';

  @override
  String get deskSetSynCreateWallet => 'วอลเล็ตใหม่, เพิ่มวอลเล็ต';

  @override
  String get deskSetRowImportWalletsHint =>
      'จาก Epic Wallet รุ่นเก่าหรือโฟลเดอร์';

  @override
  String get deskSetSynImportWallets =>
      'ย้าย, วอลเล็ตเก่า, electron, gui wallet, โฟลเดอร์';

  @override
  String get deskSetRowRestoreWalletHint => 'จากวลีกู้คืน 24 คำ';

  @override
  String get deskSetSynRestoreWallet => 'seed, กู้คืน, วลีกู้คืน, mnemonic';

  @override
  String get deskSetRowWalletFolderHint => 'คีย์และฐานข้อมูลของกระเป๋าเงินนี้';

  @override
  String get deskSetSynWalletFolder =>
      'โฟลเดอร์ข้อมูล, ไดเรกทอรี, พาธ, ไฟล์, ตำแหน่ง';

  @override
  String get deskSetRowAppFilesHint => 'settings.toml และบันทึก';

  @override
  String get deskSetSynAppFiles =>
      'ไฟล์ตั้งค่า, settings.toml, config, toml, ไดเรกทอรี';

  @override
  String get deskSetRowLogLevelHint =>
      'ละเอียด เก็บบรรทัดมากขึ้น รายงานจะไม่มีที่อยู่';

  @override
  String get deskSetSynLogLevel => 'บันทึก, log, ดีบัก, ละเอียด';

  @override
  String get deskSetRowLogFilesHint => 'ล้างไฟล์บันทึกหรือเปิดโฟลเดอร์';

  @override
  String get deskSetSynLogFiles => 'บันทึก, log, ล้างบันทึก, ลบบันทึก';

  @override
  String get deskSetRowReportHint =>
      'อธิบายสิ่งที่ผิดพลาด แนบบันทึกของแอปที่ลบข้อมูลลับแล้วไปด้วยได้';

  @override
  String get deskSetSynReport =>
      'ข้อผิดพลาด, บั๊ก, ปัญหา, ช่วยเหลือ, แครช, รายงานข้อผิดพลาด';

  @override
  String get deskSetSynTour => 'ทัวร์, บทแนะนำ, แนะนำ, เริ่มต้นใช้งาน';

  @override
  String get deskSetRowSetup => 'ตั้งค่าอีกครั้ง';

  @override
  String get deskSetRowSetupHint => 'โหนดและการรับ ทีละขั้นตอน';

  @override
  String get deskSetSynSetup => 'ตั้งค่า, วิซาร์ด, ผู้ช่วย, ตั้งค่าใหม่';

  @override
  String get deskSetRowUpdatesHint => 'ตรวจหาเวอร์ชันใหม่';

  @override
  String get deskSetSynUpdates =>
      'อัปเดต, อัปเกรด, เวอร์ชันใหม่, ดาวน์โหลด, รีลีส';

  @override
  String get deskSetRowWebsite => 'เว็บไซต์';

  @override
  String get deskSetSynWebsite => 'เว็บไซต์, เว็บ, ไซต์, epic cash';

  @override
  String get deskSetSynSource =>
      'github, โค้ด, ซอร์สโค้ด, โอเพนซอร์ส, repository';

  @override
  String get deskSetSynPrivacyPolicy => 'ความเป็นส่วนตัว, นโยบาย, gdpr, ข้อมูล';

  @override
  String get deskSetAcctBackup => 'สำรองข้อมูล';

  @override
  String get deskSetAcctBalance => 'ยอดคงเหลือ';

  @override
  String get deskSetAcctRemove => 'ลบ';

  @override
  String get deskSetFrameBack => 'กระเป๋าเงิน';

  @override
  String get deskSetFrameBackTip => 'กลับไปที่กระเป๋าเงิน (Esc)';

  @override
  String deskSetFrameBackTo(String page) {
    return 'กลับไปที่ $page';
  }

  @override
  String get deskSetFrameEscKey => 'Esc';

  @override
  String get deskSetFrameEscHint => 'กลับไปที่กระเป๋าเงิน';

  @override
  String get deskSetFrameExperiment => 'ทดลอง';

  @override
  String get deskSetHelpReportButton => 'รายงาน…';

  @override
  String get deskSetHelpSetupAgain => 'ตั้งค่าอีกครั้ง';

  @override
  String get deskSetHelpSetupHint => 'โหนดและการรับ ทีละขั้นตอน';

  @override
  String get deskSetHelpStartAgain => 'เริ่มใหม่';

  @override
  String get deskSetHelpTourStart => 'เริ่มทัวร์';

  @override
  String get deskSetFilesFolders => 'โฟลเดอร์';

  @override
  String get deskSetNodeConnection => 'การเชื่อมต่อ';

  @override
  String get deskSetNodeFailover => 'สลับโหนดอัตโนมัติ';

  @override
  String get deskSetNodeStatus => 'สถานะ';

  @override
  String get deskSetPrivTorAll => 'Tor สำหรับทุกการเชื่อมต่อ';

  @override
  String get deskSetPrivServerStatus => 'สถานะเซิร์ฟเวอร์';

  @override
  String get deskSetPrivMode => 'โหมดการเชื่อมต่อ';

  @override
  String get deskSetTxSending => 'การส่ง';

  @override
  String get deskSetTxTorPayHint =>
      'Tor ทำงานเพื่อส่งและรับการชำระเงินที่ที่อยู่ Tor เท่านั้น โหนด ราคา และการอัปเดตยังคงใช้การตั้งค่าใน เครือข่ายและความเป็นส่วนตัว ทุกกระเป๋าเงิน';

  @override
  String get deskSetWalletsOnComputer => 'บนคอมพิวเตอร์เครื่องนี้';

  @override
  String get deskSetSearchKeyEnter => 'Enter';

  @override
  String get deskSetSearchKeyEsc => 'Esc';

  @override
  String get deskTorPayOff => 'ปิด';

  @override
  String get deskTorPayStarting => 'กำลังเริ่ม Tor · สำหรับการชำระเงินเท่านั้น';

  @override
  String get deskTorPayReady => 'กำลังรับ';

  @override
  String deskTorPayBlockedNodeOnly(String mode) {
    return 'ปิดในโหมด $mode: เชื่อมต่อเฉพาะโหนด';
  }

  @override
  String deskTorPayBlockedKill(String mode) {
    return 'ปิดในโหมด $mode: ไม่มีการเชื่อมต่อใด';
  }

  @override
  String get deskTorPayFailed => 'Tor เชื่อมต่อไม่สำเร็จ';

  @override
  String deskTorPayFailedWhy(String problem) {
    return 'Tor เชื่อมต่อไม่สำเร็จ: $problem';
  }

  @override
  String get deskTorPayRestOn =>
      'Tor สำหรับทุกการเชื่อมต่อ: เปิด (เครือข่ายและความเป็นส่วนตัว)';

  @override
  String get deskTorPayRestOff =>
      'Tor สำหรับทุกการเชื่อมต่อ: ปิด (เครือข่ายและความเป็นส่วนตัว)';

  @override
  String get deskRailTorForPayments => 'สำหรับการชำระเงิน';

  @override
  String get deskBarKeySearch => 'ช่องในหน้าแรก; ใน การตั้งค่า คือช่องค้นหา';

  @override
  String get deskBarKeySearchHere => 'ค้นหา ขณะอยู่ใน การตั้งค่า';

  @override
  String get deskHttpLocalTitle => 'เครือข่ายภายใน';

  @override
  String get deskHttpLocalSwitch => 'รับบนเครือข่ายภายใน';

  @override
  String get deskHttpPublicTitle => 'อินเทอร์เน็ต';

  @override
  String deskHttpPublicNote(String port) {
    return 'สำหรับกระเป๋าเงินบนอินเทอร์เน็ต เราเตอร์ต้องส่งต่อพอร์ต $port มาที่คอมพิวเตอร์เครื่องนี้';
  }

  @override
  String deskKitMethodHttpNotReachable(String port) {
    return 'เฉพาะเครือข่ายภายใน หากต้องการรับการชำระเงินจากอินเทอร์เน็ต เราเตอร์ต้องส่งต่อพอร์ต $port มาที่คอมพิวเตอร์เครื่องนี้';
  }

  @override
  String get sendRouteLinkHttps => 'ลิงก์ · HTTPS';

  @override
  String get sendRouteThisPhone => 'อุปกรณ์นี้';

  @override
  String get sendRouteThisComputer => 'คอมพิวเตอร์เครื่องนี้';

  @override
  String get sendRouteYourNetwork => 'เครือข่ายภายใน';

  @override
  String get sendRouteOverTor => 'ผ่าน Tor';

  @override
  String get sendRouteTorStarts => 'Tor จะเริ่มทำงานเมื่อคุณส่ง';

  @override
  String get sendRouteChange => 'เปลี่ยน';

  @override
  String sendRouteAddressesOf(String name) {
    return 'ที่อยู่ของ $name';
  }

  @override
  String sendRouteSemantics(String method, String host) {
    return 'ส่งด้วย $method ไปที่ $host';
  }

  @override
  String get sendHeldKillSwitch => 'สวิตช์ฉุกเฉินเปิดอยู่ ไม่มีการเชื่อมต่อใด';

  @override
  String get sendHeldNodeOnly => 'โหมดโหนดเท่านั้นเปิดอยู่ เชื่อมต่อเฉพาะโหนด';

  @override
  String get sendHeldTorOnly =>
      'โหมด Tor เท่านั้นเปิดอยู่ http:// ธรรมดาส่งผ่าน Tor ไม่ได้';

  @override
  String get sendHeldTorOn => 'Tor เปิดอยู่ http:// ธรรมดาส่งผ่าน Tor ไม่ได้';

  @override
  String get sendHeldFixKillSwitch => 'ปิดสวิตช์ฉุกเฉิน';

  @override
  String get sendHeldFixNodeOnly => 'ปิดโหมดโหนดเท่านั้น';

  @override
  String get sendHeldFixTorOnly => 'ปิดโหมด Tor เท่านั้น';

  @override
  String get sendHeldByKillSwitch => 'ปิดอยู่ขณะเปิดสวิตช์ฉุกเฉิน';

  @override
  String get sendHeldByNodeOnly => 'ปิดอยู่ขณะเปิดโหมดโหนดเท่านั้น';

  @override
  String get sendHeldByTorOnly => 'ปิดอยู่ขณะเปิดโหมด Tor เท่านั้น';

  @override
  String get sendHeldWhileTorOn => 'ปิดอยู่ขณะเปิด Tor';

  @override
  String get sendHeldModeNormal => 'โหมดการเชื่อมต่อ: การเชื่อมต่อทั้งหมด';

  @override
  String get sendHeldTorIsOff => 'Tor ปิดอยู่';

  @override
  String get sendNoAddress => 'ไม่มีที่อยู่ใช่ไหม?';

  @override
  String get sendWithoutConnection => 'ไม่ต้องเชื่อมต่อ:';

  @override
  String get sendPayInPerson => 'จ่ายแบบพบหน้า';

  @override
  String get sendPayByFile => 'ชำระด้วยไฟล์';

  @override
  String get sendIsSlateText => 'นี่คือข้อความการชำระเงิน ไม่ใช่ที่อยู่';

  @override
  String get sendOpenSlateText => 'เปิด';

  @override
  String get sendSendsTo => 'ส่งไปที่';

  @override
  String get sendProblemNotAddress =>
      'นี่ไม่ใช่ที่อยู่ และไม่มีผู้ติดต่อชื่อนี้';

  @override
  String get sendProblemOtherScheme =>
      'กระเป๋าเงินนี้ชำระไปยังที่อยู่แบบนี้ไม่ได้';

  @override
  String get sendProblemIncomplete => 'ที่อยู่นี้ดูเหมือนไม่ครบ';

  @override
  String get sendProblemOnion =>
      'นี่ไม่ใช่ที่อยู่ Tor ที่ครบถ้วน คัดลอกจากผู้รับอีกครั้ง';

  @override
  String get sendProblemPort => 'พอร์ตต้องอยู่ระหว่าง 1 ถึง 65535';

  @override
  String get sendProblemCredentials =>
      'ชำระไปยังที่อยู่ที่มีชื่อผู้ใช้อยู่ด้วยไม่ได้';

  @override
  String get sendProblemCharacters => 'ที่อยู่นี้มีอักขระที่ที่อยู่มีไม่ได้';

  @override
  String get sendProblemTooLong => 'ที่อยู่นี้ยาวเกินไป';

  @override
  String get sendProblemOwn => 'นี่คือที่อยู่ของกระเป๋าเงินนี้เอง';

  @override
  String get sendReachChecking => 'กำลังตรวจสอบ…';

  @override
  String sendReachNone(String host) {
    return 'ไม่มีกระเป๋าเงินตอบสนองที่ $host';
  }

  @override
  String sendReachNotWallet(String host) {
    return '$host ตอบสนอง แต่ไม่ใช่กระเป๋าเงิน Epic';
  }

  @override
  String get sendReachTheirOnion => 'ที่อยู่ Tor ของผู้รับ';

  @override
  String get sendReachOpenFirst =>
      'กระเป๋าเงินของผู้รับต้องเปิดอยู่จึงจะรับได้';

  @override
  String get sendReachCheckAddress => 'ตรวจสอบที่อยู่กับผู้รับ';

  @override
  String get sendReachTryAgain => 'ลองอีกครั้ง';

  @override
  String get sendFactVia => 'ผ่าน';

  @override
  String get sendFactHost => 'โฮสต์';

  @override
  String get sendFactConnection => 'การเชื่อมต่อ';

  @override
  String get sendFactNotEncrypted => 'ไม่ได้เข้ารหัส · http://';

  @override
  String get sendFactTor => 'Tor';

  @override
  String get sendFactTorStarts => 'เริ่มทำงานเมื่อคุณส่ง';

  @override
  String get sendFactOffline => 'กระเป๋าเงินของผู้รับออฟไลน์ได้';

  @override
  String get sendFactOnline => 'กระเป๋าเงินของผู้รับต้องเปิดอยู่';

  @override
  String get deskTfOpenTitle => 'เปิดไฟล์ชำระเงิน';

  @override
  String get deskTfOpenText =>
      'เลือกไฟล์เดียวหรือหลายไฟล์ กระเป๋าเงินจะอ่านแต่ละไฟล์ แล้วลงนาม ทำให้เสร็จ หรือส่งเข้าเครือข่าย';

  @override
  String get deskTfPickTitle => 'ไฟล์ชำระเงิน';

  @override
  String get deskTfResults => 'ไฟล์ที่เปิดแล้ว';

  @override
  String get deskTfWorking => 'กำลังดำเนินการ…';

  @override
  String deskTfSigned(String path) {
    return 'ลงนามแล้ว บันทึกไฟล์ตอบกลับไว้ที่ $path';
  }

  @override
  String get deskTfAlreadyPosted => 'ส่งเข้าเครือข่ายแล้ว';

  @override
  String deskTfInvoice(String amount) {
    return 'ใบแจ้งหนี้ $amount ตรวจสอบเพื่อชำระ';
  }

  @override
  String get deskTfReview => 'ตรวจสอบ';

  @override
  String get deskTfCreate => 'สร้างไฟล์ชำระเงิน';

  @override
  String get deskTfDropHint => 'หรือลากไฟล์มาวางที่นี่';

  @override
  String get deskSaToAddress => 'ส่งไปยังที่อยู่';

  @override
  String deskSaToContactSem(String name) {
    return 'ถึง $name';
  }

  @override
  String get netModesTitle => 'โหมดการเชื่อมต่อ';

  @override
  String get netModesAbout => 'เกี่ยวกับโหมดการเชื่อมต่อ';

  @override
  String get netModesGroup => 'โหมดการเชื่อมต่อ';

  @override
  String get netModesTag => '[NET]';

  @override
  String get netModesTopology => 'โครงสร้าง';

  @override
  String get netModesDevice => 'อุปกรณ์';

  @override
  String get netModesDeviceSub => 'กระเป๋าเงินนี้';

  @override
  String get netModesTorSub => 'ในตัว';

  @override
  String get netModesEpicboxSub => 'เซิร์ฟเวอร์';

  @override
  String get netModesNode => 'โหนด';

  @override
  String get netModesNodeSub => 'โหนดที่ใช้อยู่';

  @override
  String get netModesNetwork => 'เครือข่าย';

  @override
  String get netModesNetworkSub => 'peer';

  @override
  String get netModesPostElsewhere => 'ส่งเข้าเครือข่ายที่อื่น';

  @override
  String get netModesLeaves => 'ออกจากอุปกรณ์';

  @override
  String get netModesDirect => 'โดยตรง';

  @override
  String get netModesViaTor => 'ผ่าน Tor';

  @override
  String get netModesOptional => 'ไม่บังคับ';

  @override
  String get netModesAllTraffic => 'การรับส่งข้อมูลทั้งหมด';

  @override
  String get netModesOff => 'ปิด';

  @override
  String get netModesYes => 'ใช่';

  @override
  String get netModesNo => 'ไม่';

  @override
  String get netModesDescStandard =>
      'เชื่อมต่อโดยตรงกับโหนด กล่องข้อความ Epicbox และบริการที่คุณใช้ เมื่อเปิด Tor การชำระเงินจะผ่าน Tor';

  @override
  String get netModesDescNodeOnly =>
      'เชื่อมต่อเฉพาะโหนดที่ใช้อยู่ ผ่าน Tor เมื่อเปิด Tor ไว้ กล่องข้อความ Epicbox ลิงก์ อุปกรณ์ที่เชื่อมโยง และการตรวจสอบราคาและการอัปเดตปิดอยู่';

  @override
  String get netModesDescNodeOnlyNoTor =>
      'เชื่อมต่อเฉพาะโหนดที่ใช้อยู่ กล่องข้อความ Epicbox ลิงก์ อุปกรณ์ที่เชื่อมโยง และการตรวจสอบราคาและการอัปเดตปิดอยู่';

  @override
  String get netModesDescKillSwitch =>
      'ไม่มีการเชื่อมต่อใด แม้แต่โหนด การชำระเงินสร้างและทำให้เสร็จแบบออฟไลน์ แล้วส่งเข้าเครือข่ายจากอุปกรณ์ที่ออนไลน์';

  @override
  String netModesLiveLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count การเชื่อมต่อที่ใช้งานอยู่',
    );
    return '$_temp0';
  }

  @override
  String netModesDiagramLabel(String mode, String description) {
    return 'โครงสร้างเครือข่าย โหมด $mode: $description';
  }

  @override
  String get netModesModeTag => '[โหมด]';

  @override
  String get deskOldAppTitle => 'พบแอปเก่า';

  @override
  String deskOldAppBody(String app, String folder) {
    return '$app ยังอยู่ใน $folder';
  }

  @override
  String get deskOldAppTrash => 'ย้ายไปที่ถังขยะ';

  @override
  String get deskOldAppKeep => 'เก็บไว้';

  @override
  String deskOldAppTrashed(String app) {
    return 'ย้าย $app ไปที่ถังขยะแล้ว';
  }

  @override
  String deskOldAppNotTrashed(String app) {
    return 'ย้าย $app ไปที่ถังขยะไม่ได้';
  }

  @override
  String deskOvInflightMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'การชำระเงินอีก $count รายการกำลังดำเนินการ',
    );
    return '$_temp0';
  }

  @override
  String get deskOvInflightView => 'ดู';

  @override
  String get deskNoTorSetSynNetMode =>
      'ออฟไลน์, kill switch, สวิตช์ฉุกเฉิน, โหนดเท่านั้น, vpn, ip, ความเป็นส่วนตัว, โหมดเครื่องบิน';

  @override
  String get deskNoTorSetSearchTryWords =>
      'รหัสผ่าน,ความเป็นส่วนตัว,วลีกู้คืน,สำรอง,ค่าธรรมเนียม,โหนด,ล็อก';

  @override
  String get deskKitReachDismiss => 'ปิด';

  @override
  String deskErrKeyMissing(String name) {
    return 'ไฟล์ของ $name อยู่บนคอมพิวเตอร์เครื่องนี้ แต่คีย์ที่ใช้เปิดหายไปจากที่เก็บข้อมูลที่ปลอดภัย (บน Mac คือพวงกุญแจ) ใส่วลีกู้คืนของกระเป๋าเงินเพื่อเปิดอีกครั้ง ประวัติยังอยู่';
  }

  @override
  String get deskOnbUnlockUsePhrase => 'ใส่วลีกู้คืน';

  @override
  String get pairSeenAsNone => 'ไม่แสดงชื่อ';

  @override
  String get pairSeenAsAdd => 'เพิ่มชื่อ';

  @override
  String get pairSeenAsOptional => 'เว้นว่างไว้เพื่อจับคู่โดยไม่ใช้ชื่อ';

  @override
  String get pairUnnamed => 'กระเป๋าเงินไม่มีชื่อ';

  @override
  String pairDefaultLabel(int n) {
    return 'ผู้ติดต่อ $n';
  }

  @override
  String deskSendErrOwnNamed(String wallet) {
    return 'นี่คือ “$wallet” กระเป๋าเงินที่เปิดอยู่ตอนนี้ หากต้องการจ่ายเข้ากระเป๋าเงินนี้ ให้เปิดกระเป๋าเงินอื่นก่อน';
  }

  @override
  String get deskConLabelTitle => 'ป้ายกำกับ';

  @override
  String get deskConLabelWallet => 'แค่กระเป๋าเงิน';

  @override
  String get deskConLabelExchange => 'ศูนย์ซื้อขาย';

  @override
  String get deskConLabelVendor => 'ร้านค้า';

  @override
  String get deskConLabelService => 'บริการ';

  @override
  String get deskConLabelDefault => 'ค่าเริ่มต้น';

  @override
  String deskConLabelCurrent(String name) {
    return 'ป้ายกำกับ: $name';
  }

  @override
  String get deskUpdStripAct => 'อัปเดต';

  @override
  String sasAllowOffLine(String name) {
    return 'ใบแจ้งหนี้จาก $name ปิดอยู่';
  }

  @override
  String get contactAllowFinishCheck => 'ตรวจสอบคีย์ให้เสร็จก่อน';

  @override
  String sasAllowInvoicesHintDesktop(String name) {
    return 'กระเป๋าเงินของ $name ขอให้คุณชำระเงินได้ จะไม่มีการชำระเงินหากไม่ใส่รหัสผ่านกระเป๋าเงิน';
  }

  @override
  String get deskOvBalance => 'ยอดคงเหลือ';

  @override
  String deskOvSpendableNow(String amount) {
    return 'ใช้ได้ตอนนี้ $amount';
  }

  @override
  String get deskNodeFitTitle => 'คอมพิวเตอร์เครื่องนี้ควรรันโหนดไหม?';

  @override
  String get deskNodeFitDescription =>
      'มี 2 คำถาม เปลี่ยนได้ทุกเมื่อที่ การตั้งค่า › โหนด';

  @override
  String get deskNodeFitOpenQ => 'ปกติเปิดกระเป๋าเงินนานแค่ไหน?';

  @override
  String get deskNodeFitOpenDay => 'เกือบทั้งวัน';

  @override
  String get deskNodeFitOpenHours => 'หนึ่งถึงสองชั่วโมง';

  @override
  String get deskNodeFitOpenMinutes => 'ไม่กี่นาที';

  @override
  String deskNodeFitOpenHint(int hours) {
    return 'ช่วงนี้: ประมาณ $hours ชั่วโมงต่อวัน';
  }

  @override
  String get deskNodeFitOpenHintUnder => 'ช่วงนี้: น้อยกว่าหนึ่งชั่วโมงต่อวัน';

  @override
  String get deskNodeFitNetQ => 'การเชื่อมต่ออินเทอร์เน็ต';

  @override
  String get deskNodeFitNetFree => 'ไม่จำกัดข้อมูล';

  @override
  String get deskNodeFitNetMetered => 'จำกัดข้อมูลหรือมือถือ';

  @override
  String get deskNodeFitNetHintFree => 'Windows แจ้งว่า: ไม่จำกัดข้อมูล';

  @override
  String get deskNodeFitNetHintMetered => 'Windows แจ้งว่า: จำกัดข้อมูล';

  @override
  String get deskNodeFitDisk => 'พื้นที่ดิสก์';

  @override
  String deskNodeFitDiskFree(String free, String chain) {
    return 'ว่าง $free บล็อกเชนใช้ประมาณ $chain';
  }

  @override
  String deskNodeFitDiskUnknown(String chain) {
    return 'บล็อกเชนใช้ประมาณ $chain';
  }

  @override
  String deskNodeFitFound(String size) {
    return 'พบข้อมูลบล็อกเชน $size ในคอมพิวเตอร์เครื่องนี้ ใช้ซ้ำได้';
  }

  @override
  String get deskNodeFitGood => 'เหมาะสม';

  @override
  String get deskNodeFitGoodText =>
      'โหนดซิงค์อยู่ตลอดที่เปิดกระเป๋าเงิน การค้นหาข้อมูลเป็นส่วนตัว และช่วยเครือข่าย';

  @override
  String get deskNodeFitWait => 'ใช้ได้ แต่ต้องรอทุกครั้ง';

  @override
  String get deskNodeFitWaitText =>
      'ทุกครั้งที่เปิดกระเป๋าเงิน โหนดจะตามบล็อกที่ขาดไปก่อน';

  @override
  String get deskNodeFitPublic => 'โหนดสาธารณะเหมาะกว่า';

  @override
  String get deskNodeFitPublicText =>
      'การเปิดสั้น ๆ หมดไปกับการตามให้ทัน กระเป๋าเงินจึงช้าลงและเครือข่ายได้ประโยชน์น้อย';

  @override
  String get deskNodeFitMetered => 'ระวังการดาวน์โหลดครั้งแรก';

  @override
  String deskNodeFitMeteredText(String size) {
    return 'การซิงค์ครั้งแรกดาวน์โหลดประมาณ $size ควรเริ่มบนการเชื่อมต่อที่ไม่จำกัดข้อมูล';
  }

  @override
  String get deskNodeFitNoSpace => 'พื้นที่ว่างไม่พอ';

  @override
  String deskNodeFitNoSpaceText(String chain, String floor) {
    return 'บล็อกเชนใช้ประมาณ $chain และต้องเหลือพื้นที่ว่างในไดรฟ์นี้อีก $floor';
  }

  @override
  String get deskNodeFitCapDay => 'ซิงค์อยู่เกือบตลอดเวลา';

  @override
  String get deskNodeFitCapDaySub => 'และส่งต่อบล็อกให้โหนดอื่น';

  @override
  String get deskNodeFitCapHours => 'ตามให้ทันทุกครั้งที่เปิด';

  @override
  String get deskNodeFitCapHoursSub => 'จากนั้นซิงค์อยู่ตลอดที่เปิดแอป';

  @override
  String get deskNodeFitCapMinutes => 'ส่วนใหญ่กำลังตามให้ทัน';

  @override
  String get deskNodeFitCapMinutesSub =>
      'กระเป๋าเงินปิดก่อนที่โหนดจะซิงค์เสร็จ';

  @override
  String get deskNodeFitInSync => 'ซิงค์แล้ว';

  @override
  String get deskNodeFitCatchingUp => 'กำลังตามให้ทัน';

  @override
  String get deskNodeFitThisComputer => 'คอมพิวเตอร์เครื่องนี้';

  @override
  String get deskNodeFitChipPrivate => 'ค้นหาแบบส่วนตัว';

  @override
  String get deskNodeFitChipNetwork => 'ช่วยเครือข่าย';

  @override
  String get deskNodeFitChipInSync => 'ซิงค์ขณะเปิดอยู่';

  @override
  String deskNodeFitDownload(String size) {
    return 'ดาวน์โหลดครั้งแรกประมาณ $size';
  }

  @override
  String get deskNodeFitDontShow => 'ไม่ต้องแสดงอีก';

  @override
  String get deskNodeFitStart => 'เริ่มโหนดในเครื่อง';

  @override
  String get deskNodeFitStartAnyway => 'เริ่มต่อไป';

  @override
  String get deskNodeFitKeepPublic => 'ใช้โหนดสาธารณะต่อ';

  @override
  String get deskNodeFitNotNow => 'ไว้ทีหลัง';

  @override
  String get deskNodeFitInUse =>
      'กำลังใช้โหนดในเครื่อง ดูการตั้งค่าได้ที่ การตั้งค่า › โหนด';

  @override
  String get deskNodeFitOpenCheck => 'เปิดการตรวจความเหมาะสม';

  @override
  String get deskNodeFitStarted => 'เริ่มโหนดในเครื่องแล้ว';

  @override
  String deskNodeFitStartedText(String host) {
    return 'กระเป๋าเงินใช้งานผ่าน $host จนกว่าโหนดจะซิงค์เสร็จ';
  }

  @override
  String get deskNodeFitStartedAlone =>
      'ยอดคงเหลือและการส่งต้องรอจนกว่าโหนดจะซิงค์เสร็จ';

  @override
  String get deskTrayOpen => 'เปิดกระเป๋าเงิน';

  @override
  String deskTrayNode(String state) {
    return 'โหนด: $state';
  }

  @override
  String deskTrayHeight(String height) {
    return 'ความสูง $height';
  }

  @override
  String deskTrayEpicbox(String state) {
    return 'Epicbox: $state';
  }

  @override
  String get deskSetNodeBackgroundNoTray =>
      'เดสก์ท็อปนี้ไม่มีถาดระบบ การปิดหน้าต่างจึงเป็นการออกจากแอป';

  @override
  String get deskE1ErrCannotPay =>
      'ลิงก์นี้ไม่ได้ระบุกล่องข้อความที่กระเป๋าเงินนี้เข้าถึงได้';

  @override
  String get deskE1ErrMessageInvalid =>
      'ข้อความยาวเกินไปหรือมีอักขระที่ไม่รองรับ';

  @override
  String get deskE1ErrFinalized => 'สำเร็จแล้ว';

  @override
  String get deskE1ErrWrongNetwork => 'ลิงก์นี้เป็นของเครือข่ายอื่น';

  @override
  String get deskE1ErrCodeExpired => 'โค้ดนี้หมดอายุแล้ว';

  @override
  String get deskE1ErrNotLink => 'ไม่ใช่ลิงก์ epic1';

  @override
  String get deskE1ErrRelayInvalid =>
      'ไม่ใช่ที่อยู่กล่องข้อความ ใช้ โฮสต์ หรือ โฮสต์:พอร์ต';

  @override
  String get deskE1ErrSavedTx => 'ไม่ใช่ไฟล์ชำระเงิน';

  @override
  String get deskE1ErrWalletTooNew =>
      'สร้างโดยแอปเวอร์ชันใหม่กว่า อัปเดตเพื่อเปิดกระเป๋าเงินนี้';

  @override
  String get deskE1PaymentStopped =>
      'หยุดการชำระเงินแล้ว ไม่มีสิ่งใดถูกส่งเข้าเครือข่าย';

  @override
  String get deskE1SameCodeTwice => 'อุปกรณ์สองเครื่องตอบด้วยโค้ดเดียวกัน';

  @override
  String get deskE1ShowNewCode => 'แสดงโค้ดใหม่';

  @override
  String get deskIpRequestTitle => 'ขอชำระแบบพบหน้า';

  @override
  String get deskIpPayTitle => 'จ่ายแบบพบหน้า';

  @override
  String get deskIpReceiveTitle => 'รับแบบพบหน้า';

  @override
  String get deskIpPayRequestTitle => 'จ่ายตามคำขอ';

  @override
  String get deskIpMakeCode => 'แสดงโค้ด';

  @override
  String get deskIpCodeLeadRequest => 'ผู้จ่ายสแกนโค้ดนี้หรือวางข้อความของโค้ด';

  @override
  String get deskIpCodeLeadPay =>
      'อุปกรณ์อีกเครื่องสแกนโค้ดนี้หรือวางข้อความของโค้ด';

  @override
  String get deskIpCodeText => 'โค้ดแบบข้อความ';

  @override
  String get deskIpCodeOf => 'โค้ดแบบพบหน้า';

  @override
  String deskIpExpiresIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'หมดอายุในอีกประมาณ $count นาที',
    );
    return '$_temp0';
  }

  @override
  String get deskIpWaiting => 'กำลังรอคำตอบ…';

  @override
  String deskIpCheckPayer(String code) {
    return 'อุปกรณ์ของผู้จ่ายแสดง $code ไหม?';
  }

  @override
  String deskIpCheckOther(String code) {
    return 'อุปกรณ์อีกเครื่องแสดง $code ไหม?';
  }

  @override
  String get deskIpMatches => 'ตรงกัน';

  @override
  String get deskIpDifferent => 'ไม่ตรงกัน';

  @override
  String get deskIpSent => 'ส่งแล้ว';

  @override
  String get deskIpReceived => 'ได้รับแล้ว';

  @override
  String get deskIpPasteAnswer => 'วางคำตอบ';

  @override
  String get deskIpScanAnswer => 'สแกนคำตอบ';

  @override
  String get deskIpAnswerLabel => 'คำตอบ';

  @override
  String get deskIpNotAnswer => 'ไม่ใช่คำตอบของโค้ดนี้';

  @override
  String get deskIpReceiveButton => 'รับ';

  @override
  String get deskIpPayButton => 'จ่าย';

  @override
  String get deskIpCheckTitle => 'โค้ดตรวจสอบ';

  @override
  String get deskIpCheckLead => 'อุปกรณ์อีกเครื่องต้องแสดงโค้ดเดียวกัน';

  @override
  String get deskIpAnswerLead =>
      'อุปกรณ์อีกเครื่องสแกนคำตอบนี้หรือวางข้อความของคำตอบ';

  @override
  String get deskIpAnswerOf => 'คำตอบแบบพบหน้า';

  @override
  String get deskIpScanTitle => 'สแกนโค้ด';

  @override
  String get deskIpScanAim => 'เล็งกล้องไปที่โค้ดบนอุปกรณ์อีกเครื่อง';

  @override
  String get deskIpPostFailed => 'ส่งคำตอบไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get deskE1PhCopyLink => 'คัดลอกลิงก์';

  @override
  String get deskE1PhAmount => 'จำนวน';

  @override
  String get deskE1PhMessage => 'ข้อความ (ไม่บังคับ)';

  @override
  String get deskE1PhMakeLink => 'สร้างลิงก์';

  @override
  String deskE1PhLinkAsks(String amount) {
    return 'ขอ $amount';
  }

  @override
  String get deskE1PhAnyAmount => 'จำนวนใดก็ได้';

  @override
  String get deskE1PhSettings => 'การตั้งค่า';

  @override
  String get deskE1PhPayInPerson => 'จ่ายแบบพบหน้า';

  @override
  String get deskE1PhReview => 'ตรวจสอบ';

  @override
  String get deskE1PhTo => 'ถึง';

  @override
  String get deskE1PhNote => 'ข้อความ';

  @override
  String get deskE1PhSend => 'ส่ง';

  @override
  String get deskE1PhWaiting => 'กำลังรอผู้รับ';

  @override
  String get deskE1PhCancelUnlock => 'ยกเลิกและปลดล็อก';

  @override
  String get deskE1PhCancelled => 'ยกเลิกการชำระเงินแล้ว เหรียญกลับมาใช้ได้';

  @override
  String get deskE1PhSent => 'ส่งแล้ว';

  @override
  String get deskE1PhDone => 'เสร็จสิ้น';

  @override
  String get deskE1SetSwitch => 'epic1';

  @override
  String get deskE1SetInfo =>
      'จ่ายและรับชำระด้วยที่อยู่ epic1 ของกระเป๋าเงินนี้และลิงก์ของที่อยู่นั้น แบบพบหน้า และด้วยไฟล์ epic1 หน้า รับ แสดงที่อยู่ epic1 ก่อน เมื่อปิด จะเปิดสิ่งเหล่านี้ไม่ได้ ทุกกระเป๋าเงิน';

  @override
  String get deskE1SetSyn => 'epic1, ปิดผนึก, ลิงก์, พบหน้า, โค้ด';

  @override
  String get deskE1LinkTitle => 'ลิงก์ epic1';

  @override
  String get deskE1CopyLink => 'คัดลอกลิงก์';

  @override
  String get deskE1MakeLink => 'สร้างลิงก์';

  @override
  String deskE1LinkAsks(String amount) {
    return 'ขอ $amount';
  }

  @override
  String get deskE1AnyAmount => 'จำนวนใดก็ได้';

  @override
  String get deskE1InPerson => 'พบหน้า';

  @override
  String get deskE1InPersonSub => 'โค้ดที่ผู้จ่ายอ่านจากหน้าจอนี้';

  @override
  String get deskE1RequestInPerson => 'ขอชำระแบบพบหน้า';

  @override
  String get deskE1SendField => 'ลิงก์ epic1 หรือผู้ติดต่อ';

  @override
  String get deskE1SendFieldHint => 'วางลิงก์ epic1';

  @override
  String get deskE1SendFieldSem => 'ลิงก์ epic1';

  @override
  String get deskE1Review => 'ตรวจสอบ';

  @override
  String get deskE1ReviewTitle => 'ตรวจสอบการชำระเงิน';

  @override
  String get deskE1To => 'ถึง';

  @override
  String get deskE1Send => 'ส่ง';

  @override
  String get deskE1Waiting => 'รอผู้รับ';

  @override
  String get deskE1CancelUnlock => 'ยกเลิกและปลดล็อก';

  @override
  String get deskE1Cancelled => 'ยกเลิกการชำระเงินแล้ว';

  @override
  String get deskE1Done => 'เสร็จ';

  @override
  String get deskE1PayInPerson => 'จ่ายแบบพบหน้า';

  @override
  String get deskE1Back => 'ย้อนกลับ';

  @override
  String get deskSendFileFor => 'สำหรับ';

  @override
  String get deskSendFileForHelp =>
      'ไฟล์สำหรับผู้ติดต่อที่จับคู่แล้วจะถูกปิดผนึก: เปิดได้เฉพาะกระเป๋าเงินของผู้ติดต่อนั้น';

  @override
  String get deskImpFrom => 'จาก';

  @override
  String get deskE1Sealed => 'ปิดผนึกด้วย epic1';

  @override
  String deskE1SpokenSealed(String row) {
    return '$row ปิดผนึกด้วย epic1';
  }

  @override
  String get deskPaySendingInPerson => 'กำลังส่งแบบพบหน้า';

  @override
  String get deskInvIssuerWaitingInPerson =>
      'รอคำตอบจากกระเป๋าเงินอีกฝ่าย ไม่มีการชำระเงินจนกว่ากระเป๋าเงินนั้นจะอนุมัติ';

  @override
  String deskIpOnlineLine(String host) {
    return 'คำตอบจะกลับมาทางออนไลน์ · $host';
  }

  @override
  String get deskIpOnlineSending => 'กำลังส่งคำตอบทางออนไลน์…';

  @override
  String get deskIpOnlineDown =>
      'เข้าถึงเซิร์ฟเวอร์ Epicbox ไม่ได้ · กำลังลองอีกครั้ง';

  @override
  String get deskIpOnlineTitle => 'คำตอบออนไลน์';

  @override
  String get deskIpOnlineServer => 'เซิร์ฟเวอร์ Epicbox';

  @override
  String get deskIpOnlineStatus => 'สถานะ';

  @override
  String get deskIpOnlineTimeLeft => 'เวลาที่เหลือ';

  @override
  String deskIpOnlineMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ประมาณ $count นาที',
    );
    return '$_temp0';
  }

  @override
  String get deskIpStepPosting => 'กำลังส่งคำตอบ…';

  @override
  String get deskIpStepSent => 'ส่งคำตอบแล้ว';

  @override
  String get deskIpStepReceived => 'ได้รับคำตอบแล้ว';

  @override
  String get deskIpStepDown => 'เข้าถึงไม่ได้ กำลังลองอีกครั้ง';

  @override
  String get deskIpStepFailed => 'ส่งไม่สำเร็จ';

  @override
  String get deskIpStepCancelled => 'ยกเลิกแล้ว';

  @override
  String get deskIpOnlineCancel => 'ยกเลิกคำตอบออนไลน์';

  @override
  String get deskIpOnlineCancelCode =>
      'จากนั้นสแกนหรือวางคำตอบของอุปกรณ์อีกเครื่อง';

  @override
  String get deskIpOnlineCancelAnswer => 'จากนั้นอุปกรณ์อีกเครื่องจะสแกนคำตอบ';

  @override
  String get deskIpOnlineDetails => 'รายละเอียด';

  @override
  String deskPaySendingVia(String via) {
    return 'กำลังส่ง $via';
  }

  @override
  String deskPayArrivingVia(String via) {
    return 'กำลังมาถึง $via';
  }

  @override
  String txSpokenSendingVia(String amount, String via) {
    return 'กำลังส่ง $amount $via';
  }

  @override
  String txSpokenReceivingVia(String amount, String via) {
    return 'กำลังรับ $amount $via';
  }

  @override
  String txSpokenSentVia(String amount, String via) {
    return 'ส่ง $amount $via แล้ว';
  }

  @override
  String txSpokenReceivedVia(String amount, String via) {
    return 'ได้รับ $amount $via';
  }

  @override
  String txSpokenCancelledSendVia(String amount, String via) {
    return 'ยกเลิกการส่ง $amount $via';
  }

  @override
  String txSpokenCancelledReceiveVia(String amount, String via) {
    return 'ยกเลิกการรับ $amount $via';
  }

  @override
  String txViaPhrase(String via) {
    String _temp0 = intl.Intl.selectLogic(via, {
      'file': 'ผ่านไฟล์',
      'link': 'ผ่านลิงก์ epic1',
      'inPerson': 'แบบพบหน้า',
      'epicbox': 'ผ่าน Epicbox',
      'http': 'ผ่าน HTTP',
      'tor': 'ผ่าน Tor',
      'qr': 'ผ่าน QR',
      'other': 'ด้วยวิธีอื่น',
    });
    return '$_temp0';
  }

  @override
  String deskTxCancelOutgoingViaBody(String amount, String via) {
    return '$amount EPIC $via ยังไม่มีการชำระเงิน การยกเลิกไม่มีค่าธรรมเนียมและมีผลแน่นอน';
  }

  @override
  String deskTxCancelNotPostedViaBody(String amount, String via) {
    return '$amount EPIC $via การชำระเงินนี้ยังอาจสำเร็จได้ในภายหลัง';
  }

  @override
  String get deskOvScan => 'สแกน';

  @override
  String get deskQrHiddenReply =>
      'แสดงให้กระเป๋าเงินของผู้ส่ง เฉพาะกระเป๋าเงินนั้นเท่านั้นที่ใช้ได้';

  @override
  String get deskQrHiddenPaid =>
      'แสดงให้กระเป๋าเงินที่ขอชำระเงิน เฉพาะกระเป๋าเงินนั้นเท่านั้นที่ใช้ได้';

  @override
  String get deskQrTimedOutBody => 'แสดงอีกครั้งเมื่ออุปกรณ์อีกเครื่องพร้อม';

  @override
  String get deskQrCannotShow => 'ไม่สามารถแสดงไฟล์นี้เป็นโค้ด QR ได้';

  @override
  String get deskQrAimPayment => 'หันกล้องไปที่ QR ชำระเงินบนอุปกรณ์อีกเครื่อง';

  @override
  String get deskQrAimReply => 'หันกล้องไปที่ QR คำตอบบนอุปกรณ์อีกเครื่อง';

  @override
  String get deskQrAimAny =>
      'หันกล้องไปที่โค้ดของการชำระเงิน การตอบกลับ ใบแจ้งหนี้ หรือการชำระเงินที่เสร็จแล้ว';

  @override
  String get deskQrNotTx => 'นี่ไม่ใช่โค้ด QR ชำระเงิน';

  @override
  String get deskQrScannedName => 'โค้ด QR ที่สแกน';

  @override
  String get deskQrPastedName => 'ข้อความที่วาง';

  @override
  String get deskSetTxQrHint =>
      'จ่ายและรับชำระโดยแสดงและสแกนธุรกรรมเป็นโค้ด QR เคลื่อนไหว ไม่ต้องใช้เครือข่าย บนคอมพิวเตอร์เครื่องนี้มาพร้อมกับ โอนไฟล์: แสดงโค้ด QR และ สแกนโค้ด อยู่ข้างปุ่มไฟล์';

  @override
  String get deskQrScanImport => 'หรือสแกนการชำระเงินหรือใบแจ้งหนี้เป็นโค้ด QR';

  @override
  String get deskScanStarting => 'กำลังเปิดกล้อง…';

  @override
  String get deskScanAim => 'ถือโค้ดไว้หน้ากล้อง';

  @override
  String get deskScanTryAgain => 'ลองอีกครั้ง';

  @override
  String get deskScanDeniedWindows =>
      'การเข้าถึงกล้องปิดอยู่ใน การตั้งค่า Windows › ความเป็นส่วนตัวและความปลอดภัย › กล้อง';

  @override
  String get deskScanDeniedMac =>
      'การเข้าถึงกล้องปิดอยู่ใน การตั้งค่าระบบ › ความเป็นส่วนตัวและความปลอดภัย › กล้อง';

  @override
  String get deskScanDeniedLinux => 'แอปนี้ไม่ได้รับอนุญาตให้เปิดกล้อง';

  @override
  String get deskScanUnsupportedLinux =>
      'ระบบนี้ไม่มีส่วนรองรับกล้อง (GStreamer)';

  @override
  String get deskScanUnsupportedWindows => 'ไม่มีฟีเจอร์สื่อของ Windows';

  @override
  String get deskScanUnsupportedOther => 'ระบบนี้ไม่มีส่วนรองรับกล้อง';

  @override
  String get deskScanBusy => 'แอปอื่นกำลังใช้กล้องอยู่';

  @override
  String get deskScanFailed => 'กล้องไม่เริ่มทำงาน';

  @override
  String get deskScanNoPicture => 'กล้องไม่ส่งภาพมา';

  @override
  String get deskScanDark => 'ภาพจากกล้องเป็นสีดำ ฝาปิดกล้องอาจปิดอยู่';

  @override
  String get deskScanUnplugged => 'กล้องถูกถอดออก';

  @override
  String get deskScanReaderFailed => 'ตัวอ่าน QR ไม่เริ่มทำงาน';

  @override
  String get deskScanNoCamera => 'ไม่พบกล้อง วางโค้ดแทน';

  @override
  String get phoneKitReady => 'พร้อม';

  @override
  String get phoneKitReconnecting => 'กำลังเชื่อมต่อใหม่';

  @override
  String get phoneKitAvailable => 'ใช้ได้';

  @override
  String phoneKitLeaves(String amount, String fee) {
    return 'จะเหลือ $amount หลังหักค่าธรรมเนียม $fee';
  }

  @override
  String get phoneKitBack => 'กลับ';

  @override
  String get phoneKitDeleteDigit => 'ลบตัวเลขล่าสุด';

  @override
  String phoneKitPinDigits(int count, int total) {
    return 'ใส่แล้ว $count จาก $total หลัก';
  }

  @override
  String get phoneKitSwapCurrency => 'สลับสกุลเงิน';

  @override
  String get phoneKitStepDone => 'เสร็จแล้ว';

  @override
  String get phoneKitStepNow => 'กำลังดำเนินการ';

  @override
  String get phoneKitStepLater => 'ยังไม่เริ่ม';

  @override
  String get phoneSettingsSearchHint => 'ค้นหาการตั้งค่า';

  @override
  String get phoneSettingsNoMatch => 'ไม่พบรายการ';

  @override
  String get phoneSettingsPhraseLine =>
      'เปิดกระเป๋าเงินนี้ได้บนอุปกรณ์ทุกเครื่อง';

  @override
  String get phoneSettingsBackedUp => 'สำรองแล้ว';

  @override
  String get phoneSettingsPhraseBackedUp => 'สำรองวลีกู้คืนแล้ว';

  @override
  String get phoneSettingsUnlocking => 'การปลดล็อก';

  @override
  String get phoneSettingsBiometrics => 'ชีวมิติ';

  @override
  String get phoneSettingsBiometricsLine => 'ใบหน้าหรือลายนิ้วมือ';

  @override
  String get phoneSettingsPinWord => 'PIN';

  @override
  String phoneSettingsLocksAfter(String time) {
    return 'ล็อกหลัง $time';
  }

  @override
  String phoneSettingsAutoLockFootnote(String time) {
    return 'กระเป๋าเงินจะล็อกเองเมื่อไม่ได้เปิดแอปเป็นเวลา $time';
  }

  @override
  String get phoneSettingsLockNow => 'ล็อกตอนนี้';

  @override
  String phoneSettingsMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count นาที',
    );
    return '$_temp0';
  }

  @override
  String get phoneSettingsOneHour => '1 ชั่วโมง';

  @override
  String get phoneSettingsAutoLockSub =>
      'ล็อกกระเป๋าเงินเมื่อไม่ได้เปิดแอปนานเท่านี้';

  @override
  String get phoneSettingsPickerNote => 'แตะตัวเลือกเพื่อบันทึกและปิดแผ่นนี้';

  @override
  String get phoneSettingsPassphrase => 'วลีผ่านเพิ่มเติม';

  @override
  String get phoneSettingsPassphraseLine => 'รหัสลับที่ยาวกว่า ใช้แทน PIN';

  @override
  String get phoneSettingsSecurityHelp1 =>
      'PIN หรือชีวมิติใช้ปลดล็อกกระเป๋าเงินบนอุปกรณ์นี้';

  @override
  String get phoneSettingsSecurityHelp2 =>
      'วลีกู้คืนใช้เปิดกระเป๋าเงินบนอุปกรณ์อื่น';

  @override
  String get phoneSettingsSecurityHelp3 =>
      'วลีผ่านเปลี่ยนกระเป๋าเงินที่วลีกู้คืนเปิดได้ หากไม่มีจะเปิดกระเป๋าเงินเปล่า';

  @override
  String get phoneSettingsNetworkHelp =>
      'โหมดการเชื่อมต่อกำหนดว่าจะซ่อนการรับส่งข้อมูลของกระเป๋าเงินมากเพียงใดและใช้เซิร์ฟเวอร์ใด';

  @override
  String get phoneSettingsWalletHelp1 =>
      'การส่งออกบันทึกข้อมูลกระเป๋าเงินลงในไฟล์ที่คุณเก็บไว้';

  @override
  String get phoneSettingsWalletHelp2 =>
      'การลบกระเป๋าเงินจะนำออกจากอุปกรณ์นี้ มีเพียงวลีกู้คืนที่นำกลับมาได้';

  @override
  String get phoneSettingsPayments => 'การชำระเงิน';

  @override
  String get phoneSettingsPayWays => 'วิธีจ่ายและรับชำระ';

  @override
  String get phoneSettingsPaymentsHelp1 =>
      'วิธีชำระเงินที่ปิดอยู่จะไม่แสดงเมื่อส่งหรือขอจำนวน';

  @override
  String get phoneSettingsPaymentsHelp2 =>
      'เซิร์ฟเวอร์ Epicbox เก็บการชำระเงินไว้จนกว่ากระเป๋าเงินของผู้รับจะออนไลน์ พบหน้า และ ด้วยไฟล์ ใช้ได้โดยไม่ต้องมีเซิร์ฟเวอร์';

  @override
  String get phoneSettingsPaymentsHelp3 =>
      'การเลือกเหรียญกำหนดว่าการชำระเงินจะใช้เหรียญใด';

  @override
  String get phoneSettingsEpicboxLine =>
      'รับและส่งไปยังที่อยู่ Epicbox แบบเดิม ผู้ติดต่อ อุปกรณ์ที่เชื่อมโยง ลิงก์ epic1 และการจับคู่ใช้กล่องข้อความและทำงานต่อได้เมื่อปิดสวิตช์นี้';

  @override
  String get phoneSettingsInPerson => 'พบหน้า';

  @override
  String get phoneSettingsInPersonLine => 'อุปกรณ์สองเครื่องแสดงโค้ดให้กัน';

  @override
  String get phoneSettingsWithFile => 'ด้วยไฟล์';

  @override
  String get phoneSettingsWithFileLine => 'ไฟล์ชำระเงินที่ส่งไปมา';

  @override
  String get phoneSettingsTorAddress => 'ที่อยู่ Tor';

  @override
  String get phoneSettingsTorAddressLine =>
      'ส่งถึงอุปกรณ์นี้โดยตรง ต้องใช้ Tor';

  @override
  String get phoneSettingsSplitLine => 'แบ่งเงินทอนเป็นหลายเหรียญ';

  @override
  String get phoneSettingsInvoicesLine => 'ใครขอให้คุณจ่ายได้ และได้นานเท่าใด';

  @override
  String get phoneSettingsFailoverLine => 'หากโหนดไม่ตอบสนอง ให้ใช้โหนดอื่น';

  @override
  String get phoneSettingsServerStatus => 'สถานะเซิร์ฟเวอร์';

  @override
  String phoneSettingsServerStatusLine(String host) {
    return 'ถาม $host ว่าเซิร์ฟเวอร์ใดทำงานอยู่';
  }

  @override
  String get phoneSettingsExport => 'ส่งออกข้อมูลกระเป๋าเงิน';

  @override
  String get phoneSettingsExportLine =>
      'ประวัติ ผู้ติดต่อ และการตั้งค่าในไฟล์เดียว';

  @override
  String get phoneSettingsImport => 'นำเข้าข้อมูลกระเป๋าเงิน';

  @override
  String get phoneSettingsCsv => 'ส่งออกเป็นสเปรดชีต';

  @override
  String get phoneSettingsCsvLine => 'การชำระเงินเป็นไฟล์ CSV';

  @override
  String get phoneSettingsUpkeep => 'การบำรุงรักษา';

  @override
  String get phoneSettingsRecheckLine =>
      'ค้นหาเหรียญของกระเป๋าเงินนี้ในบล็อกเชนอีกครั้ง';

  @override
  String get phoneSettingsOutputsLine => 'เหรียญที่ประกอบเป็นยอดคงเหลือ';

  @override
  String get phoneSettingsRestore => 'กู้คืนกระเป๋าเงินอื่น';

  @override
  String get phoneSettingsRestoreLine =>
      'แทนที่กระเป๋าเงินนี้ หลังตรวจสอบวลีแล้ว';

  @override
  String get phoneSettingsAdvancedLine =>
      'เอาต์พุต รายละเอียดทางเทคนิค การเลือกเหรียญ';

  @override
  String get phoneSettingsAdvOutputsLine =>
      'เหรียญที่ประกอบเป็นยอดคงเหลือ แยกหรือรวมได้';

  @override
  String get phoneSettingsAdvTechnicalLine =>
      'Kernel, Slate ID และความสูงบล็อกของการชำระเงิน';

  @override
  String get phoneSettingsAdvSendLine =>
      'เลือกเหรียญที่การชำระเงินจะใช้ และวิธีส่งเข้าเครือข่าย';

  @override
  String get phoneSettingsAdvServersLine =>
      'โฮสต์ เวลาตอบสนอง และความสูงบล็อกในรายการเซิร์ฟเวอร์';

  @override
  String get phoneSettingsAdvRecheckLine =>
      'เริ่มตรวจยอดใหม่จากบล็อกหรือวันที่';

  @override
  String get phoneSettingsAdvFilesLine => 'แสดงไฟล์ชำระเงินให้บันทึกหรือเปิด';

  @override
  String get phoneSettingsShowPricesLine =>
      'มูลค่าในสกุลเงินที่เลือกใต้แต่ละจำนวน';

  @override
  String get phoneSettingsHideAmounts => 'ซ่อนจำนวน';

  @override
  String get phoneSettingsHideAmountsLine =>
      'แสดงจุดแทนตัวเลขทุกตัวจนกว่าจะแตะ';

  @override
  String get phoneSettingsAppearanceHelp1 =>
      'ธีม ภาษา และสกุลเงินใช้เฉพาะบนอุปกรณ์นี้';

  @override
  String get phoneSettingsAppearanceHelp2 =>
      'ราคาเป็นค่าประมาณจากแหล่งภายนอก และไม่เปลี่ยนการชำระเงิน';

  @override
  String get phoneSettingsHubInPerson => 'พบหน้า';

  @override
  String get phoneSettingsHubFile => 'ไฟล์';

  @override
  String get phoneSettingsHubTor => 'Tor';

  @override
  String get phoneSettingsConnected => 'เชื่อมต่อแล้ว';

  @override
  String get phoneSettingsNotConnected => 'ไม่ได้เชื่อมต่อ';

  @override
  String get phoneSettingsNoneLinked => 'ยังไม่ได้เชื่อมโยง';

  @override
  String get phoneSettingsOneLinked => 'เชื่อมโยง 1 เครื่อง';

  @override
  String get phoneSettingsHelpLine => 'คู่มือ ทัวร์ รายงานปัญหา';

  @override
  String get phoneSettingsMadeBy => 'ผู้พัฒนา';

  @override
  String get phoneSettingsEngine => 'เอนจิน';

  @override
  String get phoneSettingsAboutRow => 'เกี่ยวกับ BT Wallet';

  @override
  String get phoneSettingsHelpHelp1 =>
      'คู่มืออธิบายวิธีการทำงานของกระเป๋าเงิน การค้นหาจะค้นในคู่มือทั้งหมด';

  @override
  String get phoneSettingsHelpHelp2 =>
      'แสดงคู่มือเป็นภาษาอื่นที่ไม่ใช่ภาษาของแอปได้ เลือกด้วยธงใต้ช่องค้นหา';

  @override
  String get phoneSettingsDevicesEmpty => 'ยังไม่มีอุปกรณ์ที่เชื่อมโยง';

  @override
  String get phoneSettingsLinkDevice => 'เชื่อมโยงอุปกรณ์';

  @override
  String get phoneProgSent => 'ส่งแล้ว';

  @override
  String get phoneProgNetwork => 'อยู่ในเครือข่าย รอบล็อก';

  @override
  String get phoneProgPayerPending => 'รอผู้จ่าย';

  @override
  String phoneProgPayerPendingNamed(String name) {
    return 'รอ $name จ่าย';
  }

  @override
  String get phoneProgSenderPending => 'รอผู้ส่งทำการชำระเงินให้เสร็จ';

  @override
  String phoneProgSenderPendingNamed(String name) {
    return 'รอ $name ทำการชำระเงินให้เสร็จ';
  }

  @override
  String get phoneProgReported => 'ผู้ส่งแจ้งว่าอยู่ในเครือข่ายแล้ว';

  @override
  String phoneProgReportedNamed(String name) {
    return '$name แจ้งว่าอยู่ในเครือข่ายแล้ว';
  }

  @override
  String get phoneProgPostElsewhere =>
      'เสร็จแล้วแต่ยังไม่ได้ส่งเข้าเครือข่าย ส่งเข้าเครือข่ายผ่านการเชื่อมต่ออื่น';

  @override
  String get phoneProgPosting => 'กำลังส่งเข้าเครือข่าย';

  @override
  String get phoneProgKillSwitch => 'ถูกระงับขณะปิดการเชื่อมต่อทั้งหมด';

  @override
  String get phoneProgNotPosted =>
      'ยังไม่ได้ส่งเข้าเครือข่าย ส่งเข้าเครือข่ายอีกครั้ง';

  @override
  String get phoneProgNoNewBlock => 'ยังไม่มีบล็อกใหม่ เครือข่ายช้าอยู่';

  @override
  String get phoneProgNotInBlock => 'อยู่ในเครือข่าย แต่ยังไม่มีบล็อกรับไว้';

  @override
  String get phoneProgInNetwork => 'อยู่ในเครือข่าย อีกไม่นานบล็อกจะรับไว้';

  @override
  String get phoneProgAnswersEpicbox =>
      'กระเป๋าเงินของผู้รับจะตอบเมื่อเปิดครั้งถัดไป';

  @override
  String phoneProgAnswersEpicboxNamed(String who) {
    return 'กระเป๋าเงินของ $who จะตอบเมื่อเปิดครั้งถัดไป';
  }

  @override
  String get phoneProgAnswersFile => 'ดำเนินการต่อเมื่อไฟล์ตอบกลับมา';

  @override
  String phoneProgAnswersFileNamed(String who) {
    return 'ดำเนินการต่อเมื่อไฟล์ตอบกลับจาก $who มาถึง';
  }

  @override
  String get phoneProgAnswersLive => 'กระเป๋าเงินของผู้รับยังไม่ตอบ';

  @override
  String phoneProgAnswersLiveNamed(String who) {
    return 'กระเป๋าเงินของ $who ยังไม่ตอบ';
  }

  @override
  String phoneProgSetAside(String amount) {
    return '$amount ถูกกันไว้จนกว่าจะถึงตอนนั้น';
  }

  @override
  String get phoneActSearchHint => 'ชื่อ โน้ต หรือจำนวน';

  @override
  String get phoneActNeedsYou => 'รอคุณอยู่';

  @override
  String get phoneActInProgress => 'กำลังดำเนินการ';

  @override
  String get phoneActSealed => 'ปิดผนึก';

  @override
  String get phoneActCancelledNothing => 'ยกเลิกแล้ว · เหรียญกลับคืนแล้ว';

  @override
  String get phoneActReview => 'ตรวจสอบ';

  @override
  String phoneActInvoiceFor(String amount) {
    return 'ใบแจ้งหนี้ $amount';
  }

  @override
  String get phoneActEmptyTitle => 'ยังไม่มีการชำระเงิน';

  @override
  String get phoneActNoneTitle => 'ไม่มีสิ่งที่จะแสดง';

  @override
  String get phoneActMenu => 'เพิ่มเติม';

  @override
  String get phoneActHelpTitle => 'ประวัติ';

  @override
  String get phoneActHelp1 =>
      'ที่นี่แสดงทุกการชำระเงินที่คุณส่งหรือรับ ล่าสุดอยู่บนสุด';

  @override
  String get phoneActHelp2 =>
      'การชำระเงินที่ยังไม่เสร็จจะอยู่ด้านบนในส่วนกำลังดำเนินการ';

  @override
  String get phoneActHelp3 => 'แตะการชำระเงินเพื่อดูสถานะและสิ่งที่ทำได้';

  @override
  String get phonePayHelpTitle => 'เกี่ยวกับการชำระเงิน';

  @override
  String get phonePayHelp1 => 'ขั้นตอนแสดงว่าการชำระเงินอยู่ตรงไหนและเพราะอะไร';

  @override
  String get phonePayHelp2 =>
      'ระหว่างที่การชำระเงินรออยู่ เหรียญจะถูกกันไว้ หากไม่เสร็จสักที คุณยกเลิกได้';

  @override
  String get phonePayHelp3 =>
      'รายละเอียดเพิ่มเติมมีที่อยู่ บล็อก และ ID การชำระเงิน';

  @override
  String phonePayTo(String name) {
    return 'ถึง $name';
  }

  @override
  String phonePayFrom(String name) {
    return 'จาก $name';
  }

  @override
  String get phonePayCompleted => 'สำเร็จ';

  @override
  String phonePayCompletedOn(String date) {
    return 'สำเร็จ $date';
  }

  @override
  String get phonePayNever => 'ถ้าไม่เสร็จสักทีล่ะ?';

  @override
  String get phonePayNeverSend =>
      'ระหว่างที่การชำระเงินรออยู่ เหรียญจะถูกล็อกและไม่สูญหาย หากไม่เสร็จสักที ให้ยกเลิก แล้วเหรียญจะกลับเข้ายอดคงเหลือ';

  @override
  String get phonePayNeverReceive =>
      'ยอดคงเหลือจะไม่เพิ่มจนกว่าการชำระเงินจะได้รับการยืนยัน หากไม่เสร็จสักที ให้ยกเลิกที่นี่ แล้วการชำระเงินจะถูกทิ้ง';

  @override
  String get phonePayNote => 'โน้ต';

  @override
  String get phonePayAddNote => 'เพิ่มโน้ต';

  @override
  String get phonePayLabel => 'ป้ายกำกับ';

  @override
  String get phonePayAddLabel => 'เพิ่มป้ายกำกับ';

  @override
  String get phonePayFee => 'ค่าธรรมเนียมเครือข่าย';

  @override
  String get phonePayMore => 'รายละเอียดเพิ่มเติม';

  @override
  String get phonePaySentThrough => 'ส่งผ่าน';

  @override
  String get phonePayReceivedThrough => 'รับผ่าน';

  @override
  String get phonePayTotal => 'รวมค่าธรรมเนียม';

  @override
  String get phonePayBlock => 'บล็อก';

  @override
  String get phonePayId => 'ID การชำระเงิน';

  @override
  String get phonePayCoins => 'เหรียญที่ใช้';

  @override
  String get phonePayOutputsOne => '1 เอาต์พุต';

  @override
  String phonePayOutputsMany(String count) {
    return '$count เอาต์พุต';
  }

  @override
  String phonePayViaSent(String route) {
    return 'ส่งผ่าน $route';
  }

  @override
  String phonePayViaReceived(String route) {
    return 'รับผ่าน $route';
  }

  @override
  String get phonePayRouteEpicbox => 'Epicbox';

  @override
  String get phonePayRouteEpic1 => 'ลิงก์ epic1';

  @override
  String get phonePayRouteInPerson => 'พบหน้า';

  @override
  String get phonePayRouteFile => 'ไฟล์';

  @override
  String get phonePayRouteTor => 'ลิงก์ · Tor';

  @override
  String get phonePayRouteHttp => 'ลิงก์';

  @override
  String phonePayViaEpicboxOutNamed(String name) {
    return 'การชำระเงินรออยู่บนเซิร์ฟเวอร์ Epicbox จนกว่ากระเป๋าเงินของ $name จะมารับ $name ไม่จำเป็นต้องออนไลน์ในตอนนั้น';
  }

  @override
  String get phonePayViaEpicboxOut =>
      'การชำระเงินรออยู่บนเซิร์ฟเวอร์ Epicbox จนกว่ากระเป๋าเงินอีกฝ่ายจะมารับ กระเป๋าเงินอีกฝ่ายไม่จำเป็นต้องออนไลน์ในตอนนั้น';

  @override
  String get phonePayViaEpicboxIn =>
      'การชำระเงินรออยู่บนเซิร์ฟเวอร์ Epicbox จนกว่ากระเป๋าเงินนี้จะมารับ กระเป๋าเงินนี้ไม่จำเป็นต้องออนไลน์ในตอนนั้น';

  @override
  String get phonePayViaEpic1 =>
      'การชำระเงินถูกปิดผนึกไว้ในลิงก์และคุณเป็นผู้ส่งมอบ ผู้ที่เปิดลิงก์ใน BT Wallet คือผู้ที่ได้รับ';

  @override
  String get phonePayViaInPerson =>
      'อุปกรณ์สองเครื่องแสดงโค้ดให้กันและกัน ไม่มีอะไรรออยู่บนเซิร์ฟเวอร์';

  @override
  String get phonePayViaFile =>
      'การชำระเงินถูกส่งไปมาในรูปแบบไฟล์ ไม่มีอะไรรออยู่บนเซิร์ฟเวอร์';

  @override
  String get phonePayViaTor =>
      'การชำระเงินส่งตรงไปยังกระเป๋าเงินอีกฝ่ายผ่าน Tor กระเป๋าเงินทั้งสองต้องออนไลน์';

  @override
  String get phonePayViaHttp =>
      'การชำระเงินส่งตรงไปยังกระเป๋าเงินอีกฝ่ายผ่านการเชื่อมต่อสด กระเป๋าเงินทั้งสองต้องออนไลน์';

  @override
  String get phonePayViaServer => 'เซิร์ฟเวอร์';

  @override
  String get phonePayViaOther => 'เส้นทางอื่นของการชำระเงิน';

  @override
  String get phonePayRouteSubEpic1 => 'จ่ายจากลิงก์ชำระเงิน';

  @override
  String get phonePayRouteSubInPerson => 'อุปกรณ์สองเครื่องแสดงโค้ดให้กัน';

  @override
  String get phonePayRouteSubFile => 'ไฟล์ชำระเงินที่ส่งไปมา';

  @override
  String get phonePayRouteSubTor => 'ตรงถึงกระเป๋าเงินอีกฝ่าย ผ่าน Tor';

  @override
  String get phonePinChooseHint => 'ใช้ปลดล็อกกระเป๋าเงินและอนุมัติการชำระเงิน';

  @override
  String get phonePinBiometricsBody =>
      'ใบหน้าหรือลายนิ้วมือ แล้วแต่อุปกรณ์นี้ PIN ยังใช้ได้เหมือนเดิม';

  @override
  String get phoneUnlockResetBody =>
      'ลบกระเป๋าเงินนี้ออกจากอุปกรณ์ แล้วกู้คืนจากวลีกู้คืน';

  @override
  String get phoneWelcomeTorLine => 'เชื่อมต่อผ่าน Tor ตั้งแต่วินาทีแรก';

  @override
  String get phoneStartPinHelpTitle => 'เกี่ยวกับ PIN';

  @override
  String get phoneStartPinHelpUnlock =>
      'PIN ใช้ปลดล็อกกระเป๋าเงินบนอุปกรณ์นี้และอนุมัติทุกการชำระเงิน PIN จะไม่ออกจากอุปกรณ์';

  @override
  String get phoneStartPinHelpLost =>
      'ใช้วลีกู้คืนเพื่อกู้คืนกระเป๋าเงินและเลือก PIN ใหม่ได้';

  @override
  String get phoneRestoreHelpTitle => 'การกู้คืนกระเป๋าเงิน';

  @override
  String get phoneRestoreHelpPhrase =>
      'วลีกู้คืนนำยอดคงเหลือกลับมา พิมพ์คำ วางคำ หรือสแกนโค้ดของวลี';

  @override
  String get phoneRestoreHelpStart =>
      'เลือกเดือนที่สร้างกระเป๋าเงิน ไม่แน่ใจ? เดือนที่เก่ากว่าจะพบมากกว่าแต่ใช้เวลานานกว่า';

  @override
  String get phoneRestoreScan => 'สแกน';

  @override
  String get phoneRestoreStartGroup => 'จุดเริ่มค้นหา';

  @override
  String get phoneRestoreCreated => 'สร้างกระเป๋าเงินเมื่อ';

  @override
  String get phoneRestoreRestoring => 'กำลังกู้คืน';

  @override
  String get phoneRestoreScanTitle => 'กำลังค้นหาเหรียญ';

  @override
  String get phoneRestoreScanBody =>
      'เปิดแอปค้างไว้จนกว่าจะเสร็จ หน้าจอจะติดอยู่ระหว่างทำงาน';

  @override
  String get phoneRestoreLookingFrom => 'ค้นหาตั้งแต่';

  @override
  String get phoneRestoreScanNote =>
      'การส่งและรับจะเปิดเมื่อการค้นหาจบ หากหยุด ระบบจะทำต่อที่หน้าแรก';

  @override
  String get phoneRestoreStoppedTitle => 'การค้นหาหยุดลง';

  @override
  String get phoneRestoreDoneBody =>
      'วลีกู้คืนนำยอดคงเหลือกลับมาแล้ว ประวัติ ผู้ติดต่อ และการตั้งค่าจะกลับมาจากไฟล์ข้อมูลกระเป๋าเงิน หากคุณเคยส่งออกไว้';

  @override
  String phoneStepOf(int n, int total, String title) {
    return 'ขั้นที่ $n จาก $total: $title';
  }

  @override
  String get phoneStepPayShow => 'แสดงโค้ดชำระเงิน';

  @override
  String get phoneStepPayScan => 'สแกนคำตอบ';

  @override
  String get phoneStepPayFileSend => 'ส่งไฟล์';

  @override
  String get phoneStepPayFileReply => 'เปิดไฟล์ตอบกลับ';

  @override
  String get phoneStepRecvScan => 'สแกนโค้ดของผู้จ่าย';

  @override
  String get phoneStepRecvShow => 'แสดงคำตอบ';

  @override
  String get phoneStepRecvFileOpen => 'เปิดไฟล์ชำระเงิน';

  @override
  String get phoneStepRecvFileReply => 'ส่งไฟล์ตอบกลับ';

  @override
  String get phoneQrTitlePay => 'จ่ายแบบพบหน้า';

  @override
  String get phoneQrTitleReceive => 'รับแบบพบหน้า';

  @override
  String phoneQrHidesIn(int seconds) {
    return 'ซ่อนใน $seconds วินาที';
  }

  @override
  String get phoneQrScanAnswer => 'สแกนโค้ดคำตอบ';

  @override
  String get phoneQrHelpTitle => 'การจ่ายแบบพบหน้า';

  @override
  String get phoneQrDoneTitlePaid => 'จ่ายแบบพบหน้าแล้ว';

  @override
  String get phoneQrDoneTitleReceived => 'รับแบบพบหน้าแล้ว';

  @override
  String phoneQrPaidWhen(String amount) {
    return '$amount จะถูกจ่ายเมื่ออ่านคำตอบแล้ว';
  }

  @override
  String get phoneQrShowMine => 'แสดงโค้ดอีกครั้ง';

  @override
  String get phoneFileTitleReceive => 'รับด้วยไฟล์';

  @override
  String get phoneFilePayCard => 'ไฟล์ชำระเงิน';

  @override
  String phoneFileMadeSub(String amount, String time) {
    return 'สำหรับ $amount · สร้างเมื่อ $time';
  }

  @override
  String get phoneFileReplyCard => 'ไฟล์ตอบกลับ';

  @override
  String phoneFileReplySub(String amount, String time) {
    return 'สำหรับการชำระเงิน $amount · สร้างเมื่อ $time';
  }

  @override
  String get phoneFileCopyText => 'คัดลอกเป็นข้อความ';

  @override
  String get phoneFileShare => 'แชร์ไฟล์';

  @override
  String get phoneFileShareReply => 'แชร์การตอบกลับ';

  @override
  String get phoneFileSendHint =>
      'ส่งผ่านแอปใดก็ได้ ผู้รับจะเปิดแล้วส่งไฟล์ตอบกลับมา';

  @override
  String get phoneFileReplyHint =>
      'ส่งกลับทางเดียวกับที่ได้รับ การชำระเงินจะเกิดขึ้นเมื่อผู้จ่ายเปิดไฟล์';

  @override
  String get phoneFileWhenReply => 'เมื่อไฟล์ตอบกลับมาถึง';

  @override
  String get phoneFileOpenReplySub => 'ไฟล์ หรือข้อความที่วาง';

  @override
  String phoneFileHeld(String amount) {
    return '$amount ถูกกันไว้จนกว่าจะถึงตอนนั้น ออกจากหน้านี้ได้ การชำระเงินรออยู่ในประวัติ';
  }

  @override
  String get phoneFileOpenIntro =>
      'มีคนส่งไฟล์ชำระเงินให้คุณ เปิดที่นี่เพื่อดูการชำระเงินและยอมรับ';

  @override
  String get phoneFileOpenFile => 'เปิดไฟล์';

  @override
  String get phoneFileOpenFileSub => 'จากไฟล์หรือแอปอื่น';

  @override
  String get phoneFilePasteText => 'วางข้อความ';

  @override
  String get phoneFilePasteTextSub => 'หากมาในรูปข้อความ';

  @override
  String get phoneFileOpenNote =>
      'การเปิดไฟล์ยังไม่ใช่การยอมรับ จะเห็นก่อนว่ามาจากใครและจำนวนเท่าใด';

  @override
  String get phoneAcceptTitle => 'มีคนกำลังจ่ายให้คุณ';

  @override
  String get phoneAcceptNote => 'โน้ต';

  @override
  String get phoneAcceptHintQr =>
      'ยอมรับ แล้วแสดงโค้ดคำตอบให้ผู้จ่าย ไม่มีสิ่งใดมาถึงจนกว่าผู้จ่ายจะสแกน';

  @override
  String get phoneAcceptHintFile =>
      'ยอมรับ แล้วส่งไฟล์ตอบกลับ ไม่มีสิ่งใดมาถึงจนกว่าผู้จ่ายจะเปิด';

  @override
  String get phoneAcceptAccept => 'ยอมรับ';

  @override
  String get phoneAcceptNotNow => 'ไว้ทีหลัง';

  @override
  String get phoneAboutProtocol => 'โปรโตคอลการชำระเงิน';

  @override
  String get phoneAboutWhatsNew => 'มีอะไรใหม่';

  @override
  String get phoneAboutHelpTitle => 'เกี่ยวกับ BT Wallet';

  @override
  String get phoneAboutHelp1 =>
      'BT Wallet สร้างโดย BT Labs ทำงานบนเอนจินของตัวเองชื่อ LEPIC และส่งการชำระเงินผ่านโปรโตคอล epic1';

  @override
  String get phoneAboutHelp2 =>
      'ลิงก์ในหน้านี้จะถูกคัดลอก คุณจึงเปิดในเบราว์เซอร์ที่ไว้ใจได้';

  @override
  String phoneAboutNotesTitle(String version) {
    return 'มีอะไรใหม่ใน $version';
  }

  @override
  String get phoneLinkScanSub => 'สแกน QR บนอุปกรณ์อีกเครื่อง';

  @override
  String get phoneLinkShowSub => 'อุปกรณ์อีกเครื่องสแกนโค้ดนี้';

  @override
  String get phoneLinkPasteSub => 'วางคำเชิญที่ได้รับ';

  @override
  String get phoneContactsSearchHint => 'ค้นหา หรือวางที่อยู่';

  @override
  String get phoneContactsAtoZ => 'ก ถึง ฮ';

  @override
  String get phoneContactsNoPayments => 'ยังไม่มีการชำระเงิน';

  @override
  String phoneContactsAsks(String amount) {
    return 'ขอ $amount';
  }

  @override
  String get phoneContactsFaces => 'ผู้ติดต่อ';

  @override
  String get phoneContactPaired => 'จับคู่แล้ว · การชำระเงินถูกปิดผนึก';

  @override
  String get phoneContactRequest => 'ขอชำระ';

  @override
  String get phoneTabHome => 'หน้าแรก';

  @override
  String get phoneTabScan => 'สแกน';

  @override
  String get phoneReview => 'ตรวจสอบ';

  @override
  String get phoneLater => 'ไว้ทีหลัง';

  @override
  String get phoneHomeRecent => 'ล่าสุด';

  @override
  String get phoneHomeSeeAll => 'ดูทั้งหมด';

  @override
  String phoneHomeArriving(String amount) {
    return '+$amount กำลังมาถึง';
  }

  @override
  String phoneHomeInSends(String amount) {
    return '$amount ในการส่ง';
  }

  @override
  String phoneHomeSyncing(String percent) {
    return 'กำลังซิงค์ $percent%';
  }

  @override
  String get phoneHomeOffline => 'ออฟไลน์';

  @override
  String phoneHomeInvoiceTitle(String name) {
    return 'ใบแจ้งหนี้จาก $name';
  }

  @override
  String phoneHomeInvoiceBody(String amount) {
    return '$amount จะไม่มีการชำระเงินจนกว่าคุณจะอนุมัติ';
  }

  @override
  String get phoneHomeBalanceLastKnown => 'ใช้ได้ · ล่าสุดที่ทราบ';

  @override
  String get phoneHomeBalanceSheetHint => 'รายละเอียดยอดคงเหลือ';

  @override
  String get phoneRecvTitle => 'รับ';

  @override
  String get phoneRecvHelpTitle => 'การรับ';

  @override
  String get phoneRecvHelp1 =>
      'แชร์ที่อยู่หรือโค้ดของกระเป๋าเงินนี้ ใครมีก็จ่ายให้กระเป๋าเงินนี้ได้';

  @override
  String get phoneRecvHelp2 => 'ขอจำนวนสร้างโค้ดที่ขอจำนวนที่กำหนด';

  @override
  String get phoneRecvHelp3 =>
      'วิธีรับแบบอื่นใช้เมื่อผู้จ่ายใช้ที่อยู่ของกระเป๋าเงินนี้ไม่ได้';

  @override
  String get phoneRecvListening => 'กำลังรอรับการชำระเงิน';

  @override
  String get phoneRecvAsk => 'ขอจำนวน';

  @override
  String get phoneRecvAskLine => 'ผู้จ่ายเห็นจำนวนและเพื่ออะไร';

  @override
  String get phoneRecvAskLineLink => 'สร้างลิงก์ที่ขอจำนวนนั้น';

  @override
  String get phoneRecvOther => 'วิธีรับแบบอื่น';

  @override
  String get phoneRecvOtherLine => 'พบหน้า หรือด้วยไฟล์';

  @override
  String get phoneRecvOtherSheetLine =>
      'สำหรับเมื่อผู้จ่ายใช้ที่อยู่ของกระเป๋าเงินนี้ไม่ได้';

  @override
  String get phoneRecvInPersonLine => 'สแกนโค้ดของผู้จ่าย แล้วแสดงโค้ดคำตอบ';

  @override
  String get phoneRecvFileLine => 'เปิดไฟล์ชำระเงิน หรือวางข้อความของไฟล์';

  @override
  String get phoneRecvTorLine => 'ตรงมาที่อุปกรณ์นี้ ผ่าน Tor';

  @override
  String get phoneRecvOff => 'ปิด';

  @override
  String get phoneRecvFromAnyone => 'จากใครก็ได้';

  @override
  String phoneRecvFromName(String name) {
    return 'จาก $name';
  }

  @override
  String get phoneRecvWho => 'ใครจะจ่าย?';

  @override
  String get phoneRecvAnyoneCode => 'ใครก็ได้ ด้วยโค้ด';

  @override
  String get phoneRecvAnyoneCodeLine => 'ผู้จ่ายสแกนโค้ดบนหน้าจอนี้';

  @override
  String get phoneRecvAnyoneFile => 'ใครก็ได้ ด้วยไฟล์';

  @override
  String get phoneRecvAnyoneFileLine => 'บันทึกไฟล์ไว้ส่งมอบ';

  @override
  String phoneRecvAskFor(String amount) {
    return 'ขอ $amount';
  }

  @override
  String phoneRecvCodeLead(String amount) {
    return 'แสดงโค้ดนี้หรือแชร์ ใครเปิดจะถูกขอ $amount';
  }

  @override
  String get phoneRecvWaitingPaid => 'รอการชำระเงิน';

  @override
  String get phoneRecvViewPayment => 'ดูการชำระเงิน';

  @override
  String phoneRecvArrivalFrom(String name) {
    return 'จาก $name';
  }

  @override
  String get phoneQrHoldHint => 'หันกล้องของอุปกรณ์อีกเครื่องมาที่โค้ดนี้';

  @override
  String get phoneQrReplyShowing =>
      'การชำระเงินจะเกิดขึ้นเมื่อผู้จ่ายสแกน จากนั้นจะแสดงในประวัติ';

  @override
  String get phoneQrAimAnswer => 'เล็งไปที่โค้ดคำตอบบนอุปกรณ์อีกเครื่อง';

  @override
  String get phoneSendSearchHint => 'ชื่อ ที่อยู่ หรือลิงก์';

  @override
  String get phoneSendNewToYou => 'ใหม่สำหรับคุณ';

  @override
  String phoneSendNotSavedPaid(Object date) {
    return 'ยังไม่บันทึก · จ่ายเมื่อ $date';
  }

  @override
  String get phoneSendNoAddressSub => 'จ่ายแบบพบหน้า หรือด้วยไฟล์';

  @override
  String get phoneSendNoAddressTitle => 'จ่ายโดยไม่มีที่อยู่';

  @override
  String get phoneSendNoAddressBody =>
      'สร้างการชำระเงินที่นี่ ผู้รับตอบ แล้วก็เสร็จ ยกเลิกได้จนกว่าคำตอบจะมาถึง';

  @override
  String get phoneSendInPerson => 'พบหน้า';

  @override
  String get phoneSendInPersonSub => 'แสดงโค้ดให้อุปกรณ์ที่อยู่ข้าง ๆ';

  @override
  String get phoneSendWithFile => 'ด้วยไฟล์';

  @override
  String get phoneSendWithFileSub => 'ส่งในแอปใดก็ได้ ผู้รับจะส่งไฟล์กลับมา';

  @override
  String get phoneSendAddContact => 'บันทึกเป็นผู้ติดต่อ';

  @override
  String get phoneSendAddressCheck =>
      'ตรวจอักขระหกตัวแรกและหกตัวสุดท้ายกับคนที่คุณจ่ายให้';

  @override
  String get phoneSendReviewTitle => 'ตรวจสอบ';

  @override
  String get phoneSendMoreDetails => 'รายละเอียดเพิ่มเติม';

  @override
  String phoneSendOver(Object amount) {
    return 'เกินที่ส่งได้ $amount แตะ สูงสุด เพื่อส่งทั้งหมด';
  }

  @override
  String phoneSendMaxNote(Object fee) {
    return 'ทั้งหมดที่คุณมี หักค่าธรรมเนียม $fee';
  }

  @override
  String get phoneSendViewPayment => 'ดูการชำระเงิน';

  @override
  String phoneSendOnItsWayTo(Object name) {
    return 'กำลังไปยัง $name';
  }

  @override
  String get phoneSendTheirOffline => 'กระเป๋าเงินของผู้รับออฟไลน์ได้';

  @override
  String get phoneSendTheirOnline => 'กระเป๋าเงินของผู้รับต้องเปิดอยู่';

  @override
  String get phoneTourOffer => 'ต้องการดูทัวร์สั้น ๆ ของกระเป๋าเงินไหม?';

  @override
  String get phoneQrDoneScanned => 'ผู้รับสแกนโค้ดนี้แล้ว';

  @override
  String get phoneQrDoneAnswerRead => 'อ่านคำตอบแล้ว';

  @override
  String get phoneQrDoneCodeRead => 'อุปกรณ์นี้สแกนโค้ดของผู้จ่ายแล้ว';

  @override
  String get phoneQrDoneAnswerSeen => 'ผู้จ่ายสแกนโค้ดคำตอบแล้ว';

  @override
  String get phoneQrDoneFinishes => 'เสร็จเองโดยอัตโนมัติ เก็บอุปกรณ์ได้เลย';

  @override
  String get phoneProgWaitingAnswer => 'รอกระเป๋าเงินของผู้รับตอบ';

  @override
  String phoneProgWaitingAnswerNamed(String name) {
    return 'รอกระเป๋าเงินของ $name ตอบ';
  }

  @override
  String get phoneContactsYouPaid => 'คุณจ่ายแล้ว';

  @override
  String get phoneContactsPaidYou => 'จ่ายให้คุณแล้ว';

  @override
  String phoneContactsArriving(int count) {
    return 'การชำระเงิน $count รายการกำลังมาถึง';
  }

  @override
  String get phoneContactsNow => 'ตอนนี้';

  @override
  String phoneContactsWaitingAnswer(String who) {
    return 'กำลังรอกระเป๋าเงินของ $who ตอบ';
  }

  @override
  String phoneProgAtTime(String time) {
    return 'เวลา $time';
  }

  @override
  String get phoneSettingsFailover => 'สลับโหนดอัตโนมัติ';

  @override
  String get phoneSettingsModeNormalLine =>
      'เชื่อมต่อโหนด กล่องข้อความ Epicbox และบริการอื่นโดยตรง';

  @override
  String get phoneSettingsModeTorLine => 'ทุกอย่างผ่าน Tor ช้ากว่า';

  @override
  String get phoneSettingsModeNodeLine =>
      'มีเพียงโหนดที่เชื่อมต่อ กล่องข้อความ Epicbox ลิงก์ และการตรวจราคาจะปิด';

  @override
  String get phoneSettingsModeKillLine =>
      'ไม่มีการเชื่อมต่อใด การชำระเงินจะทำเสร็จแบบออฟไลน์และส่งเข้าเครือข่ายจากอุปกรณ์อื่น';

  @override
  String get phoneSettingsAdvIntro =>
      'สวิตช์แต่ละตัวแสดงส่วนของกระเป๋าเงินเพิ่มอีกหนึ่งส่วนในตำแหน่งที่เหมาะสม ข้อมูลที่เก็บไว้ไม่เปลี่ยน';

  @override
  String get phoneSettingsAdvShows => 'แสดงเพิ่มเติม';

  @override
  String get phoneSettingsConfirmationsLine =>
      'จำนวนบล็อกก่อนที่การชำระเงินจะใช้ได้';

  @override
  String get phoneHelpSecStart => 'เริ่มต้นใช้งาน';

  @override
  String get phoneHelpSecHow => 'การชำระเงินทำงานอย่างไร';

  @override
  String get phoneHelpSecNetwork => 'เครือข่ายและความเป็นส่วนตัว';

  @override
  String get phoneHelpSecSafety => 'รักษาให้ปลอดภัย';

  @override
  String get phoneHelpSecMaintenance => 'การบำรุงรักษา';

  @override
  String get phoneHelpSecTrouble => 'เมื่อมีบางอย่างผิดปกติ';

  @override
  String get phoneRestoreTitle => 'กู้คืนกระเป๋าเงิน';

  @override
  String phoneRestoreWordsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ตอนนี้มี $count คำ',
    );
    return '$_temp0 วลีกู้คืนมี 12, 15, 18, 21 หรือ 24 คำ';
  }

  @override
  String get phoneRestoreStartNote =>
      'การค้นหาเหรียญเริ่มจากเดือนนี้ ถ้าไม่แน่ใจ ให้เลือกเดือนก่อนหน้า เดือนหลังอาจพลาดเหรียญ เดือนที่เก่ากว่าทำให้การค้นหานานขึ้น';

  @override
  String get phoneSendRouteEpicbox => 'ที่อยู่ Epicbox';

  @override
  String get phoneSendNoteLabel => 'โน้ต';

  @override
  String phoneSendReviewHintOffline(String name) {
    return 'กระเป๋าเงินของ $name ออฟไลน์ได้ การชำระเงินจะเสร็จเมื่อกระเป๋าเงินเปิดอีกครั้ง';
  }

  @override
  String get phoneSendHelpTitle => 'การส่งทำงานอย่างไร';

  @override
  String get phoneSendHelpStep1 => 'คุณเลือกผู้รับและจำนวน';

  @override
  String get phoneSendHelpStep1Sub =>
      'ไม่มีสิ่งใดออกจากกระเป๋าเงินนี้ก่อนการตรวจสอบและ PIN';

  @override
  String get phoneSendHelpStep2 => 'กระเป๋าเงินของผู้รับตอบ';

  @override
  String get phoneSendHelpStep2Sub =>
      'การชำระเงินต้องใช้กระเป๋าเงินทั้งสองใบ ผ่าน Epicbox กระเป๋าเงินของผู้รับตอบทีหลังได้ เมื่อเปิดครั้งถัดไป';

  @override
  String get phoneSendHelpStep3 => 'เครือข่ายยืนยันการชำระเงิน';

  @override
  String get phoneSendHelpStep3Sub =>
      'หลังการยืนยันไม่กี่ครั้ง ผู้รับก็นำไปใช้ได้';

  @override
  String get phoneProgArrived => 'มาถึงแล้ว';

  @override
  String get phoneProgFinishesByItself =>
      'เสร็จเองโดยอัตโนมัติ ออกจากหน้านี้ได้เลย';

  @override
  String get phoneProgReadyToSpend => 'พร้อมใช้จ่าย';

  @override
  String get phoneKitPickerSaveFailed => 'ไม่ได้บันทึก ลองอีกครั้ง';

  @override
  String get phoneTxCancelledByUser =>
      'เหรียญกลับเข้ายอดคงเหลือแล้ว ไม่มีการชำระเงิน';

  @override
  String get phoneTxCancelledIncoming =>
      'ถ้าผู้ส่งส่งเข้าเครือข่ายภายหลัง การชำระเงินจะยังมาถึง';

  @override
  String get phoneHomeFirstPayment => 'การชำระเงินครั้งแรก';

  @override
  String get phoneHomeFirstPaymentHint => 'จะแสดงที่นี่เมื่อมาถึง';

  @override
  String get deskOvRequest => 'ขอชำระ';

  @override
  String get deskOvInMotion => 'กำลังดำเนินการ';

  @override
  String deskOvSendTo(String name) {
    return 'ส่งให้ $name';
  }

  @override
  String get deskOvFieldHint => 'พิมพ์ชื่อ จำนวน ที่อยู่ หรือโค้ดชำระเงิน';

  @override
  String get deskOnbWelcomeFactAccount => 'ไม่ต้องสมัคร';

  @override
  String get deskOnbWelcomeFactAccountText =>
      'กระเป๋าเงินใช้งานได้โดยไม่ต้องมีบัญชี อีเมล หรือเบอร์โทรศัพท์';

  @override
  String get deskOnbWelcomeFactLink => 'จ่ายด้วยลิงก์เดียว';

  @override
  String get deskOnbWelcomeFactLinkText =>
      'ลิงก์ epic1 และ Epicbox ส่งการชำระเงิน ปิดผนึกระหว่างผู้ติดต่อที่จับคู่กัน';

  @override
  String get deskOnbWelcomeFactNode => 'โหนดของตัวเอง ไม่บังคับ';

  @override
  String get deskOnbWelcomeFactNodeText =>
      'กระเป๋าเงินรันโหนดบนคอมพิวเตอร์เครื่องนี้ได้ ใช้โหนดสาธารณะก็ได้';

  @override
  String get deskOnbUnlockLead => 'ใส่รหัสผ่านเพื่อเปิดกระเป๋าเงินนี้';

  @override
  String get deskOvLast30 => '30 วันล่าสุด';

  @override
  String get deskOvIn => 'เข้า';

  @override
  String get deskOvOut => 'ออก';

  @override
  String deskSendSummaryTo(String name) {
    return 'ถึง $name';
  }

  @override
  String get deskPairNameTitle => 'ชื่อที่แสดงเมื่อจับคู่';

  @override
  String get deskPairNameDesc =>
      'กระเป๋าเงินที่จับคู่จะแสดงชื่อนี้ข้างการชำระเงินแบบปิดผนึกและใบแจ้งหนี้ เว้นว่างไว้เพื่อจับคู่โดยไม่มีชื่อ';

  @override
  String get deskPairNameField => 'ชื่อที่แสดง';

  @override
  String get deskSendPickSendTitle => 'ส่งถึงผู้ติดต่อ';

  @override
  String get deskSendPickSendDesc =>
      'ผู้ติดต่อที่จับคู่แล้วจะได้รับการชำระเงินแบบปิดผนึก ผู้ติดต่ออื่นจะได้รับชำระที่ที่อยู่ที่บันทึกไว้';

  @override
  String deskSendPickSendTo(String name) {
    return 'ส่งถึง $name';
  }

  @override
  String deskSendPickChooseName(String name) {
    return 'เลือก $name';
  }

  @override
  String get deskSendPickChoose => 'เลือก';

  @override
  String get deskLicTitle => 'ข้อความสัญญาอนุญาต';

  @override
  String get deskLicDesc =>
      'BT Wallet และส่วนประกอบที่ใช้สร้าง แต่ละส่วนพร้อมสัญญาอนุญาต เปิดรายการเพื่ออ่านฉบับเต็ม';

  @override
  String deskLicSearch(int count) {
    return 'ค้นหาในแพ็กเกจ $count รายการ';
  }

  @override
  String get deskLicNone => 'ไม่มีแพ็กเกจที่มีคำนี้ในชื่อ';

  @override
  String get deskSetLndMoveFrom => 'จาก';

  @override
  String get deskSetLndMoveTo => 'ไปยัง';

  @override
  String get deskSetLndMoveFree => 'พื้นที่ว่างที่นั่น';

  @override
  String get deskSetLndMoveFreshNote =>
      'เริ่มใหม่ที่นั่น จะดาวน์โหลดบล็อกเชนลงในโฟลเดอร์ใหม่แทน';

  @override
  String deskSetRecvEpboxOffSent(String time) {
    return 'ส่งเมื่อ $time · รอคำตอบ';
  }

  @override
  String get deskSetRecvEpboxOffNote =>
      'การชำระเงินที่ส่งไปยังที่อยู่ Epicbox แบบเดิมจะรออยู่ที่เซิร์ฟเวอร์จนกว่าจะเปิด Epicbox';

  @override
  String get deskSetRecvEpboxKeepOn => 'เปิดไว้';

  @override
  String get deskFinCardTitle => 'ทำการชำระเงินให้เสร็จ';

  @override
  String get deskFinCardLead =>
      'เปิดไฟล์ตอบกลับที่ผู้รับส่งกลับมา กระเป๋าเงินจะทำการชำระเงินให้เสร็จและส่งเข้าเครือข่าย';

  @override
  String get deskFinScanLink => 'สแกนโค้ด QR คำตอบ';

  @override
  String get deskFinPasteLink => 'วางเป็นข้อความ';

  @override
  String get deskFinPasteEmpty => 'ไม่มีอะไรให้วาง: คัดลอกการตอบกลับก่อน';

  @override
  String get deskSetLnodePortsHint =>
      'ปุ่มบันทึกจะใช้ได้เมื่อมีการเปลี่ยนพอร์ต';

  @override
  String get deskSendPickKeyMove => 'เลือก';

  @override
  String get deskSendPickKeySend => 'ส่งถึงรายการที่เลือก';

  @override
  String get deskSendPickKeyTake => 'ใช้รายการที่เลือก';

  @override
  String get deskLicEmpty => 'บิลด์นี้ไม่มีข้อความสัญญาอนุญาต';

  @override
  String get deskLicKeyOpen => 'เปิดแพ็กเกจ';

  @override
  String get deskOnbKeyNextCreate => 'ช่องถัดไป แล้วสร้าง';

  @override
  String get deskOnbKeyNextRestore => 'ช่องถัดไป แล้วกู้คืน';

  @override
  String get deskOnbKeyNextSet => 'ช่องถัดไป แล้วตั้งรหัสผ่าน';

  @override
  String get deskOnbKeyNextImport => 'ช่องถัดไป แล้วนำเข้า';

  @override
  String get errorCancelledOnRelay =>
      'อีกฝ่ายยกเลิกการชำระเงินนี้แล้ว จึงถูกยกเลิกที่นี่ด้วย';

  @override
  String get phoneSendMaxNoteNoFee => 'ทั้งหมดที่คุณมี หักค่าธรรมเนียม';

  @override
  String get phoneSendReviewHintOfflineNoName =>
      'กระเป๋าเงินของผู้รับออฟไลน์ได้ การชำระเงินจะเสร็จเมื่อกระเป๋าเงินเปิดอีกครั้ง';

  @override
  String get phoneRestoreUseHeight => 'ใช้ความสูงบล็อกแทน';

  @override
  String get phoneRestoreUseMonth => 'เลือกเดือนแทน';

  @override
  String phonePairUnnamedShort(String code) {
    return 'กระเป๋าเงิน $code';
  }

  @override
  String phonePairSeenAsEmptyShows(String label) {
    return 'ถ้าเว้นว่าง ผู้ติดต่อจะเห็น $label';
  }

  @override
  String get phoneBalanceAvailableNow => 'ใช้ได้ตอนนี้';

  @override
  String get phoneBalanceArriving => 'กำลังเข้า';

  @override
  String phoneBalanceChangeNote(int target) {
    return 'การชำระเงินใช้เหรียญทั้งเหรียญ ส่วนที่เหลือจะกลับเข้ายอดคงเหลือหลังยืนยัน $target ครั้งนับจากที่การชำระเงินอยู่ในบล็อก ประมาณ $target นาที หากการชำระเงินถูกยกเลิก จำนวนทั้งหมดจะกลับมา';
  }

  @override
  String get deskRecvAskOpen => 'ระบุจำนวนที่ขอ';

  @override
  String get deskRecvAskAmount => 'จำนวน';

  @override
  String get deskRecvAskNote => 'โน้ต';

  @override
  String get deskRecvAskHint =>
      'ตอนนี้โค้ดมีที่อยู่ของกระเป๋าเงินนี้และจำนวนนี้ ผู้ที่สแกนหรือวางโค้ดจะชำระให้กระเป๋าเงินนี้ตามปกติ โดยมีจำนวนกรอกไว้แล้ว';

  @override
  String get deskRecvAskCopy => 'คัดลอกลิงก์';

  @override
  String get deskRecvAskClose => 'กลับไปยังที่อยู่';

  @override
  String get phoneRecvAnyoneAddress => 'ใครก็ได้ ด้วยที่อยู่นี้';

  @override
  String get phoneRecvAnyoneAddressLine =>
      'โค้ดที่มีที่อยู่ของกระเป๋าเงินนี้และจำนวน';

  @override
  String phoneRecvLinkLead(String amount) {
    return 'แสดงโค้ดนี้หรือแชร์ลิงก์ ผู้ที่สแกนหรือวางจะชำระให้กระเป๋าเงินนี้ตามปกติ โดยมี $amount กรอกไว้แล้ว';
  }

  @override
  String get phoneRecvLinkQrLabel =>
      'ที่อยู่ของกระเป๋าเงินนี้พร้อมจำนวน เป็นโค้ด QR';

  @override
  String get announcementsTitle => 'ประกาศ';

  @override
  String get announcementsHint =>
      'ข้อความสั้น ๆ จาก BT Labs ระหว่างรุ่น ลงนามโดย BT Labs เมื่อปิด จะไม่ตรวจหาข้อความเหล่านี้';

  @override
  String get announcementDismiss => 'ปิด';

  @override
  String get announcementOpensInBrowser => 'เปิดในเบราว์เซอร์';

  @override
  String get deskSetGrpAnnouncements => 'จาก BT Labs';

  @override
  String get deskSetSynAnnouncements =>
      'ประกาศ, ข่าว, ข้อความ, แจ้งเตือน, bt labs';

  @override
  String get deskE1ErrCodeWrongNetwork => 'โค้ดนี้เป็นของเครือข่ายอื่น';

  @override
  String get deskE1ErrNotInPerson =>
      'ไม่ใช่โค้ดที่กระเป๋าเงินนี้จ่ายหรือตรวจสอบได้';

  @override
  String get pairRefusesInvoices =>
      'กระเป๋าเงินของผู้ติดต่อนี้ไม่ชำระใบแจ้งหนี้';

  @override
  String pairRefusesInvoicesTitle(String name) {
    return 'กระเป๋าเงินของ $name ไม่ชำระใบแจ้งหนี้';
  }

  @override
  String get pairRefusesInvoicesBody =>
      'ไม่ได้ส่งสิ่งใด ขอให้ชำระไปยังที่อยู่ของกระเป๋าเงินนี้แทน';

  @override
  String get pairNotVerified => 'ยังไม่ได้ยืนยันผู้ติดต่อนี้';

  @override
  String pairNotVerifiedTitle(String name) {
    return 'ยังไม่ได้ยืนยัน $name';
  }

  @override
  String get pairNotVerifiedBody =>
      'ไม่ได้ส่งสิ่งใด ใบแจ้งหนี้ส่งได้เฉพาะระหว่างผู้ติดต่อที่ยืนยันแล้ว ยืนยันกันและกันก่อน';

  @override
  String reqSealedNotVerified(String name) {
    return 'ยังไม่ได้ยืนยัน $name ยืนยัน $name เพื่อให้แน่ใจว่าใบแจ้งหนี้มาจาก $name';
  }

  @override
  String get deskInvIssuerFailed =>
      'ไม่ได้ส่งใบแจ้งหนี้ ไม่มีสิ่งใดเปลี่ยนแปลง ลองอีกครั้ง';

  @override
  String get deskKitQrEnlarge => 'ขยายโค้ด QR';

  @override
  String get deskKitQrCode => 'โค้ด QR';

  @override
  String get deskConJoinButton => 'เปิดสมุดที่อยู่';

  @override
  String get deskConJoinDesc =>
      'ใส่รหัสผ่านของกระเป๋าเงินอื่นที่ใช้สมุดที่อยู่นี้';

  @override
  String get deskConJoinWallet => 'กระเป๋าเงิน';

  @override
  String get deskConJoinPassword => 'รหัสผ่าน';

  @override
  String get deskConJoinDone => 'เปิดสมุดที่อยู่แล้ว';

  @override
  String deskHomeSendTo(String amount, String name) {
    return 'ส่ง $amount ให้ $name';
  }

  @override
  String deskHomeSendAmount(String amount) {
    return 'ส่ง $amount';
  }

  @override
  String get deskHomeSendOnly => 'ส่ง';

  @override
  String deskHomeRequestFrom(String amount, String name) {
    return 'ขอ $amount จาก $name';
  }

  @override
  String deskHomeRequestAmount(String amount) {
    return 'ขอ $amount';
  }

  @override
  String deskHomeRequestName(String name) {
    return 'ขอจาก $name';
  }

  @override
  String get deskHomeRequestOnly => 'ขอ';

  @override
  String deskHomeMaxAmount(String amount) {
    return '$amount (สูงสุด)';
  }

  @override
  String get deskHomeMaxWord => 'สูงสุด';

  @override
  String get deskHomeOpenCode => 'เปิดโค้ดนี้ในหน้าส่ง';

  @override
  String deskHomeNoMatch(String text) {
    return 'ไม่พบผู้ติดต่อหรือที่อยู่ที่ตรงกับ “$text”';
  }

  @override
  String deskHomeOver(String spendable) {
    return 'มากกว่ายอดที่ใช้ได้ ($spendable)';
  }

  @override
  String deskHomeFee(String fee, String after) {
    return 'ค่าธรรมเนียม $fee · ยอดคงเหลือหลังส่ง $after';
  }

  @override
  String deskHomeMessage(String text) {
    return 'ข้อความ: $text';
  }

  @override
  String get deskHomeRequestsOff => 'ใบแจ้งหนี้ปิดอยู่';

  @override
  String deskHomeNotPayer(String name) {
    return '$name ไม่มีกระเป๋าเงินที่จับคู่ไว้ให้ขอ คำขอจะเปิดโดยไม่มีผู้จ่าย';
  }

  @override
  String get deskSysNoticeTitle => 'ได้รับการชำระเงิน';

  @override
  String get deskSysNoticeOpen => 'เปิด';

  @override
  String get deskSetSystemNotices => 'การแจ้งเตือนของระบบ';

  @override
  String get deskSetSynSystemNotices =>
      'แจ้งเตือน, การแจ้งเตือน, แบนเนอร์, ป๊อปอัป, ได้รับการชำระเงิน, เดสก์ท็อป';

  @override
  String get deskE1PhSetLine => 'ลิงก์ โค้ดแบบพบหน้า และไฟล์';

  @override
  String get deskPaySentTitle => 'ส่งการชำระเงินแล้ว';

  @override
  String get deskPaySentBody => 'แสดงที่หน้าแรกและในประวัติจนกว่าจะสำเร็จ';

  @override
  String get deskPaySentWaiting => 'รอกระเป๋าเงินของผู้รับ';

  @override
  String get deskPaySentPosted => 'ส่งเข้าเครือข่ายแล้ว รอเข้าบล็อก';

  @override
  String deskPairDomainChecking(String domain) {
    return 'กำลังตรวจสอบ $domain…';
  }

  @override
  String deskPairDomainVerifiedBody(String name, String domain) {
    return '$domain ยืนยันว่านี่คือกระเป๋าเงินของ $name ไม่ต้องเปรียบเทียบคำ';
  }

  @override
  String deskPairVerifiedByDomain(String domain) {
    return 'ยืนยันผ่าน $domain';
  }

  @override
  String get deskBarPublicNode => 'โหนดสาธารณะ';

  @override
  String get deskNodeUsingPublic => 'กำลังใช้โหนดสาธารณะ';

  @override
  String deskNodeTipCatchingUp(String host) {
    return 'กำลังใช้ $host · โหนดในเครื่องกำลังตามให้ทัน';
  }

  @override
  String deskNodeTipNotSyncing(String host) {
    return 'กำลังใช้ $host · โหนดในเครื่องไม่ซิงค์';
  }

  @override
  String get deskNodeCatchingUp => 'โหนดในเครื่องกำลังตามให้ทัน';

  @override
  String deskNodeCatchingUpPct(String percent) {
    return 'โหนดในเครื่องกำลังตามให้ทัน $percent';
  }

  @override
  String get deskNodeCatchingUpNote =>
      'โหนดในเครื่องกำลังตามให้ทัน กระเป๋าเงินจะกลับไปใช้โหนดนี้เองเมื่อซิงค์เสร็จ';

  @override
  String deskNodeCatchingUpNotePct(String percent) {
    return 'โหนดในเครื่องกำลังตามให้ทัน $percent กระเป๋าเงินจะกลับไปใช้โหนดนี้เองเมื่อซิงค์เสร็จ';
  }

  @override
  String get deskNodeNotSyncing => 'โหนดในเครื่องไม่ซิงค์';

  @override
  String deskNodeNotSyncingNote(int minutes) {
    return 'โหนดในเครื่องไม่ซิงค์: ไม่คืบหน้ามา $minutes นาทีแล้ว การรีสตาร์ทมักช่วยให้กลับมาซิงค์ได้';
  }

  @override
  String deskSetLnodeNotSyncingText(int minutes) {
    return 'ไม่คืบหน้ามา $minutes นาทีแล้ว การรีสตาร์ทมักช่วยให้กลับมาซิงค์ได้';
  }

  @override
  String get deskNodeRestart => 'เริ่มโหนดใหม่';

  @override
  String get deskNodeMarkerNotSyncing => 'ไม่ซิงค์';

  @override
  String deskPairDomainCheckingNote(String domain) {
    return 'หาก $domain ยืนยันกระเป๋าเงินนี้ ไม่ต้องเปรียบเทียบคำ';
  }

  @override
  String deskPairDomainRefused(String domain) {
    return '$domain ไม่ยืนยันกระเป๋าเงินนี้';
  }

  @override
  String get deskRecvCopyEpic1 => 'คัดลอกที่อยู่ epic1';

  @override
  String get deskE1FromLink => 'จากลิงก์';

  @override
  String deskE1SendLinkAsks(String amount) {
    return 'ลิงก์ขอ $amount';
  }

  @override
  String get deskE1PaymentLink => 'ลิงก์ชำระเงิน';

  @override
  String get deskE1RequestLink => 'ลิงก์คำขอชำระเงิน';

  @override
  String get deskRecvRequestQrLabel => 'โค้ด QR ของลิงก์คำขอชำระเงิน';

  @override
  String get deskRecvInvoiceLine => 'ถึงผู้ติดต่อที่จับคู่แล้ว';

  @override
  String get deskRecvAskHelper =>
      'กรอกในหน้าส่งของผู้จ่าย ผู้จ่ายแก้ไขได้ทั้งสองช่อง';

  @override
  String get deskRecvClearRequestSem => 'ล้างจำนวนและข้อความ';

  @override
  String get deskRecvQrPayment => 'ลิงก์ชำระเงิน';

  @override
  String get deskRecvQrRequest => 'ลิงก์คำขอชำระเงิน';

  @override
  String get deskE1AddrChangedPhTitle => 'ที่อยู่ epic1 เปลี่ยนแล้ว';

  @override
  String get deskE1AddrChangedText =>
      'ลิงก์และโค้ดที่แชร์ก่อนอัปเดตนี้ใช้ไม่ได้แล้ว แชร์ที่อยู่อีกครั้ง';

  @override
  String get deskMbTitle => 'กล่องข้อความ';

  @override
  String get deskMbHelpSem => 'เกี่ยวกับกล่องข้อความ';

  @override
  String get deskMbFieldLabel => 'กล่องข้อความ';

  @override
  String get deskMbReadsAll => 'กระเป๋าเงินนี้อ่านทุกกล่องข้อความในรายการ';

  @override
  String get deskMbProbeTls => 'การเชื่อมต่อที่ปลอดภัย';

  @override
  String get deskMbProbeGreeting => 'การทักทาย Epicmail';

  @override
  String get deskMbProbePush => 'การแจ้งทันที';

  @override
  String get deskMbProbeOk => 'ผ่าน';

  @override
  String get deskMbProbeNoAnswer => 'ไม่ตอบสนอง';

  @override
  String get deskMbProbeNotOffered => 'ไม่มีให้';

  @override
  String get deskMbProbeNotChecked => 'ไม่ได้ตรวจ';

  @override
  String deskMbProbeLine(String step, String result) {
    return '$step: $result';
  }

  @override
  String deskMbProbeFailedTitle(String host) {
    return '$host ไม่ผ่านการทดสอบ';
  }

  @override
  String get deskMbProbeFailedText => 'ยังเพิ่มได้ สถานะจะแสดงในรายการ';

  @override
  String get deskMbAddAnyway => 'เพิ่มต่อไป';

  @override
  String get deskMbStateOk => 'เชื่อมต่อแล้ว · มีการแจ้งทันที';

  @override
  String get deskMbStateNoPush => 'เชื่อมต่อแล้ว · ไม่มีการแจ้งทันที';

  @override
  String deskMbStateDown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ไม่สำเร็จ $n ครั้ง',
    );
    return 'ไม่ตอบสนอง · $_temp0';
  }

  @override
  String get deskMbStateConnecting => 'กำลังเชื่อมต่อ…';

  @override
  String deskMbLastSuccess(String when) {
    return 'สำเร็จล่าสุด $when';
  }

  @override
  String deskMbLastSuccessBy(String operator, String when) {
    return '$operator · สำเร็จล่าสุด $when';
  }

  @override
  String get deskMbNoSuccessYet => 'ยังไม่เคยสำเร็จ';

  @override
  String get deskMbNotAnAddress =>
      'ไม่ใช่ที่อยู่กล่องข้อความ ใช้ โฮสต์ หรือ โฮสต์:พอร์ต';

  @override
  String get deskMbRefusedLocal =>
      'ไม่ได้เพิ่ม: กระเป๋าเงินอื่นเข้าถึงกล่องข้อความที่ใช้ที่อยู่ภายในหรือที่อยู่ส่วนตัวไม่ได้';

  @override
  String get deskMbFull => 'รายการเต็มแล้ว ลบหนึ่งรายการก่อน';

  @override
  String get deskMbLastDefaultTitle => 'ลบกล่องข้อความเริ่มต้นกล่องสุดท้ายไหม?';

  @override
  String get deskMbLastDefaultText =>
      'หากไม่มีกล่องข้อความเริ่มต้น จะมีเพียงกระเป๋าเงินที่มีกล่องข้อความกล่องใดกล่องหนึ่งของกระเป๋าเงินนี้ในรายการเท่านั้นที่ชำระเงินให้ได้ และการจ่ายด้วยลิงก์ epic1 จะถามหากล่องข้อความของผู้รับ';

  @override
  String get deskMbNoneReachableTitle => 'ไม่มีกล่องข้อความที่เข้าถึงได้';

  @override
  String get deskMbNoneReachableText =>
      'การชำระเงินและข้อความจะรอจนกว่าจะมีกล่องหนึ่งตอบสนอง';

  @override
  String get deskMbHelp1 =>
      'กล่องข้อความคือเซิร์ฟเวอร์ที่เก็บการชำระเงินและข้อความไว้จนกว่ากระเป๋าเงินนี้จะอ่าน';

  @override
  String get deskMbHelp2 =>
      'กระเป๋าเงินเลือกจากรายการนี้เอง กระเป๋าเงินสองใบต้องมีกล่องข้อความร่วมกันหนึ่งกล่องจึงจะติดต่อกันได้';

  @override
  String get deskMbHelp3 =>
      'กล่องข้อความที่หยุดตอบสนองยังอยู่ในรายการ ระหว่างนั้นกล่องอื่นจะรับส่งข้อความแทน';

  @override
  String get deskMbHelp4 =>
      'ไม่มีการแจ้งทันที: กล่องข้อความไม่ได้เสนอที่จะแจ้งกระเป๋าเงินเมื่อมีข้อความเข้า กระเป๋าเงินจะถามอีกครั้งภายหลัง';

  @override
  String get deskMbHelp5 =>
      'ที่อยู่ Epicbox แบบเดิมมีการตั้งค่าเซิร์ฟเวอร์ของตัวเอง';

  @override
  String get deskRecvNoMailbox => 'ไม่มีกล่องข้อความที่เข้าถึงได้';

  @override
  String get deskNsmTitle => 'ไม่มีกล่องข้อความร่วมกัน';

  @override
  String get deskNsmBody =>
      'ไม่ได้ส่งสิ่งใด กระเป๋าเงินนี้ไม่มีกล่องข้อความเริ่มต้นในรายการ ผู้จ่ายและผู้รับต้องมีกล่องข้อความร่วมกันหนึ่งกล่อง';

  @override
  String get deskNsmFieldLabel => 'กล่องข้อความของผู้รับ';

  @override
  String get deskNsmFieldHint => 'โฮสต์ หรือ โฮสต์:พอร์ต';

  @override
  String get deskNsmFieldHelp =>
      'จะถูกเพิ่มในรายการกล่องข้อความของกระเป๋าเงินนี้';

  @override
  String get deskNsmDefaults => 'กล่องข้อความเริ่มต้น';

  @override
  String get deskNsmAddAndPay => 'เพิ่มและชำระ';

  @override
  String get deskNsmAddAnywayAndPay => 'เพิ่มต่อไปและชำระ';

  @override
  String get deskMbStateNoMux => 'ไม่มีการแจ้งทันที · ไม่ได้ใช้';

  @override
  String get deskE1ErrOlderVersion =>
      'สร้างโดยแอปเวอร์ชันเก่าและอ่านไม่ได้แล้ว ใช้ที่อยู่ Epicbox แบบเดิม หรือที่อยู่หรือลิงก์ epic1 จากแอปที่อัปเดตแล้ว';

  @override
  String deskErrNotDeliveredRefused(String relay) {
    return 'ส่งไม่ถึง: $relay ปฏิเสธ การชำระเงินรออยู่ในประวัติ ยกเลิกที่นั่นเพื่อปลดล็อกเหรียญ';
  }

  @override
  String deskErrRelayRefused(String relay) {
    return '$relay ปฏิเสธการชำระเงิน';
  }

  @override
  String get deskInvNoticeSendDeclined =>
      'เหรียญกลับเข้ายอดคงเหลือแล้ว ผู้รับปฏิเสธการชำระเงิน';

  @override
  String get deskInvNoticePaymentRefused =>
      'การชำระเงินขาเข้าถูกปฏิเสธ: กระเป๋าเงินนี้มีการชำระเงินที่รอผู้ส่งดำเนินการให้เสร็จมากเกินไป ส่งอีกครั้งได้เมื่อบางรายการสำเร็จ';

  @override
  String get deskInvNoticePaymentRefusedSender =>
      'การชำระเงินขาเข้าถูกปฏิเสธ: มีการชำระเงินจากผู้ส่งรายเดียวกันที่รอผู้ส่งรายนั้นมากเกินไป ส่งอีกครั้งได้เมื่อบางรายการสำเร็จ';

  @override
  String deskInvNoticePaymentRefusedFrom(String who) {
    return 'การชำระเงินจาก $who ถูกปฏิเสธ: กระเป๋าเงินนี้มีการชำระเงินที่รอผู้ส่งดำเนินการให้เสร็จมากเกินไป ส่งอีกครั้งได้เมื่อบางรายการสำเร็จ';
  }

  @override
  String deskInvNoticePaymentRefusedSenderFrom(String who) {
    return 'การชำระเงินจาก $who ถูกปฏิเสธ: มีการชำระเงินจากผู้ส่งรายนี้ที่รอผู้ส่งมากเกินไป ส่งอีกครั้งได้เมื่อบางรายการสำเร็จ';
  }

  @override
  String deskMbCount(int n) {
    return '$n กล่องข้อความ';
  }

  @override
  String get deskFinPostedBeforeText =>
      'การชำระเงินนี้ทำให้เสร็จและส่งเข้าเครือข่ายไปแล้วก่อนหน้านี้ ไม่มีการส่งซ้ำ ติดตามได้ในประวัติ';

  @override
  String deskImpSignedBeforeText(String file) {
    return 'ไฟล์ชำระเงินนี้ลงนามไว้แล้วก่อนหน้านี้ บันทึกไฟล์ตอบกลับเดิมอีกครั้งเป็น $file ส่งคืนให้ผู้ส่งหากผู้ส่งยังไม่ได้รับ';
  }

  @override
  String deskTfSignedBefore(String path) {
    return 'ลงนามไว้แล้วก่อนหน้านี้ บันทึกไฟล์ตอบกลับอีกครั้งไว้ที่ $path';
  }

  @override
  String get deskCoTitle => 'คำขอชำระเงิน';

  @override
  String deskCoRequestedBy(String domain) {
    return 'ขอโดย $domain';
  }

  @override
  String get deskCoUnknownRequester => 'ไม่ทราบผู้ขอ';

  @override
  String get deskCoDomainChecked => 'ตรวจสอบโดเมนแล้ว';

  @override
  String deskCoApproveOnlyAt(String domain) {
    return 'อนุมัติเฉพาะเมื่อคุณกำลังชำระเงินที่ $domain อยู่ตอนนี้';
  }

  @override
  String get deskCoCaution =>
      'คำขอนี้ไม่ได้พิสูจน์ว่าเว็บไซต์ใดสร้างขึ้น อนุมัติเฉพาะเมื่อคุณเริ่มการชำระเงินนี้เอง';

  @override
  String get deskCoAmount => 'จำนวน';

  @override
  String get deskCoNetworkFee => 'ค่าธรรมเนียมเครือข่าย';

  @override
  String deskCoExpiresIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'หมดอายุในอีกประมาณ $count นาที',
    );
    return '$_temp0';
  }

  @override
  String deskCoAnswerGoesTo(String host) {
    return 'คำตอบจะส่งไปที่ $host';
  }

  @override
  String get deskCoShopCompletes =>
      'ร้านค้าจะดำเนินการชำระเงินให้เสร็จ คุณปิดวอลเล็ตได้แล้ว';

  @override
  String get deskCoApprove => 'อนุมัติ';

  @override
  String get deskCoDecline => 'ปฏิเสธ';

  @override
  String deskCoChecking(String domain) {
    return 'กำลังตรวจสอบ $domain…';
  }

  @override
  String deskCoKeyChanged(String domain) {
    return '$domain ลงนามคำขอนี้ด้วยคีย์ใหม่ เว็บไซต์อาจเปลี่ยนคีย์ หรืออาจมีคนแอบอ้างเป็นเว็บไซต์นี้';
  }

  @override
  String get deskCoKeyChangedConfirm => 'อนุมัติด้วยคีย์ใหม่ไหม';

  @override
  String deskCoKeyChangedConfirmBody(String domain) {
    return 'อนุมัติเฉพาะเมื่อคุณกำลังชำระเงินที่ $domain อยู่ตอนนี้ จากนั้นวอลเล็ตจะจำคีย์ใหม่ไว้';
  }

  @override
  String get deskCoExpired => 'คำขอนี้หมดอายุแล้ว ไม่มีการชำระเงิน';

  @override
  String get deskCoNotOpened => 'ไม่ได้เปิดคำขอ';

  @override
  String get deskCoWhyNoClaim =>
      'ลิงก์ต้องระบุว่าเว็บไซต์ใดสร้างคำขอ ลิงก์นี้ไม่ได้ระบุ ไม่มีการชำระเงิน';

  @override
  String deskCoWhyNotChecked(String domain) {
    return 'วอลเล็ตตรวจสอบ $domain ไม่ได้ ไม่มีการชำระเงิน ลองอีกครั้ง หรือขอลิงก์ใหม่จากร้านค้า';
  }

  @override
  String deskCoWhyFalseClaim(String domain) {
    return '$domain ไม่ได้ยืนยันคำขอนี้ อาจมีคนแอบอ้างเป็นเว็บไซต์นี้ ไม่มีการชำระเงิน';
  }

  @override
  String get deskCoWhyBadLink =>
      'ลิงก์นี้ไม่ใช่คำขอชำระเงินที่วอลเล็ตอ่านได้ ไม่มีการชำระเงิน';

  @override
  String deskCoApproved(String domain) {
    return 'อนุมัติแล้ว กำลังรอให้ $domain ชำระเงินให้เสร็จ';
  }

  @override
  String get deskCoApprovedUnknown =>
      'อนุมัติแล้ว กำลังรอให้ร้านค้าชำระเงินให้เสร็จ';

  @override
  String deskCoReference(String code) {
    return 'รหัสอ้างอิง $code';
  }

  @override
  String get deskCoRefusedTitle => 'การชำระเงินถูกปฏิเสธ';

  @override
  String get deskCoRefusedFinalized =>
      'ร้านค้ารับคำตอบอื่นสำหรับคำสั่งซื้อนี้ไปแล้ว';

  @override
  String get deskCoRefusedExpired => 'คำขอหมดอายุก่อนที่ร้านค้าจะได้รับคำตอบ';

  @override
  String get deskCoRefusedSpent => 'เหรียญของการชำระเงินนี้ถูกใช้ไปที่อื่นแล้ว';

  @override
  String get deskCoRefusedBad => 'ร้านค้าใช้คำตอบนี้ไม่ได้';

  @override
  String get deskCoRefusedOther => 'ร้านค้าปฏิเสธการชำระเงิน';

  @override
  String get deskCoCancelFailed =>
      'วอลเล็ตกู้คืนเหรียญไม่ได้ ลองใช้ “กู้คืนเหรียญ” ในประวัติ หรือรอ เหรียญจะกลับเข้ายอดคงเหลือเมื่อการชำระเงินหมดอายุ';

  @override
  String deskCoPaymentTo(String domain) {
    return 'ชำระเงินให้ $domain';
  }

  @override
  String get deskCoPaymentToUnknown => 'ชำระเงินให้ผู้ขอที่ไม่รู้จัก';

  @override
  String get txCheckoutMethod => 'ร้านค้า';

  @override
  String get deskCoStatusWaiting => 'รอร้านค้า';

  @override
  String get deskCoStatusPosted => 'ร้านค้าส่งเข้าเครือข่ายแล้ว';

  @override
  String deskCoPosted(String domain) {
    return '$domain ส่งการชำระเงินเข้าเครือข่ายแล้ว กำลังรอให้เข้าบล็อก';
  }

  @override
  String get deskCoPostedUnknown =>
      'ร้านค้าส่งการชำระเงินเข้าเครือข่ายแล้ว กำลังรอให้เข้าบล็อก';

  @override
  String get deskCoStatusRefused => 'ถูกปฏิเสธ';

  @override
  String get deskCoStatusExpired => 'หมดอายุ';

  @override
  String get deskCoExpiredDetail =>
      'เหรียญกลับเข้ายอดคงเหลือแล้ว ร้านค้าไม่ได้ชำระเงินให้เสร็จทันเวลา';

  @override
  String get deskCoRefusedDetail =>
      'เหรียญกลับเข้ายอดคงเหลือแล้ว ร้านค้าปฏิเสธการชำระเงิน';

  @override
  String get deskCoCancelPayment => 'ยกเลิกการชำระเงิน';

  @override
  String get deskCoCancelled => 'การชำระเงินของคุณถูกยกเลิก ไม่มีการชำระเงิน';

  @override
  String get deskCoTorOnly =>
      'ติดต่อร้านค้าไม่ได้ขณะที่วอลเล็ตใช้ Tor เท่านั้น “กู้คืนเหรียญ” ปลดล็อกยอดเงินของคุณได้ทันทีโดยเสียค่าธรรมเนียมเครือข่าย หรือยอดเงินจะกลับมาเมื่อการชำระเงินหมดอายุ';

  @override
  String get deskCoRefusedCancelled => 'ร้านค้ายกเลิกคำขอนี้แล้ว';

  @override
  String get phoneHomeShowPrice => 'แสดงราคา 1 EPIC';

  @override
  String get phoneHomeShowValue => 'แสดงมูลค่ายอดคงเหลือ';

  @override
  String get deskConBtLabsNote => 'BT Labs ผู้สร้างกระเป๋าเงินนี้';

  @override
  String get deskOvEmptyHintEpic1 => 'แชร์ที่อยู่ epic1 เพื่อรับ EPIC ครั้งแรก';

  @override
  String deskKitPasswordShow(String keys) {
    return 'แสดงรหัสผ่าน ($keys)';
  }

  @override
  String deskKitPasswordHide(String keys) {
    return 'ซ่อนรหัสผ่าน ($keys)';
  }

  @override
  String get deskRecvCodeSwitch => 'ที่อยู่ที่แสดง';

  @override
  String get phoneRecvOtherCodeLine => 'แสดงโค้ด QR ของที่อยู่นี้';

  @override
  String get deskSetAcctPayPassword => 'ถามรหัสผ่านเมื่อชำระเงิน';

  @override
  String get deskSetAcctPayPasswordHint =>
      'ก่อนการส่งหรือชำระเงินทุกครั้ง เฉพาะกระเป๋าเงินนี้';

  @override
  String get deskSetAcctPayOffTitle => 'ชำระเงินโดยไม่ใช้รหัสผ่าน?';

  @override
  String get deskSetAcctPayOffBody =>
      'ใครก็ตามที่ใช้คอมพิวเตอร์เครื่องนี้ขณะกระเป๋าเงินปลดล็อกอยู่ สามารถส่ง EPIC ของคุณได้ การปลดล็อกยังต้องใช้รหัสผ่านเหมือนเดิม';

  @override
  String get deskSetAcctPayOffKeep => 'ถามต่อไป';

  @override
  String get deskSetAcctPayOffConfirm => 'ปิด';

  @override
  String get phoneSettingsPayPin => 'ถาม PIN เมื่อชำระเงิน';

  @override
  String get phoneSettingsPayPassphrase => 'ถามวลีรหัสผ่านเมื่อชำระเงิน';

  @override
  String get phoneSettingsPayPinLine => 'ก่อนการส่งหรือชำระเงินทุกครั้ง';

  @override
  String get phoneSettingsPayOffTitle => 'ชำระเงินโดยไม่ใช้ PIN?';

  @override
  String get phoneSettingsPayOffTitlePassphrase =>
      'ชำระเงินโดยไม่ใช้วลีรหัสผ่าน?';

  @override
  String get phoneSettingsPayOffBody =>
      'ส่งการชำระเงินได้โดยไม่ใช้ PIN การปลดล็อกยังคงถาม PIN';

  @override
  String get phoneSettingsPayOffBodyPassphrase =>
      'ส่งการชำระเงินได้โดยไม่ใช้วลีรหัสผ่าน การปลดล็อกยังคงถามวลีรหัสผ่าน';

  @override
  String get phoneSettingsPayOffKeep => 'ถามต่อไป';

  @override
  String get phoneSettingsPayOffConfirm => 'ปิด';

  @override
  String get phoneSettingsPayOffPinReason =>
      'ใส่ PIN เพื่อเลิกถาม PIN เมื่อชำระเงิน';

  @override
  String get phoneSettingsPayOffPassphraseReason =>
      'ใส่วลีรหัสผ่านเพื่อเลิกถามวลีรหัสผ่านเมื่อชำระเงิน';

  @override
  String get deskSetSynPayPassword =>
      'pin, รหัสผ่าน, ยืนยัน, ส่ง, ชำระ, อนุมัติ, ไม่ใช้รหัสผ่าน';

  @override
  String deskInvPayerApproveTextNoPassword(String total) {
    return '$total EPIC จะออกจากกระเป๋าเงินนี้';
  }

  @override
  String get linkSetupTitle => 'เชื่อมโยงกับอุปกรณ์อื่น';

  @override
  String get linkSetupSub => 'ใช้กระเป๋าเงินจากอุปกรณ์อื่นที่นี่ด้วย';

  @override
  String get linkSetupLead =>
      'ใช้กระเป๋าเงินเดียวกันบนสองอุปกรณ์ เช่น โทรศัพท์และคอมพิวเตอร์ จ่ายจากเครื่องไหนก็ได้ ทั้งสองแสดงทุกการชำระเงิน';

  @override
  String get linkSetupLimit =>
      'การเชื่อมโยงใช้ได้กับสองอุปกรณ์: เครื่องนี้และอีกหนึ่งเครื่อง';

  @override
  String get linkSetupStepsTitle => 'ขั้นตอน';

  @override
  String get linkSetupStepPhrase =>
      'ป้อนวลีกู้คืนของกระเป๋าเงินบนอุปกรณ์อีกเครื่อง';

  @override
  String get linkSetupStepLink => 'เชื่อมสองอุปกรณ์ด้วยโค้ด QR';

  @override
  String get linkSetupPhraseLead =>
      'เป็นกระเป๋าเงินเดียวกัน จึงเปิดด้วยวลีกู้คืนเดียวกัน อุปกรณ์อีกเครื่องแสดงวลีนี้ในการตั้งค่า';

  @override
  String get linkSetupLater => 'เชื่อมโยงภายหลัง';

  @override
  String devicesLinkedTo(String name) {
    return 'เชื่อมโยงกับ $name';
  }

  @override
  String get devicesExampleDrawing =>
      'คอมพิวเตอร์มีเงินออมและเงินใช้จ่าย โทรศัพท์มีเฉพาะเงินใช้จ่าย เงินใช้จ่ายเชื่อมโยงกันระหว่างสองเครื่อง';

  @override
  String get devicesExampleDesktop => 'คอมพิวเตอร์';

  @override
  String get devicesExamplePhone => 'โทรศัพท์';

  @override
  String get devicesExampleSavings => 'เงินออม';

  @override
  String get devicesExampleSpending => 'เงินใช้จ่าย';

  @override
  String get devicesExampleNotLinked => 'ไม่ได้เชื่อมโยง';

  @override
  String get devicesExampleNotHere => 'ไม่มีเงินออมที่นี่';

  @override
  String get devicesExampleLinked => 'เชื่อมโยงแล้ว';

  @override
  String get deskLinkSetupStepPassword =>
      'เลือกรหัสผ่านสำหรับคอมพิวเตอร์เครื่องนี้';

  @override
  String get deskLinkSetupPasswordLead =>
      'ใช้ปลดล็อกกระเป๋าเงินนี้บนคอมพิวเตอร์เครื่องนี้';

  @override
  String get deskLinkSetupStepLink => 'เชื่อมโยง';

  @override
  String get phoneLinkSetupStepPin => 'เลือก PIN สำหรับอุปกรณ์นี้';

  @override
  String get phoneLinkSetupPinNote => 'ใช้ปลดล็อกกระเป๋าเงินนี้บนอุปกรณ์นี้';

  @override
  String get sendWaitNotificationTitle => 'กำลังดำเนินการชำระเงินให้เสร็จ';

  @override
  String get sendWaitNotificationText => 'กำลังรอกระเป๋าเงินของผู้รับตอบกลับ';

  @override
  String get sendWaitNotificationChannel => 'กำลังรอการชำระเงิน';

  @override
  String get receiveWatchNotificationTitle => 'กำลังรอการชำระเงิน';

  @override
  String get receiveWatchNotificationText =>
      'ตรวจหาการชำระเงินขาเข้านานสูงสุด 15 นาที';

  @override
  String get holdNotificationStop => 'หยุด';

  @override
  String get sendWaitingKeepOpen =>
      'กำลังรอกระเป๋าเงินของผู้รับ เปิดแอปไว้จนกว่าจะยืนยัน';

  @override
  String get txDetailsCheckingAnswer => 'กำลังตรวจสอบคำตอบของผู้รับ…';

  @override
  String get txDetailsAnswerCame =>
      'กระเป๋าเงินของผู้รับตอบกลับแล้ว การชำระเงินกำลังดำเนินการ จึงยกเลิกไม่ได้';

  @override
  String get txDetailsMailboxNotRead =>
      'อ่านกล่องข้อความไม่ได้ อาจยังมีคำตอบอยู่ในนั้น';

  @override
  String get deskErrInputsReorged =>
      'บล็อกล่าสุดในเครือข่ายถูกแทนที่ การชำระเงินของคุณจะสำเร็จเมื่อได้รับการยืนยันอีกครั้ง โดยปกติภายในไม่กี่นาที';

  @override
  String phoneChangeInMinutes(int minutes) {
    return 'ใช้ได้ในอีกประมาณ $minutes นาที';
  }

  @override
  String phoneChangeAmountInMinutes(String amount, int minutes) {
    return '$amount ใช้ได้ในอีกประมาณ $minutes นาที';
  }

  @override
  String get phoneTxCancelsAtBlock => 'ยกเลิกที่บล็อก';

  @override
  String get phoneTxCoinsUsed => 'หักจากยอดคงเหลือ';

  @override
  String get phoneTxReturnedToBalance => 'กลับเข้ายอดคงเหลือ';

  @override
  String deskOvAvailableIn(String amount, int minutes) {
    return '$amount ใช้ได้ในอีกประมาณ $minutes นาที';
  }

  @override
  String deskSendAvailableIn(String amount, int minutes) {
    return 'ส่ง $amount EPIC ได้ในอีกประมาณ $minutes นาที';
  }

  @override
  String deskSendAvailableInHidden(int minutes) {
    return 'ส่งยอดคงเหลือบางส่วนได้ในอีกประมาณ $minutes นาที';
  }

  @override
  String get deskTxFactCoinsUsed => 'หักจากยอดคงเหลือ';

  @override
  String get deskTxFactReturned => 'คืนเข้ายอดคงเหลือ';

  @override
  String get deskTxNowCancelledSend =>
      'เหรียญกลับเข้ายอดคงเหลือแล้ว ไม่มีการชำระเงิน';

  @override
  String get deskTxStatusCancelledReturned => 'ยกเลิกแล้ว · คืนเหรียญแล้ว';

  @override
  String get deskInvNoticeSendDeclinedTitle => 'ผู้รับปฏิเสธการชำระเงิน';

  @override
  String deskInvNoticeSendDeclinedNote(String note) {
    return 'หมายเหตุจากผู้รับ: “$note” เหรียญกลับเข้ายอดคงเหลือแล้ว';
  }

  @override
  String get phoneStepPaidScan => 'สแกนโค้ดใบแจ้งหนี้';

  @override
  String get phoneQrDonePayerScanned => 'ผู้จ่ายสแกนโค้ดนี้แล้ว';

  @override
  String get phoneQrDoneRequestRead => 'อุปกรณ์นี้สแกนโค้ดใบแจ้งหนี้แล้ว';

  @override
  String get phoneQrDoneRecipientScanned => 'ผู้รับสแกนโค้ดคำตอบแล้ว';

  @override
  String get phoneStepRequestShow => 'แสดงโค้ดใบแจ้งหนี้';

  @override
  String get deskSetCurrencyHint =>
      'สกุลเงินสำหรับมูลค่าและราคา EPIC รายการโปรดอยู่ด้านบนของรายการและในหน้าราคา EPIC';

  @override
  String get deskSetShowPricesHint =>
      'แสดงมูลค่าในสกุลเงินที่เลือกใต้จำนวนเงิน และราคา EPIC ในแถบสถานะ BT Labs เป็นผู้รวบรวมและลงนามราคา กระเป๋าเงินดาวน์โหลดรายการเดียวสำหรับทุกสกุลเงิน';

  @override
  String get deskBarNoPrice => 'ไม่มีราคา';

  @override
  String get deskCurKeyMove => 'เลื่อน';

  @override
  String get deskCurKeyChoose => 'เลือก';

  @override
  String get deskCurKeyClose => 'ปิด';

  @override
  String get deskPriceKeyRead => 'อ่านกราฟ';

  @override
  String deskPriceMarkets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ตลาด',
    );
    return '$_temp0';
  }

  @override
  String get deskCurSearchLabel => 'ค้นหาสกุลเงิน';

  @override
  String get deskSetSynCurrency =>
      'สกุลเงิน, เงิน, อัตราแลกเปลี่ยน, ดอลลาร์, ยูโร, ปอนด์, เยน, บาท, บิตคอยน์, fiat';

  @override
  String get deskSetSynShowPrices => 'ราคา, มูลค่า, อัตรา, fiat';

  @override
  String get deskRestoreAddrText =>
      'ที่อยู่ Epicbox ของคุณเปลี่ยนแล้ว โปรดอัปเดตในที่ที่บันทึกไว้';

  @override
  String get deskRestoreAddrLink => 'ดูที่อยู่';

  @override
  String deskOvWaitingAnswer(String amount) {
    return '$amount รอคำตอบ';
  }

  @override
  String deskOvWaitingBlock(String amount) {
    return '$amount รอบล็อก';
  }

  @override
  String phoneChangeWaitingFor(String name) {
    return 'รอ $name ตอบกลับ';
  }

  @override
  String phoneChangeAmountWaitingFor(String amount, String name) {
    return '$amount รอ $name ตอบกลับ';
  }

  @override
  String get phoneChangeWaitingAnswer => 'รอคำตอบ';

  @override
  String phoneChangeAmountWaitingAnswer(String amount) {
    return '$amount รอคำตอบ';
  }

  @override
  String phoneChangeWaitingAnswers(int count) {
    return 'รอคำตอบ $count รายการ';
  }

  @override
  String phoneChangeAmountWaitingAnswers(String amount, int count) {
    return '$amount รอคำตอบ $count รายการ';
  }

  @override
  String get phoneChangeWaitingBlock => 'รอบล็อก';

  @override
  String phoneChangeAmountWaitingBlock(String amount) {
    return '$amount รอบล็อก';
  }

  @override
  String deskErrNodeAnswered(String answer) {
    return 'คำตอบของโหนด: $answer';
  }

  @override
  String get deskFinPosting => 'กำลังส่งการชำระเงินเข้าเครือข่าย';

  @override
  String get deskFinPostingText =>
      'ทำการชำระเงินให้เสร็จแล้ว โหนดยังไม่รับ ติดตามได้ในประวัติ';

  @override
  String deskInvPaySaysPosted(String name) {
    return '$name แจ้งว่าส่งแล้ว';
  }

  @override
  String get phoneProgWaitingPost => 'รอผู้ขอส่งการชำระเงินเข้าเครือข่าย';

  @override
  String phoneProgWaitingPostNamed(String name) {
    return 'รอ $name ส่งการชำระเงินเข้าเครือข่าย';
  }

  @override
  String get deskSetRowPostWayHint =>
      'เงียบก่อน ส่งต่อจากโหนดหนึ่งไปอีกโหนด ทันที ประกาศทันที';

  @override
  String get deskSetRowPostWayInfo =>
      'เงียบก่อน ซ่อนว่าการชำระเงินเริ่มจากโหนดใด';

  @override
  String get deskSetSynPostWay =>
      'dandelion, stem, fluff, broadcast, relay, ความเป็นส่วนตัว, ส่งเข้าเครือข่าย, กระจาย';

  @override
  String get deskCoCoinsBackAtExpiry =>
      'หากไม่กู้คืน เหรียญจะกลับเข้ายอดคงเหลือเมื่อการชำระเงินหมดอายุ';

  @override
  String get firstPaymentReceived => 'ได้รับการชำระเงิน';

  @override
  String get paymentSent => 'ส่งการชำระเงินแล้ว';

  @override
  String paymentAmountTo(String amount, String name) {
    return '$amount ถึง $name';
  }

  @override
  String get paymentApproveTitle => 'อนุมัติการชำระเงิน';

  @override
  String get settingsPaymentAnimations => 'ภาพเคลื่อนไหวการชำระเงิน';

  @override
  String get settingsPaymentSound => 'เสียง';

  @override
  String get settingsPaymentHaptics => 'การสั่น';

  @override
  String get screenLockTitle => 'ยืนยันว่าเป็นคุณ';

  @override
  String get screenLockFailed => 'ล็อกหน้าจอไม่ตอบสนอง ลองอีกครั้ง';

  @override
  String get screenLockShowPhrase => 'แสดงวลีกู้คืน';

  @override
  String get screenLockDelete => 'ลบกระเป๋าเงินนี้';

  @override
  String get setPinTitle => 'ตั้ง PIN';

  @override
  String get setPinNewTitle => 'PIN ใหม่';

  @override
  String get setPinHint =>
      'ตัวเลขหกหลักสำหรับเปิดกระเป๋าเงินและอนุมัติการชำระเงินบนโทรศัพท์เครื่องนี้';

  @override
  String get setPinBiometrics => 'ใช้ไบโอเมตริกในครั้งต่อไป';

  @override
  String setPinBiometricsNamed(String name) {
    return 'ใช้ $name ในครั้งต่อไป';
  }

  @override
  String get unlockRestoreTitle => 'กู้คืนกระเป๋าเงินนี้';

  @override
  String get unlockRestoreBody => 'ป้อนวลีกู้คืนเพื่อเปิดบนโทรศัพท์เครื่องนี้';

  @override
  String get restorePhraseOther =>
      'คำเหล่านี้มาจากกระเป๋าเงินอื่น ป้อนวลีกู้คืนของกระเป๋าเงินบนโทรศัพท์เครื่องนี้';

  @override
  String get welcomeName => 'Epic Wallet';

  @override
  String get welcomeLine => 'เงินสดดิจิทัลส่วนตัว';

  @override
  String get welcomeCreate => 'สร้างกระเป๋าเงินของฉัน';

  @override
  String get welcomeCreating => 'กำลังสร้างกระเป๋าเงินของคุณ';

  @override
  String get firstReceiveTitle => 'กระเป๋าเงินของคุณพร้อมแล้ว';

  @override
  String get firstReceiveBody => 'มารับการชำระเงินครั้งแรกของคุณ';

  @override
  String get firstReceiveHint => 'ขอให้ผู้ส่งสแกนโค้ดนี้';

  @override
  String get firstReceiveWaiting => 'กำลังรอการชำระเงิน';

  @override
  String get firstReceiveComing => 'การชำระเงินกำลังเข้ามา';

  @override
  String get firstReceiveGo => 'ไปที่กระเป๋าเงิน';

  @override
  String homeReceivedConfirming(String count, String target) {
    return 'ได้รับแล้ว กำลังยืนยัน $count จาก $target';
  }

  @override
  String get setupTitle => 'ตั้งค่าให้เสร็จ';

  @override
  String setupProgress(String done, String total) {
    return 'ตั้งค่าให้เสร็จ $done จาก $total';
  }

  @override
  String get setupPhrase => 'บันทึกวลีกู้คืนของคุณ';

  @override
  String get setupPhraseLine =>
      '24 คำที่เปิดกระเป๋าเงินของคุณได้บนโทรศัพท์ทุกเครื่อง';

  @override
  String get deskMbNotEpicmail => 'เซิร์ฟเวอร์นี้ไม่ได้ใช้ Epicmail';

  @override
  String get deskMbNoMatch => 'ไม่พบกล่องข้อความที่ตรงกัน';

  @override
  String deskSlMovesAll(String server) {
    return 'กระเป๋าเงินทั้งหมดในคอมพิวเตอร์นี้จะใช้ $server';
  }

  @override
  String get deskSignInTitle => 'ลงชื่อเข้าใช้เว็บไซต์นี้หรือไม่';

  @override
  String get deskSignInAsks => 'ขอลงชื่อเข้าใช้';

  @override
  String deskSignInSameAccount(String primary) {
    return 'บัญชีเดียวกับ $primary';
  }

  @override
  String get deskSignInLead =>
      'เว็บไซต์จะได้รับคีย์เว็บไซต์ด้านล่าง และไม่เห็นยอดคงเหลือหรือการชำระเงินใด ๆ';

  @override
  String get deskSignInSiteKey => 'คีย์เว็บไซต์';

  @override
  String get deskSignInKeyThisSite => 'สร้างสำหรับเว็บไซต์นี้เท่านั้น';

  @override
  String deskSignInKeyFor(String primary) {
    return 'สร้างสำหรับ $primary';
  }

  @override
  String deskSignInFromQr(String site) {
    return 'ตรวจสอบว่าเว็บไซต์ที่เปิดในเบราว์เซอร์คือ $site';
  }

  @override
  String get deskSignInLocalDev => 'เว็บไซต์ทดสอบในเครื่อง';

  @override
  String get deskSignInChecking => 'กำลังตรวจสอบคำขอ…';

  @override
  String get deskSignInAction => 'ลงชื่อเข้าใช้';

  @override
  String get deskSignInSending => 'กำลังลงชื่อเข้าใช้…';

  @override
  String get deskSignInTryAgain => 'ลองอีกครั้ง';

  @override
  String get deskSignInDone => 'ลงชื่อเข้าใช้แล้ว';

  @override
  String deskSignInDoneAt(String site) {
    return 'ลงชื่อเข้าใช้ $site แล้ว';
  }

  @override
  String get deskSignInBrowserFailed =>
      'เบราว์เซอร์ไม่เปิด เริ่มใหม่ที่เว็บไซต์';

  @override
  String get deskSignInUnavailable => 'วอลเล็ตนี้ลงชื่อเข้าใช้เว็บไซต์ไม่ได้';

  @override
  String get deskSignInErrBadLink => 'ลิงก์ลงชื่อเข้าใช้นี้ไม่ถูกต้อง';

  @override
  String get deskSignInErrExpired =>
      'คำขอลงชื่อเข้าใช้นี้หมดอายุแล้ว เริ่มใหม่ที่เว็บไซต์';

  @override
  String get deskSignInErrWrongNetwork =>
      'คำขอลงชื่อเข้าใช้นี้เป็นของเครือข่ายอื่น';

  @override
  String deskSignInErrNotRelated(String site, String primary) {
    return '$site ไม่ได้เชื่อมกับ $primary ไม่มีการส่งข้อมูลใด';
  }

  @override
  String get deskSignInErrNotRelatedPlain =>
      'เว็บไซต์ไม่ได้เชื่อมกับบัญชีที่ขอ ไม่มีการส่งข้อมูลใด';

  @override
  String deskSignInErrRelatedDown(String site, String primary) {
    return 'ตรวจสอบ $site กับ $primary ไม่ได้ ลองอีกครั้ง';
  }

  @override
  String get deskSignInErrRelatedDownPlain =>
      'ตรวจสอบเว็บไซต์ไม่ได้ ลองอีกครั้ง';

  @override
  String get deskSignInErrRefused =>
      'เว็บไซต์ไม่รับการลงชื่อเข้าใช้ เริ่มใหม่ที่เว็บไซต์';

  @override
  String get deskSignInErrUnreachable =>
      'เว็บไซต์ไม่ตอบ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get deskSignInSites => 'เว็บไซต์';

  @override
  String get deskSignInSitesLead => 'เว็บไซต์ที่วอลเล็ตนี้เคยลงชื่อเข้าใช้';

  @override
  String get deskSignInSitesEmpty =>
      'ยังไม่มีเว็บไซต์ เว็บไซต์จะแสดงที่นี่หลังลงชื่อเข้าใช้ครั้งแรก';

  @override
  String get deskSignInSignedToday => 'ลงชื่อเข้าใช้วันนี้';

  @override
  String deskSignInSignedOn(String date) {
    return 'ลงชื่อเข้าใช้ $date';
  }

  @override
  String get deskSignInFirst => 'ลงชื่อเข้าใช้ครั้งแรก';

  @override
  String get deskSignInLast => 'ลงชื่อเข้าใช้ล่าสุด';

  @override
  String get deskSignInRemove => 'นำเว็บไซต์ออก';

  @override
  String get deskSignInRemoveShort => 'นำออก';

  @override
  String get deskSignInRemoveNote =>
      'การนำออกจะลบเว็บไซต์จากรายการนี้เท่านั้น เว็บไซต์ยังเก็บบันทึกของตัวเองและจะถามอีกครั้งเมื่อลงชื่อเข้าใช้ครั้งถัดไป';

  @override
  String get deskSignInRemoved => 'นำออกแล้ว';

  @override
  String deskSignInRemovedSite(String site) {
    return 'นำ $site ออกแล้ว';
  }

  @override
  String get deskSignInSitesHelpKey =>
      'แต่ละเว็บไซต์ได้รับคีย์เว็บไซต์ของตัวเอง เว็บไซต์สองแห่งไม่สามารถรู้จากคีย์ได้ว่าเป็นของวอลเล็ตเดียวกัน';

  @override
  String get deskSignInSitesView => 'ดู';

  @override
  String get deskSignInSitesSynonyms =>
      'ลงชื่อเข้าใช้, เข้าสู่ระบบ, ล็อกอิน, เว็บไซต์, คีย์เว็บไซต์';

  @override
  String get deskSignInBrowserOff =>
      'เว็บไซต์นี้รับการลงชื่อเข้าใช้ผ่านเบราว์เซอร์ เบราว์เซอร์ปิดอยู่ในโหมดเครือข่ายนี้';
}
