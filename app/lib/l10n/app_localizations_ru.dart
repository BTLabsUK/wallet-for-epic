// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'BT Wallet';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonClose => 'Закрыть';

  @override
  String get noticeLevelInfo => 'Информация';

  @override
  String get noticeLevelSuccess => 'Готово';

  @override
  String get noticeLevelWarning => 'Предупреждение';

  @override
  String get noticeLevelError => 'Ошибка';

  @override
  String get commonContinue => 'Продолжить';

  @override
  String get commonCopy => 'Копировать';

  @override
  String get commonDelete => 'Удалить';

  @override
  String get commonDone => 'Готово';

  @override
  String get commonError => 'Ошибка';

  @override
  String get commonOk => 'ОК';

  @override
  String get commonPaste => 'Вставить';

  @override
  String get commonRetry => 'Повторить';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonShare => 'Поделиться';

  @override
  String get commonUnknown => 'Неизвестно';

  @override
  String get passwordShow => 'Показать пароль';

  @override
  String get passwordHide => 'Скрыть пароль';

  @override
  String get slateCopyTooltip => 'Копировать текст платежа';

  @override
  String get slatePastedTitle => 'Вставленный платёж';

  @override
  String get slateCopyReply => 'Копировать ответ';

  @override
  String get biometricPromptTitle => 'Разблокировать кошелёк';

  @override
  String get biometricPromptSubtitle =>
      'Подтвердите отпечатком пальца или лицом';

  @override
  String get biometricPromptUsePin => 'Ввести PIN-код';

  @override
  String get amountEnterExample => 'Введите сумму, например 1,5';

  @override
  String amountTooManyDecimals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не более $count знака после запятой',
      many: 'Не более $count знаков после запятой',
      few: 'Не более $count знаков после запятой',
      one: 'Не более $count знака после запятой',
      zero: 'Только целые числа',
    );
    return '$_temp0';
  }

  @override
  String dateWithTime(String date, String time) {
    return '$date, $time';
  }

  @override
  String get dateToday => 'Сегодня';

  @override
  String get dateYesterday => 'Вчера';

  @override
  String get txMiningReward => 'Награда за майнинг';

  @override
  String get txRestoredFunds => 'Восстановлено';

  @override
  String txSpokenLabelled(String label, String row) {
    return '$label, $row';
  }

  @override
  String get txLabel => 'Метка';

  @override
  String get txLabelAdd => 'Добавить метку';

  @override
  String get txLabelEdit => 'Изменить метку';

  @override
  String get txLabelHint => 'Добавить метку';

  @override
  String get txLabelAddedNotice => 'Метка добавлена';

  @override
  String get txLabelSavedNotice => 'Метка сохранена';

  @override
  String get txLabelRemovedNotice => 'Метка удалена';

  @override
  String get txEditAdd => 'Добавить сведения';

  @override
  String get txEditEdit => 'Изменить сведения';

  @override
  String get txEditFrom => 'Отправитель';

  @override
  String get txEditFromHint => 'Адрес';

  @override
  String get txEditFromHelper => 'Не проверено. Только для учёта.';

  @override
  String get txMethodUnknown => 'Неизвестно';

  @override
  String get txManualTag => 'Добавлено вами';

  @override
  String txManualTip(String date) {
    return 'Добавлено вами $date. Не из блокчейна.';
  }

  @override
  String get txManualTipNoDate => 'Добавлено вами. Не из блокчейна.';

  @override
  String txManualTipFrom(String date) {
    return 'Добавлено вами $date. Не из блокчейна, не проверено.';
  }

  @override
  String get txManualTipFromNoDate =>
      'Добавлено вами. Не из блокчейна, не проверено.';

  @override
  String get txEditAddedNotice => 'Сведения добавлены';

  @override
  String get txEditSavedNotice => 'Сведения сохранены';

  @override
  String get txEditRemovedNotice => 'Сведения удалены';

  @override
  String get histConflictTitle => 'Сведения различаются';

  @override
  String histConflictLead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'В файле другие сведения для $n платежа. Текущие сведения остаются; чтобы заменить их, выберите сведения из файла.',
      many:
          'В файле другие сведения для $n платежей. Текущие сведения остаются; чтобы заменить их, выберите сведения из файла.',
      few:
          'В файле другие сведения для $n платежей. Текущие сведения остаются; чтобы заменить их, выберите сведения из файла.',
      one:
          'В файле другие сведения для $n платежа. Текущие сведения остаются; чтобы заменить их, выберите сведения из файла.',
    );
    return '$_temp0';
  }

  @override
  String get histConflictMine => 'Текущие';

  @override
  String get histConflictBackup => 'Файл';

  @override
  String get histConflictKeepAll => 'Оставить все текущие';

  @override
  String get histConflictImport => 'Импортировать';

  @override
  String get histConflictEmpty => 'пусто';

  @override
  String histImportedReplaced(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Заменено сведений: $n. Остальные сохранены.',
      many: 'Заменено сведений: $n. Остальные сохранены.',
      few: 'Заменено сведений: $n. Остальные сохранены.',
      one: 'Заменено сведений: $n. Остальные сохранены.',
    );
    return '$_temp0';
  }

  @override
  String get txOutgoingPayment => 'Исходящий платёж';

  @override
  String get txIncomingPayment => 'Входящий платёж';

  @override
  String get txStatusWaitingRecipient => 'Ждёт получателя';

  @override
  String get txStatusWaitingSender => 'Ждёт отправителя';

  @override
  String get txStatusSenderPosted => 'Отправитель сообщил о публикации';

  @override
  String get txStatusRequesterPosted => 'Запросивший сообщил о публикации';

  @override
  String txStatusConfirming(int count, int target) {
    return 'Подтверждение $count/$target';
  }

  @override
  String get txStatusCompleted => 'Завершён';

  @override
  String get txStatusCancelled => 'Отменён';

  @override
  String get txStatusFromBackup => 'Импортирован';

  @override
  String get txIconCancelled => 'Отменён';

  @override
  String get txIconIncoming => 'Входящий';

  @override
  String get txIconOutgoing => 'Исходящий';

  @override
  String get txSpokenHiddenAmount => 'сумма скрыта';

  @override
  String txSpokenMiningReward(String amount) {
    return 'Награда за майнинг: $amount';
  }

  @override
  String txSpokenRestoredFunds(String amount) {
    return 'Восстановлено: $amount';
  }

  @override
  String txSpokenCancelledSend(String amount) {
    return 'Отменённая отправка: $amount';
  }

  @override
  String txSpokenCancelledSendTo(String amount, String who) {
    return 'Отменённая отправка: $amount, получатель: $who';
  }

  @override
  String txSpokenCancelledReceive(String amount) {
    return 'Отменённое получение: $amount';
  }

  @override
  String txSpokenCancelledReceiveFrom(String amount, String who) {
    return 'Отменённое получение: $amount, отправитель: $who';
  }

  @override
  String txSpokenSending(String amount) {
    return 'Отправка: $amount';
  }

  @override
  String txSpokenSendingTo(String amount, String who) {
    return 'Отправка: $amount, получатель: $who';
  }

  @override
  String txSpokenReceiving(String amount) {
    return 'Получение: $amount';
  }

  @override
  String txSpokenReceivingFrom(String amount, String who) {
    return 'Получение: $amount, отправитель: $who';
  }

  @override
  String txSpokenSent(String amount) {
    return 'Отправлено: $amount';
  }

  @override
  String txSpokenSentTo(String amount, String who) {
    return 'Отправлено: $amount, получатель: $who';
  }

  @override
  String txSpokenReceived(String amount) {
    return 'Получено: $amount';
  }

  @override
  String txSpokenReceivedFrom(String amount, String who) {
    return 'Получено: $amount, отправитель: $who';
  }

  @override
  String txSpokenRow(String what, String status, String date) {
    return '$what, $status, $date';
  }

  @override
  String get errorInvalidMnemonic =>
      'Неверная фраза восстановления. Проверьте каждое слово и порядок слов.';

  @override
  String get errorWrongPassword => 'Неверный пароль.';

  @override
  String get errorWalletAlreadyExists =>
      'Кошелёк для этой сети уже существует.';

  @override
  String get errorWalletNotFound => 'Кошелёк для этой сети не найден.';

  @override
  String get errorNodeUnreachable =>
      'Не удаётся подключиться к узлу. Проверьте адрес узла и подключение к сети.';

  @override
  String get errorNotEnoughFunds =>
      'Недостаточно доступных EPIC для этой суммы с учётом комиссии.';

  @override
  String get errorInvalidSlate =>
      'Этот текст платежа не подходит для данного шага. Проверьте, что он вставлен целиком.';

  @override
  String get errorInvalidInput => 'Неверные данные.';

  @override
  String get errorTransportFailed => 'Не удалось связаться с получателем.';

  @override
  String get errorTorNotRunning => 'Tor не подключён.';

  @override
  String get errorOnionUnreachable =>
      'Не удалось связаться с кошельком получателя через Tor.';

  @override
  String get errorChainBusy =>
      'Кошелёк ещё занят в другой сети. Подождите немного и повторите попытку или перезапустите приложение.';

  @override
  String get errorWalletBusy =>
      'Кошелёк ещё завершает задачу. Повторите попытку чуть позже.';

  @override
  String get errorPaymentExpired =>
      'Ответ на этот платёж пришёл слишком поздно, поэтому платёж отменён. Ничего не отправлено.';

  @override
  String get errorIo => 'Не удалось прочитать или записать файлы кошелька.';

  @override
  String get errorOther => 'Ошибка кошелька.';

  @override
  String get errorScanFailed => 'Ошибка сканирования.';

  @override
  String get errorUnexpected => 'Непредвиденная ошибка. Повторите попытку.';

  @override
  String get errorHistoryNotOurs =>
      'Это не файл данных кошелька из этого приложения.';

  @override
  String get errorHistoryNewer =>
      'Этот файл данных кошелька создан более новой версией приложения.';

  @override
  String get errorHistoryDamaged => 'Этот файл данных кошелька повреждён.';

  @override
  String get errorHistoryOtherWallet =>
      'Этот файл принадлежит другому кошельку. Открыть его может только кошелёк, восстановленный по той же фразе восстановления.';

  @override
  String get errorHistoryOtherNetwork =>
      'Этот файл данных кошелька из другой сети.';

  @override
  String get autoLockNever => 'Никогда';

  @override
  String get autoLockImmediately => 'Сразу';

  @override
  String autoLockAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Через $minutes минуты',
      many: 'Через $minutes минут',
      few: 'Через $minutes минуты',
      one: 'Через $minutes минуту',
    );
    return '$_temp0';
  }

  @override
  String get scanStarting => 'Запуск сканирования';

  @override
  String scanProgress(int percent) {
    return 'Сканирование блокчейна ($percent %)';
  }

  @override
  String get scanComplete => 'Сканирование завершено';

  @override
  String get scanResuming => 'Возобновление сканирования';

  @override
  String get scanResumedNotice =>
      'Сканирование было приостановлено, пока приложение было в фоне. Оно продолжается с того места, где остановилось.';

  @override
  String get languageSetting => 'Язык';

  @override
  String get languageSystem => 'Системный';

  @override
  String get currencySearchHint => 'Название или код';

  @override
  String get currencyPerEpic => '1 EPIC';

  @override
  String get currencyFavourites => 'Избранное';

  @override
  String get currencyPopular => 'Популярные';

  @override
  String get currencyAll => 'Все валюты';

  @override
  String get currencyCrypto => 'Криптовалюты';

  @override
  String get currencyMetals => 'Драгметаллы';

  @override
  String currencyFavAdd(String name) {
    return 'Добавить $name в избранное';
  }

  @override
  String currencyFavRemove(String name) {
    return 'Убрать $name из избранного';
  }

  @override
  String get currencyNoRateNow => 'Нет курса';

  @override
  String get currencyNoneFound => 'Валюта не найдена';

  @override
  String get currencyNoneFoundHint => 'Ищите по названию или коду.';

  @override
  String get currencyChange => 'Сменить валюту';

  @override
  String get currencyChoose => 'Выбрать валюту';

  @override
  String get currencyFavEdit => 'Изменить';

  @override
  String get currencyFavAddRow => 'Добавить в избранное';

  @override
  String currencyRowLabel(String name, String code, String price) {
    return '$name, $code, 1 EPIC = $price';
  }

  @override
  String get priceTitle => 'Цена EPIC';

  @override
  String get priceOpen => 'Открыть цену EPIC';

  @override
  String priceAsOf(String time) {
    return 'На $time';
  }

  @override
  String priceNotUpdatedSince(String time) {
    return 'Не обновлялась с $time';
  }

  @override
  String priceNoMarketSince(String time) {
    return 'Нет рыночных данных с $time';
  }

  @override
  String priceRateFrom(String code, String date) {
    return 'Курс $code на $date';
  }

  @override
  String get priceLimitedData => 'Мало рыночных данных';

  @override
  String priceLastFrom(String date) {
    return 'Последняя цена: $date';
  }

  @override
  String get priceNoneNow => 'Сейчас нет цены';

  @override
  String priceNoRateTitle(String name) {
    return 'Нет курса для $name';
  }

  @override
  String get priceNoRateText => 'Для этой валюты сейчас нет курса.';

  @override
  String get priceNoneTitle => 'Цены пока нет';

  @override
  String get priceNoneText => 'Цены загрузятся, когда кошелёк будет в сети.';

  @override
  String get priceSeg1d => '1Д';

  @override
  String get priceSeg7d => '7Д';

  @override
  String get priceSeg30d => '30Д';

  @override
  String get priceSeg1y => '1Г';

  @override
  String get priceSegAll => 'Всё';

  @override
  String get priceRange24h => '24 часа';

  @override
  String get priceRange7d => '7 дней';

  @override
  String get priceRange30d => '30 дней';

  @override
  String get priceRange1y => '1 год';

  @override
  String get priceRangeAll => 'Всё время';

  @override
  String priceChangeUp(String pct, String range) {
    return 'Рост на $pct, $range';
  }

  @override
  String priceChangeDown(String pct, String range) {
    return 'Снижение на $pct, $range';
  }

  @override
  String get priceBalanceValue => 'Стоимость баланса';

  @override
  String get priceHigh => 'Максимум';

  @override
  String get priceLow => 'Минимум';

  @override
  String get priceVolume24h => 'Объём за 24 часа';

  @override
  String get priceMarkets => 'Рынки';

  @override
  String get priceChartLoading => 'Загрузка графика';

  @override
  String get priceChartNone => 'График недоступен';

  @override
  String get priceChartFew => 'Мало данных за этот период';

  @override
  String priceChartLabel(String range, String low, String high, String now) {
    return 'График цены, $range. Минимум $low, максимум $high, сейчас $now.';
  }

  @override
  String get priceTryAgain => 'Повторить';

  @override
  String get pricesInfoTitle => 'Цены';

  @override
  String get pricesInfoBody =>
      'BT Labs собирает цены с бирж и центральных банков и подписывает их. Кошелёк проверяет подпись и показывает время цены, которая у него есть. Старая цена остаётся, пока не придёт более новая.\n\nКошелёк загружает один список для всех валют, поэтому сервер не узнаёт выбранную. График запрашивает историю выбранной валюты.';

  @override
  String get currencyShowPricesOff => '«Показывать цены» выключено';

  @override
  String txDetailsWaitingTooLong(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'Платёж ждёт уже $_temp0. Сервер Epicbox удаляет платежи через 7 дней, поэтому этот платёж уже не завершится. Отмените его, чтобы освободить монеты, а затем отправьте снова.';
  }

  @override
  String get txDetailsWaitingEpicbox =>
      'Отправлено через Epicbox. Завершится, когда кошелёк получателя выйдет в сеть; до этого или до отмены сумма остаётся заблокированной.';

  @override
  String get txDetailsUnanswered =>
      'Ответа нет уже сутки. Кошелёк получателя, возможно, не в сети или не принял платёж. Платёж всё ещё завершится, если кошелёк ответит. Отмените его, чтобы освободить монеты.';

  @override
  String get txDetailsWaitingRecipient =>
      'Ожидается файл ответа получателя. Сумма остаётся заблокированной до этого или до отмены.';

  @override
  String get txDetailsWaitingSender =>
      'Ждёт, пока отправитель опубликует платёж.';

  @override
  String get txDetailsSenderPosted =>
      'Отправитель сообщает, что опубликовал этот платёж. Платёж завершится, когда сеть его подтвердит.';

  @override
  String get txDetailsPublished =>
      'Опубликовано в сети. Ожидание первого подтверждения.';

  @override
  String get txDetailsPosting => 'Публикуется в сети. Узел ещё не ответил.';

  @override
  String get txDetailsWaitingConfirmation => 'Ожидается подтверждение сетью.';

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
      other: '$target подтверждения',
      many: '$target подтверждений',
      few: '$target подтверждений',
      one: '$target подтверждения',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes минуты',
      many: '$minutes минут',
      few: '$minutes минуты',
      one: '$minutes минуту',
    );
    return 'В блоке $height. $count из $_temp0; станет окончательным примерно через $_temp1.';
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
      other: '$target подтверждения',
      many: '$target подтверждений',
      few: '$target подтверждений',
      one: '$target подтверждения',
    );
    String _temp1 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours часа',
      many: '$hours часов',
      few: '$hours часа',
      one: '$hours час',
    );
    return 'В блоке $height. $count из $_temp0; станет окончательным примерно через $_temp1.';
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
      other: '$target подтверждения',
      many: '$target подтверждений',
      few: '$target подтверждений',
      one: '$target подтверждения',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'В блоке $height. $count из $_temp0; станет окончательным примерно через $_temp1.';
  }

  @override
  String get txDetailsCompleted => 'Завершено.';

  @override
  String txDetailsCompletedInBlock(String height) {
    return 'Завершено в блоке $height.';
  }

  @override
  String get txDetailsCancelledReleased =>
      'Сеть так и не приняла этот платёж, поэтому его монеты освобождены. Прежде чем отправлять снова, убедитесь, что получатель его не получил.';

  @override
  String get txDetailsCancelledRecovered =>
      'Монеты этого платежа возвращены в этот кошелёк. Платёж уже не завершится.';

  @override
  String get txDetailsRecoverCoins => 'Вернуть монеты';

  @override
  String txDetailsRecoverFee(String fee) {
    return 'Сетевая комиссия: $fee';
  }

  @override
  String get txDetailsRecoverTitle => 'Вернуть монеты?';

  @override
  String get txDetailsRecoverBody =>
      'Монеты этого платежа вернутся в этот кошелёк. Платёж ещё может завершиться раньше. Тогда он будет показан как оплаченный.';

  @override
  String get txDetailsRecoverStarted =>
      'Монеты возвращаются. Платёж будет отменён, когда сеть это подтвердит.';

  @override
  String get txDetailsRecoveryWaiting => 'Монеты возвращаются. Ожидание сети.';

  @override
  String txDetailsRecoveryConfirming(int count, int needed) {
    return 'Возврат монет: $count из $needed подтверждений';
  }

  @override
  String get txDetailsRecoveryFailed =>
      'Монеты не возвращены. Платёж остался прежним.';

  @override
  String get txDetailsCancelledNotOnChain =>
      'Платёж не попал в сеть вовремя и был отменён. Прежде чем отправлять снова, убедитесь, что получатель его не получил.';

  @override
  String get txDetailsCancelledUnanswered =>
      'Монеты вернулись на баланс. Получатель не ответил вовремя.';

  @override
  String get txDetailsCancelledLateAnswer =>
      'Монеты вернулись на баланс. Получатель ответил после истечения срока.';

  @override
  String get txDetailsCancelledRefused =>
      'Монеты вернулись на баланс. Сеть не приняла платёж до истечения срока.';

  @override
  String get txDetailsReorgReopened =>
      'Повторное подтверждение: недавний блок был заменён.';

  @override
  String get txDetailsReorgRecent =>
      'Всё ещё в пути. Сеть заменила недавний блок.';

  @override
  String get txDetailsCancelledReorged =>
      'Не отправлено: сеть заменила недавний блок, и монеты для этого платежа не вернулись. Ваш баланс исправлен.';

  @override
  String get txDetailsDelivery => 'Доставка';

  @override
  String get txDeliveryWaiting => 'Ожидает отправки';

  @override
  String get txDeliveryUncertain => 'Отправлено, но могло не дойти';

  @override
  String get txDetailsNodeReply => 'Ответ узла';

  @override
  String txDetailsNodeAnswer(String answer, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count попытки',
      many: '$count попыток',
      few: '$count попытки',
      one: '$count попытка',
    );
    return '$answer · $_temp0';
  }

  @override
  String get txDetailsNodeText => 'Сообщение узла';

  @override
  String get txNodeAccepted => 'Принято';

  @override
  String get txNodeRefused => 'Отклонено';

  @override
  String get txNodeUnreachable => 'Узел недоступен';

  @override
  String get txNodeOnChain => 'Уже в блоке';

  @override
  String get txNodeSpentInputs => 'Монеты уже потрачены';

  @override
  String get txStatusNodeBusy => 'Узел занят, повтор';

  @override
  String get txDetailsNodeBusy =>
      'Узел занят и ещё не принял этот платёж. Кошелёк сам опубликует его снова.';

  @override
  String get txNodeChainUnread => 'Узел не смог прочитать свой блокчейн';

  @override
  String get txDetailsNextTry => 'Следующая попытка в блоке';

  @override
  String get txDetailsCancelledUndelivered =>
      'Монеты вернулись на баланс. Платёж не удалось доставить.';

  @override
  String get txDetailsCancelledIncoming =>
      'Отменено. Если отправитель опубликует платёж позже, он всё равно поступит.';

  @override
  String get txStatusReceiverDeclined => 'Отклонён получателем';

  @override
  String get txDetailsReceiverDeclined =>
      'Получатель отклонил этот платёж. Он отменён; баланс не изменился.';

  @override
  String txDetailsReceiverNote(String note) {
    return 'Заметка получателя: «$note»';
  }

  @override
  String get invoiceOrderIdLabel => 'Номер заказа / ID платежа';

  @override
  String get txStatusSenderCancelled => 'Отменён отправителем';

  @override
  String get txDetailsSenderCancelledWaiting =>
      'Отправитель отменил этот платёж. Кошелёк уберёт его здесь после проверки сети.';

  @override
  String get txDetailsSenderCancelled =>
      'Отправитель отменил этот платёж. Если он был опубликован раньше, он всё равно поступит.';

  @override
  String get txDetailsFromBackup =>
      'Импортирован из файла данных кошелька, где он не был завершён. Собственной записи о нём в этом кошельке нет, поэтому неизвестно, завершился ли он. Ничего не заблокировано.';

  @override
  String txDetailsCancelsAtBlock(String height) {
    return 'Если платёж не будет принят к блоку $height, он отменится и монеты вернутся на баланс.';
  }

  @override
  String txDetailsCancelsAtBlockInMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes минуты',
      many: '$minutes минут',
      few: '$minutes минуты',
      one: '$minutes минуту',
    );
    return 'Если платёж не будет принят примерно за $_temp0, он отменится и монеты вернутся на баланс.';
  }

  @override
  String txDetailsCancelsAtBlockInHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours часа',
      many: '$hours часов',
      few: '$hours часа',
      one: '$hours час',
    );
    return 'Если платёж не будет принят примерно за $_temp0, он отменится и монеты вернутся на баланс.';
  }

  @override
  String txDetailsCancelsAtBlockInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'Если платёж не будет принят примерно за $_temp0, он отменится и монеты вернутся на баланс.';
  }

  @override
  String txDetailsExpiredAtBlock(String height) {
    return 'Срок истёк на блоке $height. Кошелёк отменит платёж при следующем обновлении.';
  }

  @override
  String get txDetailsLoading => 'Загрузка';

  @override
  String get txDetailsGone => 'Этого платежа больше нет в кошельке.';

  @override
  String get txDetailsWorking => 'Выполняется';

  @override
  String get txDetailsAmountHidden => 'Сумма скрыта';

  @override
  String get txWaitNoNewBlock => 'Ожидание следующего блока.';

  @override
  String get txWaitNotInBlock =>
      'Пока не в блоке. Платёж, возможно, ещё на пути в сеть.';

  @override
  String get txDetailsStuckBody =>
      'Сеть не приняла этот платёж. Опубликуйте его снова; дважды он пройти не может.';

  @override
  String get txDetailsBroadcastAgain => 'Опубликовать снова';

  @override
  String get txDetailsBroadcastAgainDone => 'Опубликовано снова.';

  @override
  String get txDetailsCancelPayment => 'Отменить платёж';

  @override
  String get txDetailsCancelTitle => 'Отменить этот платёж?';

  @override
  String get txDetailsCancelReceiveBody =>
      'Пока ничего не пришло. Отправителю будет сообщено. Если отправитель всё же отправит платёж, тот поступит и будет показан как полученный.';

  @override
  String get txDetailsCancelSendBody =>
      'Пока ничего не оплачено: отмена бесплатна и надёжна.';

  @override
  String get txDetailsCancelKeep => 'Оставить';

  @override
  String get txDetailsPaymentCancelled => 'Платёж отменён';

  @override
  String get txDetailsDate => 'Дата';

  @override
  String get txDetailsCreated => 'Создан';

  @override
  String get txDetailsSentTo => 'Получатель';

  @override
  String get txDetailsReceivedFrom => 'Отправитель';

  @override
  String get txDetailsCopyAddress => 'Копировать адрес';

  @override
  String get txDetailsAddToContacts => 'Добавить в контакты';

  @override
  String get txDetailsSendAgain => 'Отправить снова';

  @override
  String get txDetailsFee => 'Комиссия';

  @override
  String get txDetailsNoteLabel => 'Личная заметка';

  @override
  String get txDetailsPrivateNoteLabel => 'Личная заметка';

  @override
  String get txDetailsMessageFromSender => 'Сообщение';

  @override
  String get txDetailsMessageFromRecipient => 'Сообщение получателя';

  @override
  String get txDetailsYourMessage => 'Сообщение';

  @override
  String get txDetailsMessageHintToRecipient => 'Отправлено получателю';

  @override
  String get txDetailsMessageHintFromSender => 'От отправителя';

  @override
  String get txDetailsMessageHintFromRecipient => 'От получателя';

  @override
  String get txDetailsMessageHintToSender => 'Отправлено плательщику';

  @override
  String get txDetailsNoteDialogTitle => 'Личная заметка';

  @override
  String get txDetailsNoteHelper =>
      'Хранится только в этом приложении и в экспортированных данных кошелька.';

  @override
  String get txDetailsNoteSaved => 'Заметка сохранена';

  @override
  String get txDetailsNoteRemoved => 'Заметка удалена';

  @override
  String get txDetailsExplorerLink => 'Копировать ссылку обозревателя';

  @override
  String get txDetailsExplorerOpen => 'Открыть в обозревателе';

  @override
  String get txDetailsTechnical => 'Технические сведения';

  @override
  String get txDetailsBlockHeight => 'Высота блока';

  @override
  String get txDetailsSlateId => 'ID слейта';

  @override
  String get txDetailsSlateIdCopy => 'Копировать ID слейта';

  @override
  String get txDetailsKernel => 'Ядро';

  @override
  String get txDetailsKernelCopy => 'Копировать ядро';

  @override
  String get txDetailsOutputCommitment => 'Коммитмент выхода';

  @override
  String get txDetailsOutputCommitmentCopy => 'Копировать коммитмент выхода';

  @override
  String txDetailsOutputCommitmentNumbered(int number) {
    return 'Коммитмент выхода $number';
  }

  @override
  String txDetailsOutputCommitmentNumberedCopy(int number) {
    return 'Копировать коммитмент выхода $number';
  }

  @override
  String get txDetailsExpiryHeight => 'Высота истечения';

  @override
  String get txDetailsLocalId => 'Локальный ID';

  @override
  String get txDetailsSourceRestored =>
      'Найдено в блокчейне. Отправителя и комиссии в блокчейне нет; импортируйте данные кошелька, чтобы добавить их.';

  @override
  String get txDetailsSourceImported =>
      'Импортировано из файла данных кошелька. Статус в блокчейне не проверялся.';

  @override
  String get historyTitle => 'Активность';

  @override
  String get historyLoading => 'Загрузка платежей';

  @override
  String get historyClearSearch => 'Очистить поиск';

  @override
  String get historyFilterAll => 'Все';

  @override
  String get historyFilterSent => 'Отправленные';

  @override
  String get historyFilterReceived => 'Полученные';

  @override
  String get historyFilterPending => 'Ожидающие';

  @override
  String get historyFilterCancelled => 'Отменённые';

  @override
  String get historySectionPending => 'В ожидании';

  @override
  String get historyEmpty =>
      'Пока пусто. Здесь появятся отправленные и полученные платежи.';

  @override
  String get paneActivityEmpty => 'Выберите платёж';

  @override
  String get paneContactsEmpty => 'Выберите контакт';

  @override
  String get paneSettingsEmpty => 'Выберите раздел';

  @override
  String get historyNoSent => 'Нет отправленных платежей.';

  @override
  String get historyNoReceived => 'Нет полученных платежей.';

  @override
  String get historyNoPending => 'Нет ожидающих платежей.';

  @override
  String get historyNoCancelled => 'Нет отменённых платежей.';

  @override
  String historyNoMatch(String query) {
    return 'По запросу «$query» ничего не найдено.';
  }

  @override
  String get historyBackupSaveDialogTitle => 'Сохранить данные кошелька';

  @override
  String get importWarnTitle => 'Перед импортом';

  @override
  String get importWarnEarly => 'Это ранняя версия нового приложения.';

  @override
  String get importWarnReads =>
      'Импорт только читает старые кошельки и файлы; он никогда не удаляет и не изменяет их.';

  @override
  String get importWarnBackup =>
      'Прежде чем продолжить, убедитесь, что есть резервная копия каждого кошелька: фраза восстановления и файлы кошелька, если они хранятся.';

  @override
  String get importWarnRiskPlain =>
      'Импорт выполняется на ваш риск. Ответственность за потери не принимается.';

  @override
  String get importWarnAck => 'У каждого кошелька есть резервная копия';

  @override
  String get historyBackupOpenDialogTitle => 'Открыть файл данных кошелька';

  @override
  String get historyBackupFileTooLarge =>
      'Этот файл слишком большой для файла данных кошелька.';

  @override
  String get historyBackupShare => 'Поделиться';

  @override
  String get historyBackupShareSubtitle =>
      'Копия в другом месте, например в облаке или на другом устройстве.';

  @override
  String get historyBackupSaveToDevice => 'Сохранить на устройстве';

  @override
  String get historyBackupSaveToDeviceSubtitle =>
      'Сохраните копию и вне этого устройства.';

  @override
  String historyBackupSaved(String fileName) {
    return 'Сохранено: $fileName';
  }

  @override
  String get historyBackupExportTitle => 'Экспорт данных кошелька';

  @override
  String get historyBackupCsvTitle => 'Экспорт в CSV';

  @override
  String get historyBackupCsvWarning =>
      'Не зашифрован: любой, у кого есть файл, увидит суммы, даты, адреса и заметки. Импортировать его нельзя; для резервной копии используйте «Экспорт данных кошелька».';

  @override
  String get historyBackupCsvConfirm => 'Экспортировать в CSV';

  @override
  String get historyBackupImportedTitle => 'Данные кошелька импортированы';

  @override
  String historyBackupImportFailed(String reason) {
    return 'Данные кошелька не импортированы. $reason';
  }

  @override
  String get historyBackupImportNothingNew => 'В файле нет ничего нового.';

  @override
  String get shellTitle => 'BT Wallet';

  @override
  String get homeSendButton => 'Отправить';

  @override
  String get shellWalletTab => 'Кошелёк';

  @override
  String get homeReceiveButton => 'Получить';

  @override
  String get homeBackedUpNotice => 'Фраза восстановления сохранена';

  @override
  String get homeNoticeView => 'Открыть';

  @override
  String get homeNoticeReceived => 'Платёж в пути.';

  @override
  String homeNoticeReceivedFrom(String who) {
    return 'Платёж в пути, отправитель: $who.';
  }

  @override
  String homeNoticeReceivedAmount(String amount) {
    return '$amount в пути.';
  }

  @override
  String homeNoticeReceivedAmountFrom(String amount, String who) {
    return '$amount в пути, отправитель: $who.';
  }

  @override
  String get homeNoticeSenderPosted =>
      'Отправитель сообщил о публикации платежа.';

  @override
  String homeNoticeSenderPostedAmount(String amount) {
    return 'Отправитель сообщил о публикации: $amount.';
  }

  @override
  String get homeNoticeFinished => 'Платёж завершён. Подтверждается.';

  @override
  String homeNoticeFinishedTo(String who) {
    return 'Платёж получателю $who завершён. Подтверждается.';
  }

  @override
  String get homeNoticeDelayed => 'Нет связи с узлом. Платёж ждёт.';

  @override
  String get homeNoticePaymentFailed => 'Платёж не удался.';

  @override
  String get torAddressChangedTitle => 'Адрес Tor изменился';

  @override
  String homeHistoryNotBackedUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count платежа не входят в экспортированные данные кошелька.',
      many: '$count платежей не входят в экспортированные данные кошелька.',
      few: '$count платежа не входят в экспортированные данные кошелька.',
      one: '$count платёж не входит в экспортированные данные кошелька.',
    );
    return '$_temp0';
  }

  @override
  String homeHistoryChangedSinceBackup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count платежа добавлены или изменены после последнего экспорта данных кошелька.',
      many:
          '$count платежей добавлены или изменены после последнего экспорта данных кошелька.',
      few:
          '$count платежа добавлены или изменены после последнего экспорта данных кошелька.',
      one:
          '$count платёж добавлен или изменён после последнего экспорта данных кошелька.',
    );
    return '$_temp0';
  }

  @override
  String get homeHistoryReminderNotNow => 'Не сейчас';

  @override
  String get homeHistoryExportButton => 'Экспорт данных кошелька';

  @override
  String get balanceHelpLabel => 'Что означают эти балансы';

  @override
  String get homeBalanceSpendableNow => 'Доступно сейчас';

  @override
  String get balanceWalletHelp =>
      'Доступно сейчас, плюс платежи и сдача, которые ещё подтверждаются, и деньги, отложенные для платежей связанного устройства.';

  @override
  String get balanceSpendableNowHelp =>
      'Столько можно отправить сейчас. Остальное станет доступно после подтверждения.';

  @override
  String get balanceTotal => 'Всего';

  @override
  String balanceHelpRow(String label, String amount) {
    return '$label: $amount';
  }

  @override
  String get balanceTotalHelp => 'Всё в этом кошельке, доступное и нет.';

  @override
  String get homeBalanceHiddenLabel => 'Баланс скрыт';

  @override
  String balanceExactTip(String amount) {
    return 'Точная сумма: $amount';
  }

  @override
  String get homeShowBalances => 'Показать суммы';

  @override
  String get homeHideBalances => 'Скрыть суммы';

  @override
  String get homeBalanceConfirming => 'Подтверждается';

  @override
  String get balanceConfirmingHelp =>
      'В блокчейне, ждёт нужного числа подтверждений.';

  @override
  String get homeBalanceNotOnChain => 'Ещё не в блокчейне';

  @override
  String get balanceNotOnChainHelp =>
      'Входящие платежи, которые отправитель ещё не завершил или которые ещё не попали в блок, плюс сдача с отправленных платежей. Учитываются только после попадания в блокчейн: предложенный платёж может так и не прийти.';

  @override
  String get homeBalanceLocked => 'Заблокировано текущим платежом';

  @override
  String get balanceLockedHelp =>
      'Зарезервировано для начатого платежа; сдача вернётся после его завершения.';

  @override
  String get homeBalanceImmature => 'Награды за майнинг';

  @override
  String get balanceImmatureHelp =>
      'Награды за майнинг ждут определённое число блоков, прежде чем их можно потратить.';

  @override
  String get balanceLineAllConfirmed => 'Всё подтверждено';

  @override
  String get homeSyncSyncing => 'Синхронизация…';

  @override
  String homeSyncSyncingPercent(int percent) {
    return 'Синхронизация… $percent %';
  }

  @override
  String get homeSyncNodeUnreachable =>
      'Узел недоступен. Баланс может быть устаревшим.';

  @override
  String get homeSyncNotValidated =>
      'Не проверено узлом. Баланс может быть устаревшим.';

  @override
  String get syncPaymentsSkipped =>
      'Некоторые платежи не удалось проверить. Кошелёк попробует снова.';

  @override
  String get homeSyncUpToDate => 'Актуально.';

  @override
  String get homeSyncContactingNode => 'Подключение к узлу…';

  @override
  String get statusNodeOnline => 'Узел в сети';

  @override
  String get statusNodeSyncing => 'Синхронизация узла';

  @override
  String statusNodeSyncingPercent(int percent) {
    return 'Синхронизация узла $percent %';
  }

  @override
  String percentValue(String percent) {
    return '$percent %';
  }

  @override
  String get statusNodeConnecting => 'Подключение к узлу';

  @override
  String get statusNodeOffline => 'Узел не в сети';

  @override
  String get statusEpicboxOnline => 'Epicbox подключён';

  @override
  String get relayNameEpicmail => 'Epicmail';

  @override
  String get statusEpicboxConnecting => 'Подключение к Epicbox';

  @override
  String get statusEpicboxOffline => 'Epicbox не подключён';

  @override
  String get statusEpicboxBlocked => 'Epicbox заблокирован';

  @override
  String epicboxBlockedBody(String host) {
    return 'Эта сеть блокирует $host.';
  }

  @override
  String epicboxDownBody(String host) {
    return '$host не отвечает. Кошелёк продолжает попытки.';
  }

  @override
  String get netStatusBlocked => 'Заблокирован';

  @override
  String statusNodeHost(Object host) {
    return 'Узел: $host';
  }

  @override
  String statusNodeVersion(Object version) {
    return 'Версия узла $version';
  }

  @override
  String statusRelay(Object relay) {
    return 'Сервер: $relay';
  }

  @override
  String get homeEpicboxConnecting => 'Подключение к Epicbox…';

  @override
  String homeSyncedAtBlock(String height) {
    return 'Синхронизировано на блоке $height';
  }

  @override
  String contactsStaleOpened(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Последнее открытие $days дня назад. Проверка сопряжённых контактов.',
      many:
          'Последнее открытие $days дней назад. Проверка сопряжённых контактов.',
      few:
          'Последнее открытие $days дня назад. Проверка сопряжённых контактов.',
      one:
          'Последнее открытие $days день назад. Проверка сопряжённых контактов.',
    );
    return '$_temp0';
  }

  @override
  String get invoicesTitle => 'Счета';

  @override
  String invoicesEntryTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Счета, $count ждут',
      many: 'Счета, $count ждут',
      few: 'Счета, $count ждут',
      one: 'Счета, $count ждёт',
      zero: 'Счета',
    );
    return '$_temp0';
  }

  @override
  String get invoicesChecking => 'Проверка счетов';

  @override
  String get invoicesEmpty =>
      'Ожидающих счетов нет. Когда сопряжённый контакт, которому это разрешено, запросит оплату, счёт появится здесь; ничего не будет оплачено, пока вы его не одобрите.';

  @override
  String get invoiceUnknownRequester => 'Неизвестный отправитель запроса';

  @override
  String invoiceTimeLeftHours(int hours, int minutes) {
    return 'Осталось $hours ч $minutes мин';
  }

  @override
  String invoiceTimeLeftMinutes(int minutes) {
    return 'Осталось $minutes мин';
  }

  @override
  String get invoiceTimeLeftUnderMinute => 'Осталось меньше минуты';

  @override
  String get invoiceExpired => 'Срок этого счёта истёк. Ничего не оплачено.';

  @override
  String get invoiceGone => 'Этот счёт уже закрыт. Ничего не оплачено.';

  @override
  String invoiceReviewAsks(String service) {
    return 'Сервис $service просит оплатить';
  }

  @override
  String get invoiceApprove => 'Одобрить и оплатить';

  @override
  String get invoiceDecline => 'Отклонить';

  @override
  String get invoiceDeclineTitle => 'Отклонить этот счёт?';

  @override
  String invoiceDeclineBody(String service) {
    return 'Сервис $service узнает, что вы отклонили счёт. Ничего не будет оплачено.';
  }

  @override
  String get invoiceDeclineKeep => 'Оставить';

  @override
  String get invoiceDeclinedNotice => 'Счёт отклонён.';

  @override
  String invoicePaidNotice(String service) {
    return 'Оплачено. Сервис $service завершает платёж.';
  }

  @override
  String invoiceReplyFailedTitle(String service) {
    return 'Платёж ещё не дошёл до сервиса $service';
  }

  @override
  String get invoiceReplyFailedBody =>
      'Он подписан и сохранён на этом устройстве. «Повторить» отправит его снова, без повторного одобрения.';

  @override
  String get invoiceReplyFailedNotice =>
      'Платёж не дошёл до сервиса. Нажмите «Повторить», чтобы отправить его снова.';

  @override
  String get invoiceRetry => 'Повторить';

  @override
  String get invoiceDetailsSection => 'Счёт';

  @override
  String get invoiceDetailsService => 'Выставил';

  @override
  String invoiceDetailsReplied(String service) {
    return 'Ожидание, пока сервис $service опубликует платёж.';
  }

  @override
  String invoiceDetailsResendHelp(String service) {
    return 'Если сервис $service его не опубликовал, отправьте платёж ещё раз: ничего не будет подписано дважды.';
  }

  @override
  String invoiceDetailsPosted(String service) {
    return 'Сервис $service сообщает, что опубликовал платёж. Он завершится, когда сеть его подтвердит.';
  }

  @override
  String invoiceDetailsOnNetwork(String service) {
    return 'Платёж сервису $service в сети. Он завершится, когда попадёт в блок.';
  }

  @override
  String invoiceDetailsPostedStalled(String service) {
    return 'Сервис $service сообщает, что опубликовал платёж, но в сети его пока нет.';
  }

  @override
  String invoiceDetailsConfirmed(String service) {
    return 'Оплачено. Сеть подтвердила платёж сервису $service.';
  }

  @override
  String invoiceDetailsReplyFailed(String service) {
    return 'Сервис $service ещё не получил платёж. «Повторить» отправит его снова, без повторного одобрения.';
  }

  @override
  String invoiceDetailsWithdrawn(String service) {
    return 'Сервис $service отозвал этот счёт после оплаты.';
  }

  @override
  String get invoiceNoticeReceived => 'Счёт ждёт одобрения.';

  @override
  String get invoiceNoticeWithdrawnPaid =>
      'Сервис отозвал уже оплаченный счёт.';

  @override
  String get invoiceNoticeWithdrawn => 'Сервис отозвал счёт до вашего ответа.';

  @override
  String get invoiceNoticeExpired => 'Срок счёта истёк до вашего ответа.';

  @override
  String get requestMessageLabel => 'Номер заказа / ID платежа (необязательно)';

  @override
  String get requestMessageHelper => 'Плательщик увидит его вместе со счётом.';

  @override
  String get invoicesToPaySection => 'К оплате';

  @override
  String get issuedPaid => 'Оплачен';

  @override
  String get issuedDeclined => 'Отклонён';

  @override
  String get issuedWithdrawn => 'Отозван';

  @override
  String get issuedExpired => 'Истёк';

  @override
  String get issuedWithdraw => 'Отозвать';

  @override
  String get issuedWithdrawTitle => 'Отозвать этот счёт?';

  @override
  String issuedWithdrawBody(String payer) {
    return '$payer больше не сможет его оплатить. Ничего не оплачено, монеты не перемещаются. Это нельзя отменить.';
  }

  @override
  String get issuedWithdrawKeep => 'Оставить';

  @override
  String get issuedDetailsSection => 'Счёт';

  @override
  String get issuedDetailsPayer => 'Запрошено у';

  @override
  String get issuedDetailsWaiting =>
      'Ожидание плательщика. Этот кошелёк завершит платёж, когда он придёт.';

  @override
  String get issuedDetailsPaid =>
      'Оплачен. Этот кошелёк завершил платёж; сеть его ещё не подтвердила.';

  @override
  String get issuedDetailsDeclined =>
      'Плательщик отклонил этот счёт, поэтому он отозван. Ничего не оплачено.';

  @override
  String get issuedDetailsWithdrawn =>
      'Вы отозвали этот счёт. Ничего не оплачено.';

  @override
  String get issuedDetailsExpired =>
      'Срок этого счёта истёк до оплаты. Ничего не оплачено.';

  @override
  String get issuerNoticePaid => 'Отправленный вами счёт оплачен.';

  @override
  String get issuerNoticeDeclined => 'Отправленный вами счёт отклонён.';

  @override
  String get issuerNoticeWithdrawn =>
      'Счёт отозван. Его больше нельзя оплатить.';

  @override
  String get issuerNoticeExpired =>
      'Срок отправленного вами счёта истёк без оплаты.';

  @override
  String get txStatusWaitingPayer => 'Ждёт плательщика';

  @override
  String get txStepRequested => 'Запрошено';

  @override
  String get txStepPaid => 'Оплачено';

  @override
  String get txDetailsWaitingPayer =>
      'Вы запросили этот платёж. Пока ничего не поступило: платёж придёт, когда плательщик оплатит счёт.';

  @override
  String get txDetailsRequestEnded =>
      'Этот счёт закрыт без оплаты. Ничего не поступило.';

  @override
  String get txDetailsRequestedFrom => 'Запрошено у';

  @override
  String get txPaymentRequest => 'Запрошенный платёж';

  @override
  String txSpokenRequesting(String amount) {
    return 'Запрошено: $amount';
  }

  @override
  String txSpokenRequestingFrom(String amount, String who) {
    return 'Запрошено: $amount, плательщик: $who';
  }

  @override
  String receiveEpicboxConnected(String server) {
    return 'Подключено · $server';
  }

  @override
  String get receiveQrLabel => 'QR-код адреса этого кошелька';

  @override
  String get receiveAddressLabel => 'Старый адрес Epicbox';

  @override
  String get receiveEpic1Label => 'Адрес epic1';

  @override
  String get receiveEpic1QrLabel => 'QR-код адреса epic1';

  @override
  String get receiveShareCardHeadline => 'Заплатите мне в Epic Cash';

  @override
  String get receiveFileTitle => 'Получить по файлу платежа';

  @override
  String get receivePasteEmpty =>
      'Сначала скопируйте текст платежа, затем нажмите «Вставить».';

  @override
  String get updateChecking => 'Проверка обновлений…';

  @override
  String get updateUpToDate => 'Установлена последняя версия.';

  @override
  String get updateNoInformation => 'Нет сведений об обновлениях.';

  @override
  String updateAvailable(String version) {
    return 'Доступна версия $version.';
  }

  @override
  String updateDownloading(String version, int percent) {
    return 'Загрузка версии $version… $percent %';
  }

  @override
  String updateInstalling(String version) {
    return 'Установка версии $version…';
  }

  @override
  String get updateFailed => 'Обновление не удалось.';

  @override
  String get updateInstallButton => 'Обновить';

  @override
  String get updateTryAgain => 'Повторить';

  @override
  String get updateDownloadProgressLabel => 'Ход загрузки';

  @override
  String get updateAllowInstalls =>
      'Разрешите установку из BT Wallet, затем вернитесь.';

  @override
  String get updateInstallCancelled =>
      'Обновление не установлено. Можно попробовать снова.';

  @override
  String updateNotInstalled(String detail) {
    return 'Обновление не установлено: $detail';
  }

  @override
  String updateCannotInstall(String detail) {
    return 'Не удаётся установить обновление: $detail.';
  }

  @override
  String get updateCannotInstallUnknown =>
      'Не удаётся установить обновление: неизвестная ошибка.';

  @override
  String get updateNeedsReinstall =>
      'Это обновление подписано новым ключом, поэтому не может установиться поверх этой версии. Удаление приложения удалит этот кошелёк с устройства, поэтому сначала запишите фразу восстановления. Затем удалите это приложение и установите новую версию.';

  @override
  String get updateManifestOtherApp =>
      'Сведения об обновлении относятся к другому приложению.';

  @override
  String updateDownloadHttpFailed(int status) {
    return 'Ошибка загрузки (HTTP $status).';
  }

  @override
  String get updateDownloadTooLarge =>
      'Загруженный файл больше заявленного размера.';

  @override
  String get updateDownloadDamaged =>
      'Загруженный файл повреждён (контрольная сумма не совпадает).';

  @override
  String get updateDownloadInterrupted => 'Загрузка прервана.';

  @override
  String get updateNoTorDownload =>
      'Обновление пока нельзя скачать через Tor. Отключите Tor, чтобы скачать его, или возьмите его со страницы загрузки.';

  @override
  String get updateServerUnreachable =>
      'Не удаётся связаться с сервером обновлений.';

  @override
  String updateServerHttpStatus(int status) {
    return 'Сервер обновлений ответил: HTTP $status.';
  }

  @override
  String get updateServerTimeout => 'Сервер обновлений не ответил вовремя.';

  @override
  String get updateConnectionFailed =>
      'Не удалось подключиться к серверу обновлений.';

  @override
  String get updateCheckFailed => 'Не удалось проверить обновления.';

  @override
  String get setupNetworkSettingsTooltip => 'Узел и Epicbox';

  @override
  String get setupNetworkHeading => 'Сеть';

  @override
  String get setupWalletPerNetwork =>
      'У каждой сети свой кошелёк. Для сети без кошелька будет создан новый.';

  @override
  String get restorePhraseLabel => 'Фраза восстановления';

  @override
  String get restorePhraseHelper =>
      'Все слова (12, 15, 18, 21 или 24) через пробел.';

  @override
  String get restoreStartByMonth => 'Месяц';

  @override
  String get restoreStartByHeight => 'Высота блока';

  @override
  String get restoreStartHeightLabel => 'Начальная высота (необязательно)';

  @override
  String get restoreStartHeightHelper =>
      'Сканировать с этого блока. Оставьте пустым, чтобы просканировать весь блокчейн.';

  @override
  String get restoreBackToPhrase => 'Вернуться к фразе';

  @override
  String get restoreDatePickerTitle => 'Когда вы создали кошелёк?';

  @override
  String get restorePickMonth => 'Выберите месяц создания кошелька';

  @override
  String get restorePickMonthShort => 'Выбрать месяц';

  @override
  String restoreMonthStart(String height) {
    return 'Сканирование начнётся с блока $height.';
  }

  @override
  String get restoreMonthRecent =>
      'Недавний месяц: более ранние монеты могут не найтись.';

  @override
  String get restoreMonthEarlierYear => 'Предыдущий год';

  @override
  String get restoreMonthLaterYear => 'Следующий год';

  @override
  String get restoreOpenWallet => 'Открыть кошелёк';

  @override
  String get restoreUnfinishedTitle => 'Восстановление не завершено';

  @override
  String get restoreUnfinishedRunning =>
      'Поиск монет этого кошелька. Получение и отправка станут доступны после завершения.';

  @override
  String get restoreUnfinishedOffline =>
      'Сканирование продолжится, когда «Офлайн» будет выключен.';

  @override
  String get restoreUnfinishedFailed =>
      'Сканирование остановилось и будет повторено автоматически. Получение и отправка недоступны, пока оно не завершится.';

  @override
  String get errorRestoreScanRequired =>
      'Восстановление не завершено. Получение и отправка станут доступны, когда закончится сканирование, показанное на главном экране.';

  @override
  String get restoreScanStop => 'Остановить';

  @override
  String get restoreScanStopped =>
      'Остановлено. Получение и отправка станут доступны только после завершения этого сканирования; оно продолжится с главного экрана.';

  @override
  String get restoreScanUnfinished =>
      'Сканирование прервалось, не дойдя до конца. Получение и отправка станут доступны только после его завершения: повторите здесь или откройте кошелёк, и оно продолжится с главного экрана.';

  @override
  String get restoreFinishOnHome =>
      'Монеты после выбранного начала найдены. Сканирование с блока 0 завершает восстановление на главном экране; получение и отправка станут доступны после его окончания.';

  @override
  String get unlockDatabaseRebuilt =>
      'Создана новая база данных кошелька; повреждённая сохранена. «Сверка баланса» возвращает монеты; сведения о платежах, заметки и метки вернутся только из файла данных кошелька.';

  @override
  String get dbDamagedWhat =>
      'Базу данных кошелька не удалось прочитать. Она сохранена отдельно.';

  @override
  String get dbDamagedStartOverText =>
      '«Начать заново» создаёт для этого кошелька новую пустую базу данных и заново сверяет баланс, начиная с первого блока. Монеты возвращаются из блокчейна.';

  @override
  String get dbDamagedNotInNew =>
      'Истории платежей, заметок, меток, контактов и незавершённых платежей в новой базе данных нет. Старый файл сохранён. Детали платежей, заметки и метки вернутся только из файла данных кошелька.';

  @override
  String get dbDamagedStartOver => 'Начать заново';

  @override
  String get errorDatabaseDamaged => 'База данных кошелька повреждена.';

  @override
  String get restoreRebuiltImportText =>
      'Файл данных кошелька возвращает историю платежей, контакты, счета и настройки.';

  @override
  String get restoreReplaceLead =>
      'Фраза восстанавливает кошелёк вместо кошелька на этом устройстве. Ничего не меняется, пока фраза не проверена и замена не подтверждена.';

  @override
  String get restoreReplacePinReason =>
      'Введите PIN-код, чтобы заменить этот кошелёк. У восстановленного кошелька останется тот же PIN-код.';

  @override
  String restorePhraseUnknownWord(int position) {
    return 'Слово $position отсутствует в списке слов.';
  }

  @override
  String restorePhraseUnknownWords(String positions) {
    return 'Слова $positions отсутствуют в списке слов.';
  }

  @override
  String restorePhraseWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'В этой фразе $count слова. Во фразе восстановления 12, 15, 18, 21 или 24 слова.',
      many:
          'В этой фразе $count слов. Во фразе восстановления 12, 15, 18, 21 или 24 слова.',
      few:
          'В этой фразе $count слова. Во фразе восстановления 12, 15, 18, 21 или 24 слова.',
      one:
          'В этой фразе $count слово. Во фразе восстановления 12, 15, 18, 21 или 24 слова.',
    );
    return '$_temp0';
  }

  @override
  String get restorePhraseChecksum =>
      'Все слова есть в списке, но фраза не сходится. Одно слово неверно или стоит не на своём месте.';

  @override
  String deleteFailedNotice(String error) {
    return 'Кошелёк не удалён. $error Разблокируйте его и повторите попытку в настройках.';
  }

  @override
  String get restoreDoneIconLabel => 'Готово';

  @override
  String get restoreDoneTitle => 'Кошелёк восстановлен';

  @override
  String get restoreImportButton => 'Импортировать данные кошелька';

  @override
  String get restoreImportNotNow => 'Не сейчас';

  @override
  String get restoreImportLater =>
      'Импортировать файл можно позже в настройках.';

  @override
  String get restoreScanProgressLabel => 'Ход сканирования';

  @override
  String get firstRunTitle => 'Добро пожаловать';

  @override
  String get firstRunCreate => 'Создать новый кошелёк';

  @override
  String get firstRunRestore => 'Восстановить по фразе';

  @override
  String get settingsRestoreReplaces =>
      'Этот кошелёк будет удалён, и его место займёт кошелёк введённой фразы, с тем же PIN-кодом.';

  @override
  String get firstRunSecuring => 'Защита кошелька…';

  @override
  String get workStoppingRecheck => 'Остановка сверки…';

  @override
  String get workTellingDevices => 'Уведомление связанных устройств…';

  @override
  String get workRemovingFiles => 'Удаление файлов кошелька…';

  @override
  String get workClearingKeys => 'Удаление ключей…';

  @override
  String get workChecking => 'Проверка…';

  @override
  String get workOpening => 'Открытие кошелька…';

  @override
  String get workCreating => 'Создание кошелька…';

  @override
  String get workRestoring => 'Восстановление кошелька…';

  @override
  String get workStarting => 'Запуск…';

  @override
  String get firstRunTryAgain => 'Повторить';

  @override
  String get firstRunBiometricsNotSetUp =>
      'Биометрическая разблокировка не настроена. Её можно включить в настройках.';

  @override
  String get backupTitle => 'Фраза восстановления';

  @override
  String get backupPinReason =>
      'Введите PIN-код, чтобы показать фразу восстановления.';

  @override
  String get backupCopyWarning =>
      'Эти слова открывают ваш кошелёк. Храните их при себе.';

  @override
  String get backupConsentTitle => 'Прежде чем увидеть фразу';

  @override
  String get backupConsentWhat =>
      'На следующем экране показаны слова, которые восстанавливают этот кошелёк.';

  @override
  String get backupConsentReady => 'Приготовьте бумагу и ручку.';

  @override
  String get backupCopyAgree => 'Фраза останется в тайне';

  @override
  String get backupShowPhrase => 'Показать фразу восстановления';

  @override
  String backupWriteDown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Запишите эти $count слова на бумаге по порядку.',
      many: 'Запишите эти $count слов на бумаге по порядку.',
      few: 'Запишите эти $count слова на бумаге по порядку.',
      one: 'Запишите это $count слово на бумаге по порядку.',
    );
    return '$_temp0';
  }

  @override
  String backupWordSpoken(int number, String word) {
    return 'Слово $number: $word';
  }

  @override
  String get backupCopyTitle => 'Скопировать фразу восстановления?';

  @override
  String get backupCopyBody =>
      'Эти слова открывают ваш кошелёк. Храните копию в личном месте.';

  @override
  String get backupCopied =>
      'Скопировано. Буфер обмена будет очищен через 60 секунд.';

  @override
  String get backupNotCopied => 'Не скопировано. Буфер обмена не принял текст.';

  @override
  String get unlockTitle => 'Разблокировать кошелёк';

  @override
  String get pinLabel => 'PIN-код';

  @override
  String get pinRepeatLabel => 'Повторите PIN-код';

  @override
  String pinChooseTitle(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: 'Придумайте $digits-значный PIN-код',
      many: 'Придумайте $digits-значный PIN-код',
      few: 'Придумайте $digits-значный PIN-код',
      one: 'Придумайте $digits-значный PIN-код',
    );
    return '$_temp0';
  }

  @override
  String get pinConfirmTitle => 'Введите PIN-код ещё раз';

  @override
  String get pinChooseDifferent => 'Выбрать другой PIN-код';

  @override
  String get pinMismatch => 'PIN-коды не совпадают. Придумайте PIN-код заново.';

  @override
  String get pinBiometricsIconLabel => 'Биометрия';

  @override
  String get pinBiometricsQuestion => 'Разблокировать по биометрии?';

  @override
  String get pinBiometricsEnable => 'Использовать биометрию';

  @override
  String get pinBiometricsNotNow => 'Не сейчас';

  @override
  String pinWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'До паузы осталось $count попытки.',
      many: 'До паузы осталось $count попыток.',
      few: 'До паузы осталось $count попытки.',
      one: 'До паузы осталась $count попытка.',
    );
    return 'Неверный PIN-код. $_temp0';
  }

  @override
  String pinWrongWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count секунды',
      many: '$count секунд',
      few: '$count секунды',
      one: '$count секунду',
    );
    return 'Неверный PIN-код. Следующая попытка будет проверена через $_temp0.';
  }

  @override
  String pinWrongWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты',
      many: '$count минут',
      few: '$count минуты',
      one: '$count минуту',
    );
    return 'Неверный PIN-код. Следующая попытка будет проверена через $_temp0.';
  }

  @override
  String pinCheckingSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count секунды',
      many: '$count секунд',
      few: '$count секунды',
      one: '$count секунду',
    );
    return 'Проверка PIN-кода через $_temp0…';
  }

  @override
  String pinCheckingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты',
      many: '$count минут',
      few: '$count минуты',
      one: '$count минуту',
    );
    return 'Проверка PIN-кода через $_temp0…';
  }

  @override
  String get pinChecking => 'Проверка PIN-кода…';

  @override
  String get pinPromptTitle => 'Введите PIN-код';

  @override
  String get pinUseBiometrics => 'Использовать биометрию';

  @override
  String get pinForgot => 'Забыли PIN-код?';

  @override
  String get pinResetTitle => 'Забыли PIN-код';

  @override
  String get pinResetConfirm => 'Фраза восстановления записана';

  @override
  String get pinResetKeep => 'Оставить кошелёк';

  @override
  String get pinResetDelete => 'Удалить кошелёк';

  @override
  String get launchTryAgain => 'Повторить';

  @override
  String get sendAmountNegative => 'Сумма не может быть отрицательной.';

  @override
  String sendAmountAmbiguous(String asWhole, String asDecimal) {
    return 'Напишите $asWhole или $asDecimal, чтобы сумма была однозначной.';
  }

  @override
  String get sendAmountUnclear =>
      'Напишите сумму без разделителей, например 1234,5, чтобы она была однозначной.';

  @override
  String get sendAmountNoPrice => 'Сейчас нет курса. Введите сумму в EPIC.';

  @override
  String get sendAmountEnterFiatExample => 'Введите сумму, например 10,50';

  @override
  String get sendAmountTooLarge =>
      'Столько EPIC никогда не будет существовать. Проверьте сумму.';

  @override
  String get sendAmountZero => 'Введите сумму больше нуля.';

  @override
  String get scanQrTooltip => 'Сканировать код';

  @override
  String get sendScanButton => 'Сканировать';

  @override
  String get sendChooseContactTooltip => 'Выбрать контакт';

  @override
  String get sendContactsButton => 'Контакты';

  @override
  String sendAmountLabel(String unit) {
    return 'Сумма ($unit)';
  }

  @override
  String get sendMax => 'Макс.';

  @override
  String sendMessageCounter(int used, int limit) {
    return '$used/$limit';
  }

  @override
  String get sendCopyPasteInstead => 'Или скопируйте и вставьте текст';

  @override
  String get sendSlateBoxTitle => 'Текст платежа';

  @override
  String get sendPasteResponseLabel => 'Вставьте ответ получателя';

  @override
  String get sendPasteResponseMissing => 'Вставьте текст ответа от получателя.';

  @override
  String get slateFinishPayment => 'Завершить платёж';

  @override
  String sendResultAutoCancel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'Если через $_temp0 платёж всё ещё не будет завершён, он отменится сам и сумма разблокируется. Чтобы остановить его раньше, откройте платёж и нажмите «Отменить платёж».';
  }

  @override
  String sendResultFeeChanged(String charged, String reviewed) {
    return 'Списана комиссия $charged, а не $reviewed, как было показано ранее: при отправке кошелёк заново подобрал монеты.';
  }

  @override
  String get sendResultNoteNotSaved =>
      'Не удалось сохранить заметку. Её можно добавить, открыв платёж.';

  @override
  String get sendHelp => 'Справка';

  @override
  String get sendReviewTotal => 'Итого';

  @override
  String sendReviewSendButton(String amount) {
    return 'Отправить $amount';
  }

  @override
  String get sendReviewEdit => 'Изменить';

  @override
  String get slateFileTitle => 'Файл платежа';

  @override
  String get slateWrongPayment =>
      'Этот файл ответа относится к другому платежу. Откройте файл ответа для этого платежа.';

  @override
  String get slateNotTransactionFile => 'Это не файл платежа.';

  @override
  String get slateRefusedNotSent =>
      'Этот файл ответа относится к платежу, который этот кошелёк не отправлял. Верните его отправителю файла платежа.';

  @override
  String get slateRefusedAlready =>
      'Этот платёж уже получен или отменён в этом кошельке. Попросите у отправителя новый файл платежа.';

  @override
  String get slateRefusedCancelled =>
      'Этот платёж отменён в этом кошельке, поэтому ответ не может его завершить. Чтобы заплатить, отправьте платёж заново.';

  @override
  String get slateReading => 'Чтение файла';

  @override
  String get slateReadingQr => 'Чтение платежа';

  @override
  String get slateFileTooLarge =>
      'Этот файл слишком большой для файла платежа.';

  @override
  String slatePostedHeadline(String amount) {
    return 'Платёж на $amount опубликован в сети.';
  }

  @override
  String slatePostedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подтверждения',
      many: '$count подтверждений',
      few: '$count подтверждений',
      one: '$count подтверждения',
    );
    return 'Статус «Завершён» появится после $_temp0.';
  }

  @override
  String slateRepeatedBody(String amount) {
    return 'Вы уже приняли этот платёж, поэтому это тот же ответ, а не второй платёж. Сумма $amount поступит, когда отправитель завершит платёж и он попадёт в блокчейн.';
  }

  @override
  String slateIncomingResponse(String amount, String fee) {
    return 'Ответ получателя на платёж этого кошелька: $amount (комиссия $fee).';
  }

  @override
  String get slateIncomingResponseHint =>
      'Завершите платёж, чтобы отправить его в сеть.';

  @override
  String slateHandOverFailed(String file) {
    return 'Не удалось сохранить файл $file или поделиться им. Повторите попытку.';
  }

  @override
  String get slateSaveToDevice => 'Сохранить на устройстве';

  @override
  String slateSaved(String file) {
    return 'Сохранено: $file';
  }

  @override
  String get slateSaveDialogTitle => 'Сохранить файл платежа';

  @override
  String get slateOpenDialogTitle => 'Открыть файл платежа';

  @override
  String get slateNotPostedTitle => 'Пока не в сети';

  @override
  String get slateNotPostedBody =>
      'Платёж завершён, но сеть его ещё не приняла. Опубликуйте его снова со страницы платежа; не отправляйте его повторно.';

  @override
  String get slateOpenPayment => 'Открыть платёж';

  @override
  String get scanQrTitle => 'Сканировать код';

  @override
  String get scanQrHint => 'Наведите камеру на QR-код получателя.';

  @override
  String get devicesScanHint =>
      'Наведите камеру на QR-код на другом устройстве.';

  @override
  String get scanPhraseFoundQr =>
      'Этот QR-код содержит фразу восстановления. Храните её в тайне.';

  @override
  String get scanPhraseFoundPasted =>
      'Это фраза восстановления, поэтому она не вставлена. Храните её в тайне.';

  @override
  String get scanQrPhraseHint =>
      'Наведите камеру на QR-код фразы восстановления.';

  @override
  String get restoreScanNoPhrase => 'В этом QR-коде нет фразы восстановления.';

  @override
  String get scanQrCameraDenied =>
      'Доступ к камере выключен. Разрешите его в настройках устройства или вставьте адрес.';

  @override
  String get scanQrCameraFailed =>
      'Не удалось запустить камеру. Вставьте адрес или повторите попытку.';

  @override
  String get scanQrTryAgain => 'Повторить';

  @override
  String get scanQrBack => 'Назад';

  @override
  String get qrShowReplyAsQr => 'Показать ответ как QR';

  @override
  String get qrShowTitlePayment => 'QR платежа';

  @override
  String get qrShowTitleReply => 'QR ответа';

  @override
  String get qrHiddenTitle => 'Скрыт, пока вы его не покажете';

  @override
  String get qrHiddenBodyPayment =>
      'Тот, кто отсканирует его первым, сможет принять этот платёж. Показывайте его только тому, кому платите.';

  @override
  String get qrShow => 'Показать QR-код';

  @override
  String get qrShowAgain => 'Показать снова';

  @override
  String get qrHide => 'Скрыть';

  @override
  String qrCountdownLabel(int seconds) {
    return 'Показ через $seconds';
  }

  @override
  String qrPartOf(int part, int count) {
    return 'Часть $part из $count';
  }

  @override
  String qrSecondsLeft(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Осталось $seconds секунды',
      many: 'Осталось $seconds секунд',
      few: 'Осталось $seconds секунды',
      one: 'Осталась 1 секунда',
    );
    return '$_temp0';
  }

  @override
  String get qrHoldHint => 'Поднесите камеру другого устройства к этому коду.';

  @override
  String get qrSecureLine => 'Скриншоты на этом экране отключены';

  @override
  String qrTimedOutTitle(int seconds) {
    return 'Скрыт через $seconds с';
  }

  @override
  String get qrTimedOutBody =>
      'Покажите его снова, когда другое устройство будет готово.';

  @override
  String get qrAwayTitle => 'Скрыт, пока приложение было свёрнуто';

  @override
  String get qrAwayBody => 'Код скрывается, когда приложение уходит с экрана.';

  @override
  String qrSemanticsPayment(String state) {
    return 'QR-код платежа, $state';
  }

  @override
  String qrSemanticsReply(String state) {
    return 'QR-код ответа, $state';
  }

  @override
  String get qrStateHidden => 'скрыт';

  @override
  String get qrStateShowing => 'виден';

  @override
  String get qrScanPayment => 'Сканировать QR платежа';

  @override
  String get qrScanReply => 'Сканировать ответ';

  @override
  String get qrScanAimPayment => 'Наведите камеру на код на другом устройстве.';

  @override
  String get qrScanSteady =>
      'Держите телефон неподвижно или поднесите его чуть ближе.';

  @override
  String get qrScanGot => 'Код считан';

  @override
  String qrScanCount(int got, int count) {
    return '$got из $count';
  }

  @override
  String get qrScanCountLabel => 'Прочитано частей';

  @override
  String get qrScanNotPayment =>
      'Это не код платежа. Отсканируйте код платежа на другом устройстве.';

  @override
  String get qrScanNotReply =>
      'Это не код ответа. Отсканируйте код ответа на другом устройстве.';

  @override
  String get qrScanOtherPayment =>
      'Этот код относится к другому платежу. Сканирование начато заново.';

  @override
  String get qrScanTorch => 'Фонарик';

  @override
  String qrScanZoom(String factor) {
    return 'Масштаб $factor×';
  }

  @override
  String get qrScanCameraDenied =>
      'Доступ к камере выключен. Разрешите его в настройках устройства или откройте файл.';

  @override
  String get qrScanCameraFailed =>
      'Не удалось запустить камеру. Попробуйте ещё раз или откройте файл.';

  @override
  String get qrScanOpenSettings => 'Открыть настройки';

  @override
  String get qrScanOpenFileInstead => 'Открыть файл';

  @override
  String get qrScanAgain => 'Сканировать снова';

  @override
  String get slateWrongPaymentQr =>
      'Этот ответ относится к другому платежу. Отсканируйте ответ на этот платёж.';

  @override
  String get slateScannedReplyTitle => 'Отсканированный ответ';

  @override
  String get slateAcceptedHeadlineQr => 'Принято. Покажите ответ отправителю.';

  @override
  String get methodQr => 'Оплата по QR';

  @override
  String get methodArtCaptionQr => 'Лично';

  @override
  String get methodSendQrTitle => 'Для устройства рядом с вами.';

  @override
  String get methodSendQrLine =>
      'Покажите код на этом экране, затем отсканируйте камерой код ответа.';

  @override
  String get methodReceiveQrTitle => 'Отсканируйте экран плательщика.';

  @override
  String get methodReceiveQrLine =>
      'Примите платёж, затем так же покажите код ответа.';

  @override
  String get receiveQrTitle => 'Рядом с другим устройством?';

  @override
  String get receiveQrBody =>
      'Или запросите сумму и покажите её как QR-код, который отсканирует плательщик.';

  @override
  String get advTransactionFiles => 'Напрямую · Передача файла';

  @override
  String get sendMakeQr => 'Создать QR платежа';

  @override
  String sendQrPinReason(String amount) {
    return 'Введите PIN-код, чтобы создать QR платежа на $amount.';
  }

  @override
  String get sendQrHint =>
      'Покажите код устройству получателя, затем отсканируйте ответ.';

  @override
  String get sendCancelRuleQr => 'Можно отменить, пока ответ не отсканирован.';

  @override
  String get qrStatusSendHidden => 'Покажите это получателю.';

  @override
  String get qrStatusSendShowing =>
      'Ожидание сканирования получателем. Затем отсканируйте ответ.';

  @override
  String get qrStatusHiddenAgain => 'Скрыт';

  @override
  String get qrStatusReplyHidden => 'Скрыт';

  @override
  String get qrStatusReplyShowing => 'Ожидание сканирования отправителем.';

  @override
  String get qrStatusReceivedWaiting =>
      'Платёж получен. Ожидание, пока отправитель отсканирует код и опубликует платёж.';

  @override
  String qrStatusPosted(int got, int target) {
    return 'Опубликовано. Подтверждение $got/$target';
  }

  @override
  String get qrStatusReceived => 'Получено.';

  @override
  String qrScanProgress(int got, int count) {
    return 'Отсканировано $got из $count. Держите код в кадре.';
  }

  @override
  String get qrScanReplyScanned => 'Ответ отсканирован.';

  @override
  String get qrScanPosting => 'Ответ отсканирован. Публикация…';

  @override
  String get qrScanPosted => 'Опубликовано.';

  @override
  String get contactsTitle => 'Контакты';

  @override
  String get contactsPickTitle => 'Выберите контакт';

  @override
  String get contactsAdd => 'Добавить контакт';

  @override
  String get contactsNameMissing => 'Введите имя.';

  @override
  String contactsDeleteTitle(String name) {
    return 'Удалить контакт «$name»?';
  }

  @override
  String get contactsDeleteBody =>
      'Адрес будет удалён из контактов. Прошлые платежи это не затронет.';

  @override
  String get contactsKeep => 'Оставить';

  @override
  String get contactsEditTitle => 'Изменить контакт';

  @override
  String get contactsNewTitle => 'Новый контакт';

  @override
  String get contactsDeleteTooltip => 'Удалить контакт';

  @override
  String get contactsNameLabel => 'Имя';

  @override
  String contactsDuplicate(String name) {
    return 'Этот адрес уже сохранён как «$name».';
  }

  @override
  String get contactsNoteLabel => 'Заметка (необязательно)';

  @override
  String get contactsSave => 'Сохранить контакт';

  @override
  String get contactsAddressMissing => 'Введите адрес.';

  @override
  String contactsUrlIncomplete(String example) {
    return 'Введите полный URL кошелька, например $example';
  }

  @override
  String get contactsAddressInvalidAny =>
      'Недействительный адрес. Используйте адрес Epicbox (es5x…@сервер), адрес «Ссылка» (https://…), onion-адрес (….onion) или ссылку epic1 (epic:epic1…).';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsSectionDisplay => 'Внешний вид';

  @override
  String get settingsCurrency => 'Валюта';

  @override
  String settingsCurrencyWithCode(String name, String code) {
    return '$name ($code)';
  }

  @override
  String get settingsShowPrices => 'Показывать цены';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get settingsThemeSystem => 'Системная';

  @override
  String get settingsThemeLight => 'Светлая';

  @override
  String get settingsThemeDark => 'Тёмная';

  @override
  String get settingsPricesOnNotice =>
      'Цены приходят от BT Labs. Загружается весь список цен, поэтому выбранная валюта остаётся на этом устройстве.';

  @override
  String get settingsSectionSecurity => 'Безопасность';

  @override
  String get settingsChangePin => 'Изменить PIN-код';

  @override
  String get settingsBiometricsOff => 'Биометрическая разблокировка выключена';

  @override
  String get settingsBiometricsFailed =>
      'Биометрическая разблокировка не настроена';

  @override
  String get settingsBiometricsPinReason =>
      'Введите PIN-код, чтобы включить биометрическую разблокировку.';

  @override
  String get settingsAutoLock => 'Автоблокировка';

  @override
  String get settingsBackupPhrase => 'Сохранить фразу восстановления';

  @override
  String get settingsPhraseConfirmed => 'Фраза восстановления подтверждена';

  @override
  String get settingsSectionHistory => 'Данные кошелька';

  @override
  String get settingsExportHistory => 'Экспорт данных кошелька';

  @override
  String get settingsSectionWallet => 'Этот кошелёк';

  @override
  String get settingsContacts => 'Контакты';

  @override
  String get settingsInvoices => 'Счета';

  @override
  String get settingsRescan => 'Сверка баланса';

  @override
  String get settingsRescanFinished => 'Баланс сверен';

  @override
  String get settingsRescanTitle => 'Сверка баланса';

  @override
  String get settingsRescanBody =>
      'Заново ищет в блокчейне монеты этого кошелька.';

  @override
  String get settingsRescanButton => 'Сверить';

  @override
  String get settingsRescanMoreOptions => 'Другие параметры';

  @override
  String get settingsDeleteWallet => 'Удалить кошелёк';

  @override
  String get settingsDeleteDuringScan =>
      'Дождитесь окончания сканирования, прежде чем удалять кошелёк.';

  @override
  String get settingsDeletePinReason =>
      'Введите PIN-код, чтобы удалить этот кошелёк.';

  @override
  String get settingsDeleteTitle => 'Удалить этот кошелёк?';

  @override
  String get settingsDeleteBody =>
      'Кошелёк, его история и PIN-код будут удалены с этого устройства. Восстановить его можно по фразе восстановления.';

  @override
  String get settingsDeleteHavePhrase => 'Фраза восстановления записана';

  @override
  String get settingsDeleteConfirmWord => 'удалить';

  @override
  String settingsDeleteTypeToConfirm(String word) {
    return 'Введите «$word» для подтверждения';
  }

  @override
  String get settingsDeleteKeep => 'Оставить кошелёк';

  @override
  String get settingsDeleteConfirm => 'Удалить кошелёк';

  @override
  String get settingsSectionAbout => 'О приложении';

  @override
  String get settingsVersion => 'Версия';

  @override
  String get settingsAboutNetwork => 'Сеть';

  @override
  String get settingsCheckUpdates => 'Проверить обновления';

  @override
  String settingsUpdatesFrom(String store) {
    return 'Обновления устанавливает $store.';
  }

  @override
  String get settingsHelp => 'Справка';

  @override
  String get settingsSendFeedback => 'Сообщить о проблеме';

  @override
  String get settingsSourceCode => 'Исходный код';

  @override
  String get settingsPrivacyPolicy => 'Политика конфиденциальности';

  @override
  String get settingsLicences => 'Лицензии';

  @override
  String get licencesFlutter =>
      'Flutter и его пакеты Dart: BSD 3-Clause и похожие разрешительные лицензии.';

  @override
  String get licencesLepic =>
      'LEPIC, библиотека кошелька Epic Cash: Apache-2.0, с форком secp256k1-zkp от Epic Cash (CC0) и крейтами Rust под MIT или Apache-2.0, среди них tokio, rustls, rusqlite и blake2.';

  @override
  String get licencesTor =>
      'Tor: GNU General Public License, версия 3. Исходный код указан ниже.';

  @override
  String get licencesFonts =>
      'Шрифты Montserrat, JetBrains Mono, Geist, Geist Mono и Noto Sans Thai: SIL Open Font License 1.1.';

  @override
  String get licencesFull => 'Все тексты лицензий';

  @override
  String licencesPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лицензии',
      many: '$count лицензий',
      few: '$count лицензии',
      one: '$count лицензия',
    );
    return '$_temp0';
  }

  @override
  String get settingsCopyLink => 'Копировать ссылку';

  @override
  String get settingsPinTitle => 'Изменить PIN-код';

  @override
  String get settingsPinEnterCurrent => 'Введите текущий PIN-код';

  @override
  String get settingsPinCurrentLabel => 'Текущий PIN-код';

  @override
  String settingsPinChooseNew(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: 'Придумайте новый $digits-значный PIN-код',
      many: 'Придумайте новый $digits-значный PIN-код',
      few: 'Придумайте новый $digits-значный PIN-код',
      one: 'Придумайте новый $digits-значный PIN-код',
    );
    return '$_temp0';
  }

  @override
  String get settingsPinChanged => 'PIN-код изменён';

  @override
  String get settingsPinChangedBiometricsOff =>
      'PIN-код изменён. Биометрическая разблокировка выключена; включите её снова ниже.';

  @override
  String get helpTitle => 'Справка';

  @override
  String get feedbackTitle => 'Сообщить о проблеме';

  @override
  String get feedbackIntro =>
      'Опишите, что пошло не так или что можно улучшить.';

  @override
  String get feedbackMessageLabel => 'Что произошло';

  @override
  String get feedbackMessageMissing =>
      'Напишите пару слов о том, что произошло.';

  @override
  String get feedbackAttachLogs => 'Приложить журналы';

  @override
  String get feedbackAttachLogsHint =>
      'Последняя часть журнала приложения, без фразы восстановления, PIN-кода и других секретных данных.';

  @override
  String get feedbackPreviewButton => 'Что будет отправлено';

  @override
  String get feedbackSend => 'Отправить';

  @override
  String get feedbackShareOrSaveInstead => 'Поделиться или сохранить';

  @override
  String get feedbackFileExplanation =>
      'Отзыв станет текстовым файлом: им можно поделиться или сохранить его.';

  @override
  String get feedbackShareOrSave => 'Поделиться или сохранить';

  @override
  String get feedbackShareHint => 'Передайте файл другому приложению';

  @override
  String get feedbackSaveToDevice => 'Сохранить на устройстве';

  @override
  String get feedbackSaveDialogTitle => 'Сохранить отзыв';

  @override
  String feedbackSavedFile(String name) {
    return 'Сохранено: $name';
  }

  @override
  String get feedbackSent => 'Отзыв отправлен. Спасибо.';

  @override
  String get feedbackThanks => 'Спасибо за отзыв.';

  @override
  String feedbackServerAnswered(int status) {
    return 'Сервер отзывов ответил: $status.';
  }

  @override
  String get feedbackServerNoAnswer => 'Сервер отзывов не ответил.';

  @override
  String get feedbackServerUnreachable =>
      'Не удалось связаться с сервером отзывов.';

  @override
  String get feedbackPreviewTitle => 'Что будет отправлено';

  @override
  String get settingsSectionPrivacy => 'Приватность';

  @override
  String get settingsSectionPrivacyNetwork => 'Приватность и сеть';

  @override
  String get settingsSectionNetworkPrivacy => 'Сеть и приватность';

  @override
  String get netPageServers => 'Серверы';

  @override
  String get settingsSectionHelpFeedback => 'Справка';

  @override
  String get settingsExperimentTag => 'Эксперимент';

  @override
  String get settingsStateBackUp => 'Сохраните фразу восстановления';

  @override
  String get settingsStateNotBackedUp => 'Ещё не сохранена';

  @override
  String settingsStateJoin(String a, String b) {
    return '$a · $b';
  }

  @override
  String get settingsUseStatusSiteSubtitle =>
      'Показывает, какие узлы и серверы Epicbox в сети, по публичному списку на status.btlabs.uk.';

  @override
  String get txStepStarted => 'Платёж начат';

  @override
  String get txStepAccepted => 'Получатель подписал';

  @override
  String get txStepPosted => 'Опубликован в сети';

  @override
  String get txStepConfirming => 'Подтверждение';

  @override
  String get txStepConfirmed => 'Подтверждён';

  @override
  String get txStepArrived => 'Платёж поступил';

  @override
  String get txStepSenderFinished => 'Подписано и возвращено';

  @override
  String get fileHelpTitle => 'Как работает файл платежа';

  @override
  String get fileHelpYou => 'Вы';

  @override
  String get fileHelpFriend => 'Друг';

  @override
  String get fileHelpSendStep1 => 'Вы создаёте файл платежа.';

  @override
  String get fileHelpSendStep2 =>
      'Отправьте его получателю любым способом, например в мессенджере или на флешке.';

  @override
  String get fileHelpSendStep3 =>
      'Получатель открывает его и присылает файл ответа.';

  @override
  String get fileHelpSendStep4 =>
      'Вы открываете файл ответа, и платёж уже в пути.';

  @override
  String get fileHelpReceiveStep1 => 'Отправитель создаёт файл платежа.';

  @override
  String get fileHelpReceiveStep2 =>
      'Файл приходит любым способом, например в мессенджере или на флешке.';

  @override
  String get fileHelpReceiveStep3 =>
      'Откройте его в этом кошельке и отправьте обратно файл ответа.';

  @override
  String get fileHelpReceiveStep4 =>
      'Отправитель открывает файл ответа, и платёж уже в пути.';

  @override
  String fileHelpStepOf(int step, int count) {
    return 'Шаг $step из $count';
  }

  @override
  String get fileHelpPause => 'Приостановить анимацию';

  @override
  String get fileHelpPlay => 'Воспроизвести анимацию';

  @override
  String get postWayTitle => 'Публикация платежей';

  @override
  String get postWayStem => 'Сначала тихо';

  @override
  String get postWayFluff => 'Сразу';

  @override
  String get postWayStemText =>
      'Сначала передаётся от узла к узлу, затем объявляется всем узлам. Скрывает, с какого узла он начался. Подтверждение может занять чуть больше времени.';

  @override
  String get postWayFluffText =>
      'Сразу объявляется всем узлам. Может подтвердиться чуть раньше. Узел, с которого он начался, легче определить.';

  @override
  String get postWayLine => 'Как готовый платёж передаётся в сеть.';

  @override
  String get postWayHint =>
      'Как готовый платёж передаётся в сеть. «Сначала тихо» передаёт его от узла к узлу, затем объявляет. «Сразу» объявляет его всем узлам немедленно.';

  @override
  String get postWayHelpOpen => 'Как работает публикация';

  @override
  String get postWayHelpTitle => 'Как платёж попадает в сеть';

  @override
  String get postWayPicShow => 'Показать на рисунке';

  @override
  String get postWayPicStemHops => 'Тихо передаётся от узла к узлу';

  @override
  String get postWayPicStemSpread =>
      'Затем обведённый узел объявляет его всем узлам';

  @override
  String get postWayPicFluffSpread =>
      'Узел кошелька сразу объявляет его всем узлам';

  @override
  String get postWayPicStemStill =>
      'Тихо передан, затем объявлен обведённым узлом';

  @override
  String get postWayPicWallet => 'Кошелёк';

  @override
  String get postWayPicStemA11y =>
      'Рисунок: платёж идёт из кошелька к его узлу, по очереди проходит через три узла, и последний из них объявляет его всем узлам.';

  @override
  String get postWayPicFluffA11y =>
      'Рисунок: платёж идёт из кошелька к его узлу, и этот узел сразу объявляет его всем узлам.';

  @override
  String get sendStepAmount => 'Сумма';

  @override
  String get sendStepReview => 'Проверка';

  @override
  String get sendHowItWorks => 'Как это работает';

  @override
  String get sendAddressMissing => 'Введите адрес.';

  @override
  String get sendAddressIncomplete => 'Адрес выглядит неполным.';

  @override
  String get sendAddressNotEpic => 'Это не адрес Epicbox.';

  @override
  String get sendNewRecipient => 'Новый получатель';

  @override
  String get sendSaveContact => 'Сохранить в контакты';

  @override
  String get sendRecent => 'Недавние';

  @override
  String sendTo(String who) {
    return 'Кому: $who';
  }

  @override
  String get sendAddNote => 'Добавить сообщение';

  @override
  String get sendNoteLabel => 'Сообщение';

  @override
  String get sendNoteHelper => 'Получатель его увидит.';

  @override
  String get sendReviewMessageKept =>
      'Получатель его увидит. Копия сохранится как личная заметка.';

  @override
  String get sendNetworkFee => 'Комиссия сети';

  @override
  String get sendChecking => 'Проверка…';

  @override
  String get sendReady => 'Готово к отправке';

  @override
  String get sendNodeDown => 'Сеть сейчас недоступна.';

  @override
  String sendRelayDown(String relay) {
    return 'Сервер Epicbox получателя ($relay) не отвечает.';
  }

  @override
  String get sendPayWithFile => 'Оплатить файлом';

  @override
  String get sendAnyway => 'Всё равно отправить';

  @override
  String sendTrackWaitingFor(String name) {
    return 'Ожидание кошелька контакта $name';
  }

  @override
  String get sendTrackIfNot => 'А если платёж не завершится?';

  @override
  String get sendTrackCancelled => 'Этот платёж отменён.';

  @override
  String get sendNoCoins => 'Пока нет монет для отправки.';

  @override
  String get sendFileTitle => 'Напрямую · Передача файла';

  @override
  String get sendMakeFile => 'Создать файл платежа';

  @override
  String sendFileOnHold(String amount) {
    return '$amount заблокировано';
  }

  @override
  String get sendFileWaitingReply => 'Ожидание файла ответа';

  @override
  String get sendOpenReply => 'Открыть файл ответа';

  @override
  String get handshakeRequest => 'Счёт';

  @override
  String get handshakeYou => 'Этот кошелёк';

  @override
  String get handshakeThem => 'Другой кошелёк';

  @override
  String get handshakeNetwork => 'Сеть';

  @override
  String get handshakePay1 =>
      'Этот кошелёк отправляет платёж на сервер Epicbox. Монеты блокируются.';

  @override
  String get handshakePay2 =>
      'Сервер передаёт его дальше. Кошелёк получателя добавляет свою часть и подписывает.';

  @override
  String get handshakeFinish =>
      'Этот кошелёк завершает платёж и публикует его в сети.';

  @override
  String get handshakeConfirm => 'Сеть его подтверждает.';

  @override
  String get handshakeReq1 => 'Этот кошелёк отправляет счёт на сервер Epicbox.';

  @override
  String get handshakeReq2 =>
      'Сервер передаёт его дальше. Когда плательщик одобрит счёт, кошелёк плательщика добавит монеты и подпишет.';

  @override
  String get handshakeRelay => 'Сервер Epicbox';

  @override
  String get handshakeFile => 'Передача файла';

  @override
  String get handshakeBack =>
      'Другой кошелёк отправляет его обратно на сервер Epicbox.';

  @override
  String get handshakeRelayBack =>
      'Сервер передаёт его обратно этому кошельку.';

  @override
  String get handshakeFile1 =>
      'Этот кошелёк сохраняет файл платежа. Отправьте его получателю в любом приложении.';

  @override
  String get handshakeFile2 =>
      'Кошелёк получателя открывает его, добавляет свою часть, подписывает и сохраняет файл ответа.';

  @override
  String get handshakeFile3 => 'Получатель отправляет файл ответа обратно.';

  @override
  String get handshakeFile4 => 'Откройте файл ответа в этом кошельке.';

  @override
  String get handshakePrevious => 'Предыдущий шаг';

  @override
  String get handshakeLink1 =>
      'Этот кошелёк отправляет платёж прямо кошельку получателя, через интернет или Tor. Монеты блокируются.';

  @override
  String get handshakeLink2 =>
      'Кошелёк получателя добавляет свою часть, подписывает и отвечает по тому же соединению.';

  @override
  String get handshakeQr1 => 'Этот кошелёк показывает код.';

  @override
  String get handshakeQr2 => 'Кошелёк получателя сканирует его.';

  @override
  String get handshakeQr3 => 'Кошелёк получателя показывает код ответа.';

  @override
  String get handshakeQr4 => 'Вы сканируете его.';

  @override
  String get handshakeQr5 => 'Этот кошелёк публикует платёж в сети.';

  @override
  String get handshakeQrR1 => 'Кошелёк плательщика показывает код.';

  @override
  String get handshakeQrR2 => 'Этот кошелёк сканирует его.';

  @override
  String get handshakeQrR3 => 'Этот кошелёк показывает код ответа.';

  @override
  String get handshakeQrR4 => 'Плательщик сканирует его.';

  @override
  String get handshakeQrR5 => 'Кошелёк плательщика публикует платёж в сети.';

  @override
  String get handshakeNext => 'Следующий шаг';

  @override
  String sendRelayRefused(int days, String relay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Сервер Epicbox получателя ($relay) не принял платёж. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дня.',
      many:
          'Сервер Epicbox получателя ($relay) не принял платёж. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дней.',
      few:
          'Сервер Epicbox получателя ($relay) не принял платёж. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дней.',
      one:
          'Сервер Epicbox получателя ($relay) не принял платёж. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дня.',
    );
    return '$_temp0';
  }

  @override
  String sendRelayRefusedLost(String relay) {
    return 'Сервер Epicbox получателя ($relay) не принял платёж. Проверьте «Кошелёк», прежде чем отправлять снова.';
  }

  @override
  String sendRelayRefusedNothing(String relay) {
    return 'Сервер Epicbox получателя ($relay) не принял платёж. Ничего не отправлено.';
  }

  @override
  String sendMailboxRefused(int days, String relay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Почтовый ящик $relay не принял платёж. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дня.',
      many:
          'Почтовый ящик $relay не принял платёж. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дней.',
      few:
          'Почтовый ящик $relay не принял платёж. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дней.',
      one:
          'Почтовый ящик $relay не принял платёж. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дня.',
    );
    return '$_temp0';
  }

  @override
  String sendMailboxRefusedLost(String relay) {
    return 'Почтовый ящик $relay не принял платёж. Проверьте «Кошелёк», прежде чем отправлять снова.';
  }

  @override
  String sendMailboxRefusedNothing(String relay) {
    return 'Почтовый ящик $relay не принял платёж. Ничего не отправлено.';
  }

  @override
  String sendRefusedWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count секунды',
      many: '$count секунд',
      few: '$count секунды',
      one: '$count секунду',
    );
    return 'Сервер попросил подождать $_temp0 перед следующей попыткой.';
  }

  @override
  String sendRefusedWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты',
      many: '$count минут',
      few: '$count минуты',
      one: '$count минуту',
    );
    return 'Сервер попросил подождать $_temp0 перед следующей попыткой.';
  }

  @override
  String get sendCancelAndFile => 'Отменить и оплатить файлом';

  @override
  String get sendLeaveIt => 'Пока оставить';

  @override
  String get sendSending => 'Отправка…';

  @override
  String trackStepDone(String step) {
    return '$step, выполнено';
  }

  @override
  String trackStepNow(String step) {
    return '$step, сейчас';
  }

  @override
  String trackStepLater(String step) {
    return '$step, позже';
  }

  @override
  String balanceLineOnHold(String amount) {
    return '$amount заблокировано';
  }

  @override
  String balanceLineComingIn(String amount) {
    return '+$amount поступает';
  }

  @override
  String get receiveTorAddressLabel => 'Адрес «Ссылка · Tor»';

  @override
  String get receiveTorQrLabel => 'QR-код адреса Tor этого кошелька';

  @override
  String get torStateOff => 'Приём через Tor выключен';

  @override
  String torStateStarting(int percent) {
    return 'Подключение к Tor… $percent %';
  }

  @override
  String get torStatePublishing => 'Публикация адреса Tor этого кошелька…';

  @override
  String get torStateReady => 'Приём через Tor включён';

  @override
  String torStateNotReachable(String reason) {
    return 'Адрес Tor этого кошелька пока недоступен. $reason';
  }

  @override
  String get torFailureMissing => 'Tor не входит в это приложение.';

  @override
  String get torFailureStart => 'Tor не запустился.';

  @override
  String get torFailureNetwork =>
      'Tor не смог подключиться. Повторите попытку или выключите Tor.';

  @override
  String get torFailureClock =>
      'Часы устройства показывают неверное время. Для Tor нужно точное время.';

  @override
  String get torFailureListener => 'Кошелёк не смог открыть свой адрес Tor.';

  @override
  String get torFailureStopped => 'Tor остановился.';

  @override
  String get torFailurePublish => 'Не удалось опубликовать адрес Tor.';

  @override
  String get torFailureKeys => 'Tor не принял ключ адреса кошелька.';

  @override
  String get sendOnionIncomplete =>
      'Это неполный адрес Tor. Скопируйте его у получателя ещё раз.';

  @override
  String get sendTorUnavailable =>
      'Это приложение не отправляет через Tor, поэтому заплатить на адрес Tor здесь нельзя.';

  @override
  String get sendOverTor => 'Через Tor';

  @override
  String get sendTorReady => 'Готово к отправке через Tor';

  @override
  String get sendTorReaching =>
      'Связь с кошельком получателя через Tor… Не закрывайте приложение.';

  @override
  String sendTorNotReached(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Не удалось связаться с кошельком получателя через Tor. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дня.',
      many:
          'Не удалось связаться с кошельком получателя через Tor. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дней.',
      few:
          'Не удалось связаться с кошельком получателя через Tor. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дней.',
      one:
          'Не удалось связаться с кошельком получателя через Tor. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дня.',
    );
    return '$_temp0';
  }

  @override
  String get sendTorTryEpicbox =>
      'Epicbox доставляет платёж, даже когда кошелёк получателя не в сети.';

  @override
  String sendTorNothingSent(String reason) {
    return '$reason Ничего не отправлено.';
  }

  @override
  String get sendTryAgain => 'Повторить';

  @override
  String get sendCancelPayment => 'Отменить платёж';

  @override
  String get homeWalletBalance => 'Баланс';

  @override
  String get homeTileWaitingSender => 'Ждёт отправителя';

  @override
  String get homeTileLocked => 'Заблокировано в отправках';

  @override
  String get homeTileTotal => 'Всего';

  @override
  String get tourPhoneSemantics => 'Тур по кошельку';

  @override
  String tourPhoneCounter(int current, int total) {
    return '$current из $total';
  }

  @override
  String get tourPhoneSkip => 'Пропустить тур';

  @override
  String get tourPhoneBack => 'Назад';

  @override
  String get tourPhoneNext => 'Далее';

  @override
  String get tourPhoneWalletTitle => 'Кошелёк';

  @override
  String get tourPhoneWalletText =>
      'Баланс, «Отправить» и «Получить». Статус справа вверху показывает подключение: нажмите на него, чтобы увидеть узел, почтовые ящики и Tor. Ниже — последние платежи.';

  @override
  String get tourPhoneSendTitle => 'Отправить';

  @override
  String get tourPhoneSendText =>
      'Вставьте или отсканируйте адрес или ссылку либо выберите контакт. Без адреса оплатите лично по QR-коду. Другие способы: «Настройки › Платежи». Перед отправкой будет проверка.';

  @override
  String get tourPhoneReceiveTitle => 'Получить';

  @override
  String get tourPhoneReceiveText =>
      'Адрес epic1 этого кошелька для платежей через Epicmail. Поделитесь им, чтобы получить платёж. «Старый адрес Epicbox» — в строке ниже; файлы платежей — в пункте «Другие способы приёма».';

  @override
  String get tourPhoneActivityTitle => 'Активность';

  @override
  String get tourPhoneActivityText =>
      'Каждый платёж с ходом выполнения и подробностями. Нажмите на платёж, чтобы открыть его.';

  @override
  String get tourPhoneInvoicesTitle => 'Счета';

  @override
  String get tourPhoneInvoicesText =>
      'Оплатите присланный счёт или запросите у кого-нибудь платёж. Вкладки переключают между этими двумя действиями.';

  @override
  String get tourPhoneDevicesText =>
      'Пользуйтесь этим кошельком на двух устройствах. Платите с любого; оба показывают все платежи. Экспериментальная функция.';

  @override
  String get tourPhoneNetworkText =>
      'Режим соединения, включая «Только Tor», и серверы, которые использует кошелёк. Нажмите на сервер, чтобы изменить его.';

  @override
  String get tourPhoneNetworkTextNoTor =>
      'Режим соединения и серверы, которые использует кошелёк. Нажмите на сервер, чтобы изменить его.';

  @override
  String get tourPhoneAdvancedTitle => 'Дополнительно';

  @override
  String get tourAdvancedShowsText =>
      'Выходы и технические сведения собраны здесь. Включайте то, что нужно.';

  @override
  String get tourPhoneHelpTitle => 'Справка';

  @override
  String get tourPhoneHelpText =>
      'Темы справки, «Сообщить о проблеме» и «Показать тур снова».';

  @override
  String get tourPhoneShowAgain => 'Показать тур снова';

  @override
  String get homeDestActivity => 'Активность';

  @override
  String get homeDestOutputs => 'Выходы';

  @override
  String get txStatusReceived => 'Получено';

  @override
  String get txStatusSent => 'Отправлено';

  @override
  String sendFilePinReason(String amount) {
    return 'Введите PIN-код, чтобы создать файл платежа на $amount.';
  }

  @override
  String get outputsTitle => 'Выходы';

  @override
  String get outputsSpendable => 'Доступно';

  @override
  String get outputsConfirming => 'Подтверждается';

  @override
  String get outputsLockedTile => 'Заблокировано в отправках';

  @override
  String outputsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count выхода',
      many: '$count выходов',
      few: '$count выхода',
      one: '$count выход',
    );
    return '$_temp0';
  }

  @override
  String get outputsSplitButton => 'Разделить…';

  @override
  String get outputsConsolidateButton => 'Объединить…';

  @override
  String get outputsSplitNeeds =>
      'Для разделения нужен хотя бы 1 доступный EPIC.';

  @override
  String get outputsConsolidateNeeds =>
      'Для объединения нужно минимум 2 доступных выхода.';

  @override
  String outputsWaitLocked(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks подтверждения',
      many: '$blocks подтверждений',
      few: '$blocks подтверждения',
      one: '$blocks подтверждение',
    );
    return 'Дождитесь, пока у текущего платежа будет $_temp0.';
  }

  @override
  String get outputsStrategy => 'Стратегия отправок';

  @override
  String get outputsSmallest => 'Наименьшие';

  @override
  String get outputsAll => 'Все';

  @override
  String get outputsSmallestText =>
      'Тратит наименьшие выходы, которых хватает на сумму; остальное остаётся доступным.';

  @override
  String get outputsAllText =>
      'Тратит все доступные выходы и возвращает один выход сдачи. Всё заблокировано до подтверждения; потом выходов меньше и они крупнее.';

  @override
  String get outputsSplitChange => 'Делить сдачу';

  @override
  String outputsFilterAll(int count) {
    return 'Все $count';
  }

  @override
  String outputsFilterSpendable(int count) {
    return 'Доступно $count';
  }

  @override
  String outputsFilterConfirming(int count) {
    return 'Подтв. $count';
  }

  @override
  String outputsFilterLocked(int count) {
    return 'Заблок. $count';
  }

  @override
  String get outputsShowSpent => 'Показать потраченные';

  @override
  String get outputsHideSpent => 'Скрыть потраченные';

  @override
  String get outputsWordSpendable => 'Доступно';

  @override
  String get outputsWordConfirming => 'Подтверждается';

  @override
  String get outputsWordFinalizing => 'Ждёт ответа';

  @override
  String get outputsWordImmature => 'Созревает';

  @override
  String get outputsWordMining => 'Майнинг';

  @override
  String get outputsWordLocked => 'Заблокирован';

  @override
  String get outputsWordSpent => 'Потрачен';

  @override
  String get outputsMeanSpendable => 'Можно потратить сейчас.';

  @override
  String outputsMeanConfirming(int need) {
    return 'Можно потратить после подтверждений: $need.';
  }

  @override
  String get outputsMeanFinalizing => 'Ждёт, пока отправитель завершит платёж.';

  @override
  String get outputsMeanImmature =>
      'Награда за майнинг. Её можно потратить после задержки.';

  @override
  String get outputsMeanMining => 'Награда за майнинг, ещё не подтверждена.';

  @override
  String get outputsMeanLocked => 'Тратится текущим платежом.';

  @override
  String get outputsMeanSpent => 'Уже потрачен.';

  @override
  String outputsNoteReceived(String date) {
    return 'Получено $date';
  }

  @override
  String outputsNoteSend(String who) {
    return 'Отправка: $who';
  }

  @override
  String get outputsNoteSendPlain => 'Идёт отправка';

  @override
  String get outputsFactHeight => 'Высота';

  @override
  String get outputsFactConfirmations => 'Подтверждения';

  @override
  String get outputsFactTransaction => 'Транзакция';

  @override
  String get outputsFactCommitment => 'Коммитмент';

  @override
  String get outputsCopy => 'Копировать';

  @override
  String get outputsEmpty => 'Выходов пока нет';

  @override
  String get outputsEmptyHint => 'Первый полученный платёж создаст выход.';

  @override
  String get outputsNoMatch => 'По этому фильтру выходов нет';

  @override
  String get outputsRetry => 'Повторить';

  @override
  String get outputsCancel => 'Отмена';

  @override
  String get outputsSplitTitle => 'Разделение выходов';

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
      other: '$blocks подтверждения',
      many: '$blocks подтверждений',
      few: '$blocks подтверждения',
      one: '$blocks подтверждение',
    );
    return 'Тратит $spent ($amount) и создаёт $made примерно по $each. Это обычная транзакция на этот кошелёк: всё доступное остаётся заблокированным на $_temp0. С несколькими выходами можно отправить несколько платежей подряд, не дожидаясь сдачи.';
  }

  @override
  String get outputsToMake => 'Сколько выходов';

  @override
  String get outputsStepperHint => 'от 2 до 10';

  @override
  String get outputsFactFee => 'Комиссия сети';

  @override
  String get outputsFactEach => 'Каждый выход';

  @override
  String outputsFactAbout(String amount) {
    return 'около $amount';
  }

  @override
  String get outputsFactLocked => 'Заблокировано';

  @override
  String outputsFactLockedValue(String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks блока',
      many: '$blocks блоков',
      few: '$blocks блоков',
      one: '$blocks блока',
    );
    return '$amount, около $_temp0';
  }

  @override
  String get outputsNothingSpendable =>
      'На это время доступных монет не останется.';

  @override
  String get outputsMinEach => 'Каждый выход должен быть не меньше 0,5 EPIC.';

  @override
  String outputsSplitInto(int count) {
    return 'Разделить на $count';
  }

  @override
  String get outputsConsolidateTitle => 'Объединение выходов';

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
      other: '$blocks подтверждения',
      many: '$blocks подтверждений',
      few: '$blocks подтверждения',
      one: '$blocks подтверждение',
    );
    return 'Тратит $spent ($amount) и создаёт один выход на $result. Всё доступное блокируется на $_temp0.';
  }

  @override
  String get outputsConsolidateAction => 'Объединить';

  @override
  String get outputsSplitPin => 'Подтвердите PIN-кодом, чтобы разделить выходы';

  @override
  String get outputsConsolidatePin =>
      'Подтвердите PIN-кодом, чтобы объединить выходы';

  @override
  String outputsSplitStarted(int count, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks блока',
      many: '$blocks блоков',
      few: '$blocks блока',
      one: '$blocks блок',
    );
    return 'Разделение начато, выходов: $count; подтверждение примерно через $_temp0';
  }

  @override
  String outputsConsolidateStarted(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks блока',
      many: '$blocks блоков',
      few: '$blocks блока',
      one: '$blocks блок',
    );
    return 'Объединение начато: один выход, подтверждение примерно через $_temp0';
  }

  @override
  String get outputsAdvanced => 'Управление выходами';

  @override
  String get outputsColState => 'Статус';

  @override
  String get outputsColValue => 'Сумма';

  @override
  String get outputsColConfirmations => 'Подтв.';

  @override
  String get contactsEmptyTitle => 'Контактов пока нет';

  @override
  String get contactsEmptyCaption => 'Контакт — это имя для адреса.';

  @override
  String contactsNoMatchQuery(String query) {
    return 'Нет контактов по запросу «$query»';
  }

  @override
  String get contactTakesNoPayments => 'Не принимает платежи';

  @override
  String get contactNoPayments => 'Без платежей';

  @override
  String contactNoPaymentsNamed(String name) {
    return '$name не принимает платежи.';
  }

  @override
  String get contactsSendAction => 'Отправить';

  @override
  String get contactsNoteHeading => 'Заметка';

  @override
  String get contactsShowCode => 'Показать код';

  @override
  String contactsQrLabel(String name) {
    return 'QR-код адреса контакта $name';
  }

  @override
  String get contactsDeleteConfirmBody =>
      'После этого в платежах на этот адрес вместо имени будет показан адрес.';

  @override
  String contactsDeleted(String name) {
    return 'Контакт $name удалён.';
  }

  @override
  String get invoicesNewRequest => 'Новый счёт';

  @override
  String get invoicesSegmentSent => 'Отправленные';

  @override
  String invoicesSegmentCount(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи',
      many: '$count записей',
      few: '$count записи',
      one: '$count запись',
      zero: 'нет',
    );
    return '$label, $_temp0';
  }

  @override
  String get invoicesSentEmpty => 'Счетов не отправлено';

  @override
  String get invoicesSentEmptyCaption =>
      'Счёт — это просьба заплатить вам указанную сумму.';

  @override
  String get invoicesWaitingPayment => 'Ожидает оплаты';

  @override
  String get invoicesExpires => 'Истекает';

  @override
  String invoicesUntil(String time) {
    return 'до $time';
  }

  @override
  String get invoicesMessage => 'Сообщение';

  @override
  String get invoicesFrom => 'От';

  @override
  String get invoicesPaysFrom => 'Оплата из';

  @override
  String invoicesAvailable(String amount) {
    return 'Доступно $amount';
  }

  @override
  String invoicesShort(String amount) {
    return 'Недостаточно для оплаты. Не хватает $amount.';
  }

  @override
  String get invoicesCheckNode => 'Узел';

  @override
  String get invoicesCheckEpicbox => 'Epicbox';

  @override
  String get invoicesNodeOk => 'Синхронизирован';

  @override
  String get invoicesNodeDown => 'Не отвечает';

  @override
  String get invoicesEpicboxOk => 'Подключено';

  @override
  String get invoicesEpicboxDown => 'Нет подключения';

  @override
  String get netStatusNode => 'Узел';

  @override
  String get netStatusEpicbox => 'Epicbox';

  @override
  String get netStatusLegacyEpicbox => 'Старый Epicbox';

  @override
  String get netStatusTor => 'Tor';

  @override
  String get netStatusSynced => 'Синхронизирован';

  @override
  String get netStatusSyncing => 'Синхронизация';

  @override
  String netStatusSyncingPercent(int percent) {
    return 'Синхронизация $percent %';
  }

  @override
  String get netStatusConnecting => 'Подключение';

  @override
  String netStatusBehind(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отстаёт на $countString',
      many: 'Отстаёт на $countString',
      few: 'Отстаёт на $countString',
      one: 'Отстаёт на $countString',
    );
    return '$_temp0';
  }

  @override
  String get netStatusOff => 'Выключен';

  @override
  String get netStatusConnected => 'Подключено';

  @override
  String get netStatusNotConnected => 'Нет подключения';

  @override
  String get stateReceiving => 'Принимает';

  @override
  String get stateUnchecked => 'Не проверен';

  @override
  String get serverUpNotConnected => 'Сервер работает · нет подключения';

  @override
  String get netStatusOn => 'Включён';

  @override
  String get netStatusTitle => 'Состояние сети';

  @override
  String get netStatusReachable => 'Доступен';

  @override
  String get netStatusPublishing => 'Публикация…';

  @override
  String get netStatusNotReachable => 'Недоступен';

  @override
  String get netStatusTorOpenHint => 'Открывает настройки приватности';

  @override
  String get netStatusDirectOpenHint => 'Открывает адрес «Ссылка»';

  @override
  String get netStatusOpenHint => 'Показывает серверы';

  @override
  String get serverNodeTitle => 'Узел';

  @override
  String get serverEpicboxTitle => 'Старые серверы Epicbox';

  @override
  String serverTestFailed(String error) {
    return 'Нет ответа. $error';
  }

  @override
  String serverHealthUnknown(String site) {
    return 'Сайт $site недоступен; состояние неизвестно';
  }

  @override
  String get serverAtTip => 'синхронизирован';

  @override
  String serverBehindShort(String count) {
    return 'отстаёт на $count';
  }

  @override
  String serverBehindLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'отстаёт на $count блока',
      many: 'отстаёт на $count блоков',
      few: 'отстаёт на $count блока',
      one: 'отстаёт на $count блок',
    );
    return '$_temp0';
  }

  @override
  String get serverNotResponding => 'Не отвечает';

  @override
  String get serverLocalNotReachable => 'Недоступен с этого компьютера';

  @override
  String get serverLocalNotReachablePhone => 'Недоступен с этого устройства';

  @override
  String get serverHealthy => 'Исправен';

  @override
  String get serverDegraded => 'Отстаёт';

  @override
  String get serverCurrent => 'Используется';

  @override
  String get serverDefault => 'По умолчанию';

  @override
  String serverLatency(String ms) {
    return '$ms мс';
  }

  @override
  String serverUptime(String percent) {
    return '$percent % в сети';
  }

  @override
  String get serverAdd => 'Добавить';

  @override
  String get serverAlreadyInUse => 'Уже используется.';

  @override
  String get serverFactHeight => 'Высота';

  @override
  String get serverFactVersion => 'Версия';

  @override
  String get serverFactPeers => 'Пиры';

  @override
  String get serverFactUptime => 'Доступность 24 ч';

  @override
  String serverHeightAtTip(String height) {
    return '$height · синхронизирован';
  }

  @override
  String serverNodesAgree(String height) {
    return 'Узлы сходятся на высоте $height';
  }

  @override
  String serverNodesUp(int up, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$up из $total узла в сети',
      many: '$up из $total узлов в сети',
      few: '$up из $total узлов в сети',
      one: '$up из $total узла в сети',
    );
    return '$_temp0';
  }

  @override
  String serverLastBlockSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'последний блок $seconds с назад',
      many: 'последний блок $seconds с назад',
      few: 'последний блок $seconds с назад',
      one: 'последний блок $seconds с назад',
    );
    return '$_temp0';
  }

  @override
  String serverLastBlockMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'последний блок $minutes мин назад',
      many: 'последний блок $minutes мин назад',
      few: 'последний блок $minutes мин назад',
      one: 'последний блок $minutes мин назад',
    );
    return '$_temp0';
  }

  @override
  String serverCheckedAt(String time, String site) {
    return '$site, проверено $time';
  }

  @override
  String serverRowLabel(String host, String facts) {
    return '$host, $facts';
  }

  @override
  String get methodEpicbox => 'Epicbox';

  @override
  String get settingsLegacyEpicbox => 'Старый адрес Epicbox';

  @override
  String get methodDirectHttp => 'Ссылка · HTTP';

  @override
  String get methodDirectTor => 'Ссылка · Tor';

  @override
  String get methodFile => 'Передача файла';

  @override
  String get methodShortHttp => 'Ссылка · HTTP';

  @override
  String get methodShortTor => 'Ссылка · Tor';

  @override
  String get methodShortQr => 'Напрямую · QR';

  @override
  String get methodShortFile => 'Напрямую · Файл';

  @override
  String get methodGroupHttp => 'HTTP';

  @override
  String get methodGroupTor => 'Tor';

  @override
  String get methodDirectQr => 'Напрямую · Оплата по QR';

  @override
  String get methodDirectFile => 'Напрямую · Передача файла';

  @override
  String get methodDirectFamily => 'Напрямую';

  @override
  String get methodArtCaptionEpicbox => 'Платёж хранит сервер Epicbox';

  @override
  String get methodArtCaptionHttp => 'Прямо в кошелёк получателя';

  @override
  String get methodArtCaptionFile => 'Файл туда, ответ обратно';

  @override
  String get methodArtLabelEpicbox =>
      'Epicbox: платёж уходит на сервер Epicbox, который хранит его, пока кошелёк получателя не вернётся в сеть';

  @override
  String get methodSendEpicboxTitle => 'Получатель может быть не в сети.';

  @override
  String get settingsShowTipsAgain => 'Показать подсказки снова';

  @override
  String get settingsShowTipsAgainDone => 'Подсказки снова будут видны';

  @override
  String get tipHide => 'Скрыть подсказку';

  @override
  String get methodSendEpicboxLine =>
      'Сервер Epicbox хранит платёж, пока кошелёк получателя не выйдет в сеть.';

  @override
  String get methodSendHttpTitle => 'Прямо в кошелёк получателя.';

  @override
  String get methodSendFileTitle => 'Соединение не нужно.';

  @override
  String get methodSendFileLine =>
      'Передайте файл, получите файл ответа и откройте его здесь.';

  @override
  String get methodReceiveFileTitle => 'Передавайте файл туда и обратно.';

  @override
  String get methodReceiveFileLine =>
      'Работает без соединения между кошельками.';

  @override
  String get sendMethodLabel => 'Способ';

  @override
  String get sendToLabel => 'Кому';

  @override
  String get sendCancelRuleEpicbox =>
      'Можно отменить, пока платёж ждёт получателя.';

  @override
  String get sendCancelRuleDirect =>
      'Нельзя отменить после того, как кошелёк получателя его примет.';

  @override
  String get sendCancelRuleFile =>
      'Можно отменить, пока вы не откроете файл ответа.';

  @override
  String get sendHttpReaching =>
      'Связь с кошельком получателя… Не закрывайте приложение.';

  @override
  String get sendDeliveredWaitingBlock => 'Доставлено · Ждёт блока';

  @override
  String get sendPlainHttpOffWithTor =>
      'Обычный http:// не работает при включённом Tor.';

  @override
  String get receiveTorCaption =>
      'Некоторые кошельки показывают адрес без .onion; это один и тот же адрес.';

  @override
  String sendHttpNotReached(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Не удалось связаться с кошельком получателя. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дня.',
      many:
          'Не удалось связаться с кошельком получателя. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дней.',
      few:
          'Не удалось связаться с кошельком получателя. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дней.',
      one:
          'Не удалось связаться с кошельком получателя. Сумма остаётся заблокированной до отмены платежа, но не дольше $days дня.',
    );
    return '$_temp0';
  }

  @override
  String deskInvActFrom(String label) {
    return 'Счёт от: $label';
  }

  @override
  String get deskInvActFilter => 'Счета';

  @override
  String get deskInvActBlock => 'Счёт';

  @override
  String get deskInvActOpen => 'Открыть в «Счетах»';

  @override
  String get deskInvActBilledBy => 'Выставил';

  @override
  String deskInvActOverviewToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count счёта к оплате',
      many: '$count счетов к оплате',
      few: '$count счёта к оплате',
      one: '$count счёт к оплате',
      zero: 'Нечего оплачивать',
    );
    return '$_temp0';
  }

  @override
  String deskInvActOverviewWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count выставленных счёта ждут плательщиков',
      many: '$count выставленных счетов ждут плательщиков',
      few: '$count выставленных счёта ждут плательщиков',
      one: '$count выставленный счёт ждёт плательщика',
      zero: 'Нет ожидающих выставленных счетов',
    );
    return '$_temp0';
  }

  @override
  String deskInvActOverviewAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count платежа требуют действия: повторите или отмените',
      many: '$count платежей требуют действия: повторите или отмените',
      few: '$count платежа требуют действия: повторите или отмените',
      one: '$count платёж требует действия: повторите или отмените',
    );
    return '$_temp0';
  }

  @override
  String get deskInvActReview => 'Проверить';

  @override
  String get deskInvActOpenInvoices => 'Открыть «Счета»';

  @override
  String get deskInvNav => 'Счета';

  @override
  String get deskInvTitle => 'Счета';

  @override
  String get deskInvTabPay => 'Оплатить';

  @override
  String get deskInvTabIssue => 'Выставить';

  @override
  String get deskInvIssueAction => 'Выставить счёт';

  @override
  String get deskInvChecking => 'Проверка';

  @override
  String deskInvCheckedAt(String time) {
    return 'Проверено в $time';
  }

  @override
  String get deskInvCheckFailedTitle => 'Сервер Epicbox не отвечает';

  @override
  String get deskInvCheckFailedBody =>
      'Списки показывают то, что пришло раньше; кошелёк повторит попытку.';

  @override
  String get deskInvReqWaiting => 'Ждёт плательщика';

  @override
  String get deskInvReqPaid => 'Оплачено, завершается';

  @override
  String get deskInvReqPosted => 'Опубликовано';

  @override
  String deskInvConfirming(int count, int total) {
    return 'Подтверждение $count из $total';
  }

  @override
  String get deskInvCompleted => 'Завершено';

  @override
  String get deskInvReqNotPosted => 'Не опубликовано';

  @override
  String get deskInvDeclined => 'Отклонено';

  @override
  String get deskInvExpired => 'Истёк';

  @override
  String get deskInvWithdrawn => 'Отозван';

  @override
  String get deskInvPayWaiting => 'К оплате';

  @override
  String get deskInvPayNotDelivered => 'Не доставлено';

  @override
  String get deskInvPayDelivered => 'Ждёт публикации';

  @override
  String get deskInvPayWithdrawnAfterPay => 'Отозван после оплаты';

  @override
  String get deskInvPayPastTtl => 'Нет в блокчейне';

  @override
  String get deskInvPayCancelled => 'Отменено';

  @override
  String get deskInvUnpaid => 'Не оплачен';

  @override
  String get deskInvYouPay => 'Вы платите';

  @override
  String deskInvExpiresAt(String time) {
    return 'Истекает $time';
  }

  @override
  String get deskInvSlateId => 'ID слейта';

  @override
  String get deskInvAdvanced => 'Адрес и срок действия';

  @override
  String get deskInvFailed =>
      'Не получилось. Ничего не изменилось; попробуйте ещё раз.';

  @override
  String get deskInvHowItWorks => 'Как работают счета';

  @override
  String get deskInvIssuerAmount => 'Сумма';

  @override
  String get deskInvIssuerAmountMissing => 'Введите сумму.';

  @override
  String get deskInvIssuerAmountZero => 'Сумма должна быть больше 0.';

  @override
  String get deskInvIssuerAmountDecimals =>
      'У EPIC не больше 8 знаков после запятой.';

  @override
  String get deskInvIssuerAmountCap =>
      'Это больше, чем когда-либо будет выпущено EPIC.';

  @override
  String get deskInvIssuerAmountHelp =>
      'Из этого кошелька ничего не уходит: плательщик платит эту сумму плюс комиссию.';

  @override
  String get deskInvIssuerMessage => 'Сообщение плательщику';

  @override
  String get deskInvIssuerMessageLong => 'Сообщение слишком длинное.';

  @override
  String deskInvIssuerExpiry(int hours) {
    return 'У плательщика есть $hours ч на оплату.';
  }

  @override
  String get deskInvIssuerRelayDown =>
      'Сервер Epicbox не отвечает, поэтому счёт сейчас не отправить.';

  @override
  String get deskInvIssuerNotDelivered =>
      'Счёт не дошёл до сервера Epicbox. Ничего не отправлено. Попробуйте ещё раз.';

  @override
  String get deskInvIssuerEmpty =>
      'Выставленных счетов пока нет. Счёт — это просьба к контакту или сервису заплатить вам; монеты при этом не тратятся.';

  @override
  String deskInvIssuerTo(String payer) {
    return 'Счёт для: $payer';
  }

  @override
  String deskInvIssuerIssued(String time) {
    return 'Выставлен $time';
  }

  @override
  String get deskInvIssuerPayerFact => 'Плательщик';

  @override
  String get deskInvIssuerMessageFact => 'Сообщение';

  @override
  String get deskInvIssuerSentFact => 'Выставлен';

  @override
  String get deskInvIssuerExpiresFact => 'Истекает';

  @override
  String get deskInvIssuerAnsweredFact => 'Завершён';

  @override
  String get deskInvIssuerStepPaid => 'Оплачено';

  @override
  String get deskInvIssuerStepConfirming => 'Подтверждение';

  @override
  String get deskInvIssuerEnded =>
      'Этот счёт завершился без оплаты. Ничего не поступило.';

  @override
  String get deskInvIssuerWithdraw => 'Отозвать';

  @override
  String get deskInvIssuerWithdrawTitle => 'Отозвать этот счёт?';

  @override
  String deskInvIssuerWithdrawBody(String payer) {
    return '$payer больше не сможет его оплатить. Ничего не оплачено, поэтому монеты никуда не уходят.';
  }

  @override
  String get deskInvIssuerKeep => 'Оставить';

  @override
  String get deskInvIssuerWithdrawn => 'Счёт отозван.';

  @override
  String get deskInvIssuerRepost => 'Опубликовать снова';

  @override
  String get deskInvIssuerReposted => 'Платёж опубликован снова.';

  @override
  String get deskInvIssuerNodeDown =>
      'Узел не отвечает. Попробуйте снова, когда он будет доступен.';

  @override
  String get deskInvIssuerNotPostedText =>
      'Платёж завершён, но в сети его нет: узел не принял его или был недоступен.';

  @override
  String get deskInvIssuerCancel => 'Отменить платёж';

  @override
  String get deskInvIssuerCancelTitle => 'Отменить этот платёж?';

  @override
  String deskInvIssuerCancelBody(String payer) {
    return 'Он не поступит. Монеты останутся заблокированными в кошельке плательщика $payer, пока платёж не отменят там.';
  }

  @override
  String get deskInvIssuerLate =>
      'После завершения этого счёта пришёл платёж. Он не принят; ничего не изменилось.';

  @override
  String deskInvIssuerPaidText(String payer) {
    return 'Плательщик $payer оплатил счёт. Этот кошелёк завершил платёж и опубликовал его.';
  }

  @override
  String deskInvIssuerWaitingText(String payer) {
    return 'Доставлено через Epicbox. Ничего не оплачено, пока $payer не одобрит.';
  }

  @override
  String get deskInvIssuerCopySlate => 'Копировать ID слейта';

  @override
  String get deskInvIssuerStepIssued => 'Выставлен';

  @override
  String deskInvNoticePaid(String payer, String amount) {
    return 'Плательщик $payer заплатил $amount EPIC.';
  }

  @override
  String deskInvNoticeDeclined(String payer) {
    return 'Плательщик $payer отклонил счёт.';
  }

  @override
  String get deskInvNoticeIssuedExpired =>
      'Выставленный вами счёт истёк неоплаченным.';

  @override
  String deskInvNoticeWithdrawn(String service) {
    return 'Сервис $service отозвал счёт до вашего ответа.';
  }

  @override
  String get deskInvNoticeExpired => 'Счёт истёк до вашего ответа.';

  @override
  String get deskInvNoticeUnknownPayment =>
      'Пришёл платёж по счёту, который это устройство не выставляло. Он сутки хранится на сервере Epicbox: откройте этот кошелёк на другом устройстве, чтобы завершить платёж.';

  @override
  String get deskInvNoticeUnknownAnswer =>
      'Пришёл ответ на платёж, который это устройство не отправляло. Он сутки хранится на сервере Epicbox: откройте этот кошелёк на другом устройстве, чтобы завершить платёж.';

  @override
  String get deskInvPayerWaitingHead => 'Ждут вас';

  @override
  String get deskInvPayerNeedsHead => 'Платежи, требующие действия';

  @override
  String get deskInvPayerReview => 'Проверить';

  @override
  String get deskInvPayerPaidHead => 'Оплаченные';

  @override
  String get deskInvPayerView => 'Открыть';

  @override
  String get deskInvPayerNoMessage => 'Нет сообщения';

  @override
  String get deskInvPayerEmptyTitle => 'Нет ожидающих счетов';

  @override
  String get deskInvPayerEmptyText =>
      'Здесь появляются счета от разрешённых сопряжённых контактов; без одобрения ничего не оплачивается.';

  @override
  String deskInvPayerNotDeliveredTitle(String service) {
    return 'Платёж сервису $service не доставлен';
  }

  @override
  String get deskInvPayerNotDeliveredText =>
      'Он подписан и хранится на этом компьютере; EPIC остаются заблокированными. «Повторить» отправит его снова без повторного одобрения.';

  @override
  String deskInvPayerWithdrawnTitle(String service) {
    return 'Сервис $service отозвал оплаченный вами счёт';
  }

  @override
  String get deskInvPayerWithdrawnText =>
      'Платёж может так и не попасть в блокчейн. Отмените его, чтобы освободить монеты.';

  @override
  String deskInvPayerPastTtlTitle(String service) {
    return 'Платежа сервису $service нет в блокчейне';
  }

  @override
  String get deskInvPayerPastTtlText =>
      'Его срок истёк, и сеть его не видела. Отмените его, чтобы освободить монеты.';

  @override
  String get deskInvPayerSafetyTitle => 'Оплачивайте только ожидаемые счета';

  @override
  String get deskInvPayerSafetyText =>
      'Счёт никогда не добавляет монеты в этот кошелёк. Одобрение счёта отправляет монеты из него.';

  @override
  String deskInvPayerSameBillTitle(String service, String ago) {
    return 'Вы заплатили сервису $service ту же сумму $ago назад';
  }

  @override
  String get deskInvPayerSameBillText =>
      'Убедитесь, что это новый счёт, прежде чем платить.';

  @override
  String deskInvPayerAgoHours(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String deskInvPayerAgoMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get deskInvPayerFee => 'Комиссия';

  @override
  String get deskInvPayerTotal => 'Итого';

  @override
  String get deskInvPayerBalanceAfter => 'Баланс после';

  @override
  String deskInvPayerMessageCaption(String name) {
    return 'Автор сообщения: $name. Этот кошелёк его не проверяет.';
  }

  @override
  String get deskInvPayerPaysTo => 'Получатель';

  @override
  String get deskInvPayerExpires => 'Истекает';

  @override
  String get deskInvPayerLockHeight => 'Высота блокировки';

  @override
  String get deskInvPayerLockNone => 'Нет';

  @override
  String get deskInvPayerReceived => 'Получено';

  @override
  String get deskInvPayerShort => 'Недостаточно доступных EPIC';

  @override
  String deskInvPayerShortText(
    String total,
    String spendable,
    int confirmations,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      confirmations,
      locale: localeName,
      other: 'после $confirmations подтверждения',
      many: 'после $confirmations подтверждений',
      few: 'после $confirmations подтверждений',
      one: 'после $confirmations подтверждения',
    );
    return 'Нужно: $total EPIC; доступно: $spendable EPIC. Монеты на подтверждении учитываются $_temp0.';
  }

  @override
  String get deskInvPayerNodeDownTitle => 'Узел не отвечает';

  @override
  String get deskInvPayerNodeDownText =>
      'Кошелёк не может проверить баланс, поэтому не может заплатить. Одобрить счёт снова можно будет, когда узел ответит; другой узел можно выбрать в разделе «Настройки › Узел».';

  @override
  String get deskInvPayerPaid =>
      'Этот счёт оплачен. По нему больше ничего нельзя заплатить.';

  @override
  String get deskInvPayerDeclinedText =>
      'Вы отклонили этот счёт. Ничего не оплачено.';

  @override
  String get deskInvPayerBack => 'Назад к счетам';

  @override
  String deskInvPayerApproveTitle(String amount, String fee, String service) {
    return 'Заплатить сервису $service $amount EPIC + $fee комиссии?';
  }

  @override
  String deskInvPayerApproveText(String total) {
    return 'Из этого кошелька уйдёт $total EPIC. Введите пароль кошелька, чтобы одобрить.';
  }

  @override
  String get deskInvPayerPassword => 'Пароль кошелька';

  @override
  String get deskInvPayerWrongPassword =>
      'Неверный пароль. Ничего не оплачено.';

  @override
  String get deskInvPayerEnterPassword => 'Введите пароль кошелька.';

  @override
  String get deskInvPayerPay => 'Оплатить';

  @override
  String get deskInvPayerCancel => 'Отмена';

  @override
  String get deskInvPayerClose => 'Закрыть';

  @override
  String get deskInvPayerNodeDownPay => 'Узел не отвечает. Ничего не оплачено.';

  @override
  String get deskInvPayerAlreadyAnswered =>
      'На этот счёт уже ответили. Больше ничего не оплачено.';

  @override
  String get deskInvPayerCannotPay =>
      'Этот счёт нельзя оплатить. Ничего не оплачено.';

  @override
  String get deskInvPayerNotDeliveredToast => 'Подписано, не доставлено';

  @override
  String get deskInvPayerNotDeliveredToastText =>
      'Сервер Epicbox не отвечает. Повторите в разделе «Счета › Оплатить»; повторное одобрение не нужно.';

  @override
  String get deskInvPayerRetryFailed => 'Всё ещё не доставлено';

  @override
  String get deskInvPayerRetryFailedText =>
      'Сервер Epicbox не отвечает. Платёж остаётся подписанным на этом компьютере.';

  @override
  String get deskInvPayerOnItsWay => 'Уже в пути: отменить нельзя.';

  @override
  String get deskInvPayerCannotCheck =>
      'Сейчас нельзя проверить сеть; попробуйте снова, когда узел будет доступен.';

  @override
  String get deskInvPayerCancelled => 'Платёж отменён';

  @override
  String get deskInvPayerDeclined => 'Счёт отклонён. Ничего не оплачено.';

  @override
  String get deskInvPayerLocked =>
      'Этот счёт нельзя оплатить: он заблокирован до более позднего блока. Ничего не оплачено.';

  @override
  String get deskInvPayerRelayDownPay =>
      'Сервер Epicbox не отвечает. Ничего не оплачено.';

  @override
  String get deskInvSetTitle => 'Счета';

  @override
  String get deskInvSetExpiry => 'Срок оплаты';

  @override
  String get deskInvSetExpiryHint =>
      'Как долго можно оплатить выставленный счёт и как долго полученный счёт ждёт ответа. Не больше 48 часов.';

  @override
  String deskInvSetHours(int hours) {
    return '$hours ч';
  }

  @override
  String get deskInvSetReceiveHint =>
      'Попросите сопряжённый контакт заплатить вам или сохраните счёт в файл.';

  @override
  String get helpButton => 'Справка';

  @override
  String get helpSearchHint => 'Поиск по справке';

  @override
  String get helpEnglishOnly => 'Справка пока на английском.';

  @override
  String get helpLanguageLabel => 'Язык справки';

  @override
  String helpNoMatch(String query) {
    return 'Ничего не найдено по запросу «$query»';
  }

  @override
  String helpMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count темы',
      many: '$count тем',
      few: '$count темы',
      one: '$count тема',
    );
    return '$_temp0';
  }

  @override
  String get helpShowHandshake => 'Как это работает';

  @override
  String get helpMoreInSection => 'Ещё в этом разделе';

  @override
  String get sendBalanceAfter => 'Баланс после';

  @override
  String get sendAvailableWhileConfirms => 'Доступно до подтверждения';

  @override
  String get sendSpendableUntilChangeHint =>
      'Сдача вернётся, когда платёж подтвердится.';

  @override
  String serverSwitched(String host) {
    return 'Переключено на $host';
  }

  @override
  String get methodDirect => 'Ссылка';

  @override
  String get methodSendDirectLine =>
      'Кошелёк получателя должен быть открыт. Платёж на адрес .onion идёт через Tor.';

  @override
  String methodArtSpokenLink(String method) {
    return '$method: платёж идёт прямо в кошелёк получателя, который должен быть открыт';
  }

  @override
  String methodArtSpokenQr(String method) {
    return '$method: код передаётся с одного устройства на другое, стоящее рядом';
  }

  @override
  String methodArtSpokenFile(String method) {
    return '$method: передаётся файл платежа, возвращается файл ответа, затем отправитель завершает платёж';
  }

  @override
  String get methodReceiveEpicboxShort =>
      'Поделитесь адресом, чтобы получить платёж.';

  @override
  String get methodReceiveEpicboxMore =>
      'Сервер Epicbox хранит платёж, пока этот кошелёк не откроется.';

  @override
  String get methodReceiveDirectTitle => 'Прямо в этот кошелёк.';

  @override
  String get methodReceiveDirectLine => 'Работает, пока приложение открыто.';

  @override
  String methodLineOverTor(String line) {
    return '$line Через Tor.';
  }

  @override
  String get torNeeds => 'Для «Ссылка · Tor» нужен Tor.';

  @override
  String get torTurnOff => 'Выключить Tor';

  @override
  String get torTurnOffCaption =>
      'Действует на все соединения, а не только на этот платёж.';

  @override
  String get torNotConnectedNotice => 'Tor не подключён.';

  @override
  String get torWaiting => 'Ожидание Tor';

  @override
  String get torWordNotConnected => 'Нет подключения';

  @override
  String get torSettingsLink => 'Настройки Tor';

  @override
  String get torNetworkLabel => 'Сеть Tor';

  @override
  String get torNetworkHint =>
      'Сетевой трафик идёт через сеть Tor. Чтобы получать платежи на адрес Tor, включите «Ссылка · Tor» в разделе «Настройки › Платежи».';

  @override
  String get receiveTabDirect => 'Ссылка';

  @override
  String get receiveDirectNeedsTor => 'Для «Ссылка · Tor» нужен Tor.';

  @override
  String get walletDefaultName => 'Кошелёк';

  @override
  String walletDefaultNameNumbered(int number) {
    return 'Кошелёк $number';
  }

  @override
  String get netStatusOverTor => 'через Tor';

  @override
  String get torWayOver => 'Через Tor';

  @override
  String get torWayWaiting => 'Ожидание Tor';

  @override
  String get torWayNotConnected => 'Tor не подключён.';

  @override
  String sendUsesAllOutputs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Использует все $count выхода · сдача 1 выход',
      many: 'Использует все $count выходов · сдача 1 выход',
      few: 'Использует все $count выхода · сдача 1 выход',
      one: 'Использует все выходы ($count) · сдача 1 выход',
    );
    return '$_temp0';
  }

  @override
  String get deskErrSomethingWrong => 'Что-то пошло не так';

  @override
  String get deskErrWrongPassword => 'Неверный пароль';

  @override
  String get deskErrPhraseInvalid => 'Неверная фраза восстановления';

  @override
  String get deskErrWalletExists => 'Такой кошелёк уже есть';

  @override
  String get deskErrWalletNotFound => 'Кошелёк не найден';

  @override
  String get deskErrNodeNotAnswering => 'Узел не отвечает';

  @override
  String get deskErrNotEnoughFunds => 'Недостаточно EPIC';

  @override
  String get deskErrNotTxFile => 'Это не файл платежа для этого кошелька';

  @override
  String get deskErrEpicboxUnreachable => 'Сервер Epicbox недоступен';

  @override
  String get deskErrNotHttpAddress => 'Это не адрес http(s)';

  @override
  String get deskErrPlainHttp => 'Обычный HTTP не подтверждён';

  @override
  String get deskErrNotOnion => 'Это не адрес .onion';

  @override
  String get deskErrTorNotConnected => 'Tor не подключён';

  @override
  String get deskErrOnionUnreachable =>
      'Кошелёк получателя недоступен через Tor. Epicbox доставляет платёж, даже когда кошелёк не в сети';

  @override
  String get deskErrWalletBusy => 'Кошелёк занят. Повторите чуть позже.';

  @override
  String get deskErrDbDamaged => 'База данных кошелька повреждена';

  @override
  String get deskErrPaymentExpired => 'Срок платежа истёк';

  @override
  String get deskErrInvoiceNotFound => 'Счёт не найден';

  @override
  String get deskErrAmountMismatch => 'Сумма не совпадает со счётом';

  @override
  String get deskErrInvoicePaid => 'Счёт уже оплачен';

  @override
  String get deskErrInvoiceLocked =>
      'Счёт заблокирован до более позднего блока';

  @override
  String get deskErrInvoiceChanged => 'Счёт изменился';

  @override
  String get deskErrNotAccepted => 'Не принято';

  @override
  String deskErrNotAcceptedDetail(String detail) {
    return 'Не принято: $detail';
  }

  @override
  String get deskErrDisk => 'Ошибка диска';

  @override
  String deskErrDiskDetail(String detail) {
    return 'Ошибка диска: $detail';
  }

  @override
  String get deskErrTorMissing => 'Tor не входит в эту сборку';

  @override
  String get deskErrTorNetwork => 'Не удаётся подключиться к сети Tor';

  @override
  String get deskErrTorClock => 'Часы компьютера идут неверно';

  @override
  String get deskErrOnionNotPublished => 'Адрес .onion не опубликован';

  @override
  String get deskErrTorStart => 'Tor не запустился';

  @override
  String get deskErrTorStopped => 'Tor остановился';

  @override
  String get deskErrScanRunning => 'Сканирование уже идёт.';

  @override
  String get deskErrCancelRefused =>
      'Не отменено: этот платёж уже есть у узла.';

  @override
  String get deskErrWalletLocked => 'Кошелёк заблокирован';

  @override
  String get deskErrWalletLocking => 'Кошелёк блокируется';

  @override
  String deskErrDbDamagedDetail(String detail) {
    return 'База данных кошелька повреждена. $detail';
  }

  @override
  String deskErrWalletClosed(String detail) {
    return 'Кошелёк закрыт: $detail. Разблокируйте его снова.';
  }

  @override
  String deskErrNotChanged(String detail) {
    return 'Не изменено: $detail';
  }

  @override
  String deskErrPasswordShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не меньше $count символа',
      many: 'Не меньше $count символов',
      few: 'Не меньше $count символов',
      one: 'Не меньше $count символа',
    );
    return '$_temp0';
  }

  @override
  String get deskErrWalletNotListed => 'Кошелька нет в списке';

  @override
  String get deskErrUpdateApp => 'Чтобы изменить список, обновите приложение';

  @override
  String get deskErrListNotChanged => 'Список кошельков не изменён';

  @override
  String get deskErrOpenToDelete => 'Чтобы удалить кошелёк, откройте его';

  @override
  String get deskErrEnterPassword => 'Введите пароль';

  @override
  String get deskErrFolderNotFound => 'Папка кошелька не найдена';

  @override
  String deskErrAlreadyHere(String name) {
    return 'Этот кошелёк уже добавлен: $name';
  }

  @override
  String get deskErrTestNet =>
      'Это тестовый кошелёк, его нельзя импортировать.';

  @override
  String get deskErrWalletInApp => 'Этот кошелёк уже есть в приложении.';

  @override
  String get deskErrWalletNotFoundSearch =>
      'Кошелёк не найден. Повторите поиск.';

  @override
  String get deskErrEnterOldPassword => 'Введите старый пароль';

  @override
  String deskErrOldPasswordShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Старый пароль слишком короткий. Придумайте новый, не короче $count символа.',
      many:
          'Старый пароль слишком короткий. Придумайте новый, не короче $count символов.',
      few:
          'Старый пароль слишком короткий. Придумайте новый, не короче $count символов.',
      one:
          'Старый пароль слишком короткий. Придумайте новый, не короче $count символа.',
    );
    return '$_temp0';
  }

  @override
  String get deskErrSeedUnreadable => 'Не удалось прочитать файл wallet.seed';

  @override
  String get deskErrNotSeedFile => 'Это не файл wallet.seed';

  @override
  String deskErrAlreadyInApp(String name) {
    return 'Уже есть в приложении как $name';
  }

  @override
  String get deskErrWrongOldPassword => 'Неверный старый пароль';

  @override
  String get deskErrListNotSaved => 'Список кошельков не сохранён';

  @override
  String get deskErrProofSeedRead => 'Фраза восстановления прочитана';

  @override
  String get deskErrProofWalletCreated => 'Кошелёк создан';

  @override
  String deskErrProofContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count контакта',
      many: 'Добавлено $count контактов',
      few: 'Добавлено $count контакта',
      one: 'Добавлен $count контакт',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofNode(String name) {
    return 'Узел $name добавлен в список узлов';
  }

  @override
  String get deskErrProofFolderUnchanged => 'Старая папка не изменена';

  @override
  String get deskErrProofFolderChanged =>
      'Старая папка изменена другой программой';

  @override
  String deskErrProofHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'История: $count транзакции',
      many: 'История: $count транзакций',
      few: 'История: $count транзакции',
      one: 'История: $count транзакция',
    );
    return '$_temp0';
  }

  @override
  String get deskErrProofHistoryAlready => 'История уже импортирована';

  @override
  String get deskErrProofHistoryNone =>
      'В старой папке нет истории; баланс восстановит сканирование';

  @override
  String get deskErrProofHistoryOld =>
      'История в старом формате базы данных не читается; баланс восстановит сканирование';

  @override
  String get deskErrProofHistoryBusy =>
      'История не импортирована: старый кошелёк запущен. Она будет импортирована при следующей разблокировке';

  @override
  String get deskErrProofHistoryOther =>
      'История не импортирована: она относится к другому кошельку';

  @override
  String get deskErrProofHistoryUnreadable =>
      'История не импортирована: не удалось прочитать старую базу данных; баланс восстановит сканирование';

  @override
  String get deskErrNodeNoAnswer => 'Узел не ответил';

  @override
  String get deskErrNotPosted => 'Не опубликовано';

  @override
  String get deskErrNotEpicboxAddress => 'Это не адрес Epicbox';

  @override
  String get deskErrFileNotSaved =>
      'Файл не сохранён. Платёж ждёт в «Активности»; отмените его там, чтобы освободить монеты.';

  @override
  String get deskErrTorOffSend =>
      'Tor выключен. Чтобы отправить на адрес .onion, включите Tor.';

  @override
  String get deskErrTorConnecting =>
      'Tor ещё подключается. Повторите чуть позже.';

  @override
  String get deskErrRecipientNoAnswer =>
      'Кошелёк получателя не ответил или отказал.';

  @override
  String get deskErrRecipientNoAnswerWaits =>
      'Кошелёк получателя не ответил или не принял платёж. Платёж ждёт в «Активности»; отмените его там, чтобы освободить монеты.';

  @override
  String get deskErrNotDelivered =>
      'Не доставлено. Платёж ждёт в «Активности»; отмените его там, чтобы освободить монеты.';

  @override
  String get deskErrInterruptedLock =>
      'Прервано блокировкой. Возможно, платёж ушёл: после разблокировки проверьте «Активность».';

  @override
  String deskErrStoredWaits(String detail) {
    return '$detail. Платёж ждёт в «Активности»; отмените его там, чтобы освободить монеты.';
  }

  @override
  String get deskErrNodeRefused =>
      'Оба кошелька подписали, но узел не принял платёж. Отмените его в «Активности», чтобы освободить монеты.';

  @override
  String get deskErrFileNotReadable => 'Файл не читается';

  @override
  String get deskErrNotTxFile2 => 'Это не файл платежа';

  @override
  String get deskErrResponseNotSaved => 'Файл ответа не сохранён';

  @override
  String get deskErrCannotCancel => 'Этот платёж нельзя отменить';

  @override
  String get deskErrNoLocalNode => 'В этой сборке нет локального узла';

  @override
  String get deskErrLocalNodeStopped => 'Локальный узел остановлен';

  @override
  String get deskErrNotChangedLocked => 'Не изменено: кошелёк был заблокирован';

  @override
  String deskErrLocalNodeNotStarted(String detail) {
    return 'Локальный узел не запущен: $detail';
  }

  @override
  String get deskErrUnknown => 'неизвестная ошибка';

  @override
  String get deskErrNotServerName => 'Это не имя сервера';

  @override
  String deskErrPortInUse(int port) {
    return 'Порт $port занят';
  }

  @override
  String deskErrPortUnavailable(int port) {
    return 'Порт $port недоступен';
  }

  @override
  String get deskErrStoppedWithError => 'Остановлен с ошибкой';

  @override
  String get deskErrPasswordNotChanged =>
      'Пароль не изменён. Кошелёк по-прежнему открывается текущим паролем.';

  @override
  String get deskErrHistOtherWallet => 'Данные другого кошелька';

  @override
  String get deskErrHistOtherChain => 'Не та сеть';

  @override
  String get deskErrHistNotOurs => 'Это не файл данных кошелька';

  @override
  String get deskErrHistNewer => 'Файл новее';

  @override
  String get deskErrHistDamaged => 'Файл повреждён';

  @override
  String get deskErrOldGui => 'Старый Epic Wallet';

  @override
  String get deskErrOldCli => 'Программа epic';

  @override
  String get deskErrOldPicked => 'Выбранные папки';

  @override
  String get deskErrHistTooLarge =>
      'Для файла данных кошелька он слишком большой.';

  @override
  String get deskErrHistChains => 'Файл из другой сети.';

  @override
  String get deskErrHistOtherWalletText =>
      'Файл экспортирован из кошелька с другой фразой восстановления.';

  @override
  String get deskErrHistNewerText =>
      'Этот файл создан более новой версией приложения. Обновите приложение, затем импортируйте его.';

  @override
  String get deskErrHistDamagedText => 'Файл неполный или был изменён.';

  @override
  String get deskErrHistNotOursText => 'Файл создан не в BT Wallet.';

  @override
  String get deskDataHttpEnter => 'Введите адрес получателя';

  @override
  String get deskDataHttpScheme => 'Начните с https:// или http://';

  @override
  String get deskDataHttpOnion => 'Для адресов .onion нужен Tor';

  @override
  String get deskDataHttpNot => 'Это не адрес http(s)';

  @override
  String get deskDataHttpPort => 'Порт должен быть от 1 до 65535';

  @override
  String get deskDataUpdTimeout => 'Сервер обновлений не ответил.';

  @override
  String get deskDataUpdUnreachable =>
      'Не удалось связаться с сервером обновлений.';

  @override
  String deskDataUpdStatus(int status) {
    return 'Ошибка сервера обновлений ($status).';
  }

  @override
  String get deskDataUpdNone =>
      'Сведений об обновлениях для настольной версии пока нет.';

  @override
  String get deskNodeBehind => 'Отстаёт';

  @override
  String get deskNodeNotAnswering => 'Не отвечает';

  @override
  String get deskNodeChecking => 'Проверка';

  @override
  String get deskNodeStarting => 'Запуск';

  @override
  String get deskNodeStalled => 'Застрял';

  @override
  String get deskNodeFailed => 'Ошибка';

  @override
  String get deskNodeStopped => 'Остановлен';

  @override
  String get deskNodeMarkerNoAnswer => 'нет ответа';

  @override
  String deskNodeMarkerBehind(String count) {
    return 'отстаёт на $count';
  }

  @override
  String get deskNodeMarkerStarting => 'запуск';

  @override
  String get deskNodeMarkerStalled => 'застрял';

  @override
  String get deskNodeMarkerFailed => 'ошибка';

  @override
  String get deskNodeMarkerStopped => 'остановлен';

  @override
  String deskNodeHostSince(String host, String time) {
    return '$host · с $time';
  }

  @override
  String get deskNodeNotAnsweringLine => 'Узел не отвечает.';

  @override
  String deskNodeLatency(String ms) {
    return '$ms мс';
  }

  @override
  String deskNodeLatencyOverTor(String ms) {
    return '$ms мс через Tor';
  }

  @override
  String deskNodeNewerOut(String version) {
    return 'вышла версия $version';
  }

  @override
  String get deskNodeBehindLine => 'Отстаёт от сети; догоняет.';

  @override
  String deskNodeHeightOf(String height, String total) {
    return '$height из $total';
  }

  @override
  String get deskNodeAtTip => 'синхронизирован';

  @override
  String get deskNodeLocal => 'Локальный узел';

  @override
  String get deskNodeConnectingPeers => 'Подключение к пирам';

  @override
  String deskNodeUsingUntilSynced(String host) {
    return 'Пока он не синхронизирован, используется $host.';
  }

  @override
  String get deskNodeNothingUntilSynced =>
      'Пока он не синхронизирован, отправить ничего нельзя.';

  @override
  String deskNodePeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пира',
      many: '$count пиров',
      few: '$count пира',
      one: '$count пир',
    );
    return '$_temp0';
  }

  @override
  String deskNodeRunning(String duration) {
    return 'работает $duration';
  }

  @override
  String deskNodeStillUsing(String host) {
    return 'Пока используется $host; скоро его заменит локальный узел.';
  }

  @override
  String get deskNodeNoProgress =>
      'Нет прогресса 5 мин. Один перезапуск уже был.';

  @override
  String deskNodeUsingMeanwhile(String host) {
    return 'Пока используется $host.';
  }

  @override
  String get deskNodeStartIt => 'Запустите его в разделе «Настройки › Узел».';

  @override
  String deskNodeFailPort(String port) {
    return 'порт $port занят другой программой';
  }

  @override
  String get deskNodeFailDisk => 'недостаточно места на диске';

  @override
  String get deskNodeFailMissing => 'программа узла не найдена';

  @override
  String get deskNodeFailExited => 'программа узла остановилась';

  @override
  String deskNodeFailExitedCode(String code) {
    return 'программа узла остановилась (код выхода $code)';
  }

  @override
  String get deskNodeFailDefault => 'узел не запустился';

  @override
  String get deskNodeStageWaiting => 'подключение к пирам';

  @override
  String get deskNodeStageHeaders => 'заголовки';

  @override
  String get deskNodeStageChainDownload => 'загрузка состояния блокчейна';

  @override
  String get deskNodeStageKernels => 'проверка блокчейна';

  @override
  String get deskNodeStageRangeProofs => 'проверка доказательств диапазона';

  @override
  String get deskNodeStageProcessing => 'обработка состояния блокчейна';

  @override
  String get deskNodeStageBlocks => 'блоки';

  @override
  String get deskNodeStageCompacting => 'сжатие';

  @override
  String get deskNodeStageStopping => 'остановка';

  @override
  String get deskNodeStageSyncing => 'синхронизация';

  @override
  String get deskNodeLineWaiting => 'Подключение к пирам';

  @override
  String deskNodeLineHeaders(String done, String total) {
    return 'Заголовки · $done из $total';
  }

  @override
  String get deskNodeLineHeadersBare => 'Заголовки';

  @override
  String deskNodeLineChain(String done, String total) {
    return 'Состояние блокчейна · $done из $total ГБ';
  }

  @override
  String get deskNodeLineChainBare => 'Состояние блокчейна';

  @override
  String deskNodeLineKernels(String done, String total) {
    return 'Проверка блокчейна · $done из $total млн';
  }

  @override
  String get deskNodeLineKernelsBare => 'Проверка блокчейна';

  @override
  String deskNodeLineRangeProofs(String done, String total) {
    return 'Проверка доказательств диапазона · $done из $total млн';
  }

  @override
  String get deskNodeLineRangeProofsBare => 'Проверка доказательств диапазона';

  @override
  String get deskNodeLineProcessing => 'Обработка состояния блокчейна';

  @override
  String deskNodeLineBlocks(String done, String total) {
    return 'Блоки · $done из $total';
  }

  @override
  String get deskNodeLineBlocksBare => 'Блоки';

  @override
  String get deskNodeLineCompacting => 'Сжатие данных блокчейна';

  @override
  String get deskNodeLineStopping => 'Остановка…';

  @override
  String get deskNodeLineSyncing => 'Синхронизация';

  @override
  String deskNodeDurationHm(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String deskNodeDurationM(int minutes) {
    return '$minutes мин';
  }

  @override
  String get deskTorNetworkLabel => 'Сеть Tor';

  @override
  String get deskTorNetworkHint => 'Сетевой трафик идёт через сеть Tor.';

  @override
  String get deskTorNodeOver => 'Через Tor';

  @override
  String get deskTorNodeNotEncrypted => 'После Tor без шифрования';

  @override
  String get deskTorNodeWaits => 'Ждёт подключения Tor.';

  @override
  String get deskRecvTitle => 'Получить';

  @override
  String get deskRecvReceiving => 'Приём';

  @override
  String deskRecvTurnOnFailed(String method) {
    return '$method: не удалось включить';
  }

  @override
  String deskRecvTurnOffFailed(String method) {
    return '$method: не удалось выключить';
  }

  @override
  String get deskRecvOtherWays => 'Другие способы приёма';

  @override
  String get deskRecvSettings => 'Настройки';

  @override
  String get deskRecvTorNotConnected => 'Tor не подключён.';

  @override
  String get deskRecvTorStarting => 'Tor запускается.';

  @override
  String get deskRecvTorDownText =>
      'Tor не удалось подключить. Повторите попытку или выключите Tor.';

  @override
  String get deskRecvTorStartingText =>
      'Адреса станут доступны, когда Tor подключится.';

  @override
  String get deskRecvTryAgain => 'Повторить';

  @override
  String get deskRecvTagPaused => 'Приостановлен';

  @override
  String get deskRecvTagStarting => 'Запуск';

  @override
  String get deskRecvTagNotReachable => 'Недоступен';

  @override
  String get deskRecvAddressUnreadable =>
      'Не удалось прочитать адрес. Откройте «Получить» снова чуть позже.';

  @override
  String get deskRecvEpicboxAddress => 'Старый адрес Epicbox';

  @override
  String get deskRecvCopyEpicbox => 'Копировать адрес Epicbox';

  @override
  String get deskRecvEpicboxIntro => 'Поделитесь им, чтобы получить платёж.';

  @override
  String get deskRecvCheckSix =>
      'Читая его вслух, сверьте первые шесть и последние шесть символов.';

  @override
  String get deskRecvHttpAddress => 'Адрес «Ссылка · HTTP»';

  @override
  String get deskRecvCopyHttp => 'Копировать адрес «Ссылка · HTTP»';

  @override
  String get deskRecvHttpIntro =>
      'Для кошельков в локальной сети, пока этот кошелёк открыт.';

  @override
  String get deskRecvDirectTor => 'Адрес «Ссылка · Tor»';

  @override
  String get deskRecvTorAddress => 'Адрес «Ссылка · Tor»';

  @override
  String get deskRecvCopyTor => 'Копировать адрес Tor';

  @override
  String get deskRecvTorOnion =>
      'Некоторые кошельки показывают адрес без .onion; это один и тот же адрес.';

  @override
  String get deskRecvFiles => 'Файлы платежей';

  @override
  String get deskRecvSignTitle => 'Подписать файл платежа';

  @override
  String get deskRecvOpen => 'Открыть';

  @override
  String get deskRecvFinalizeTitle => 'Завершить по файлу ответа';

  @override
  String deskRecvSwitchLabel(String title) {
    return '$title, приём';
  }

  @override
  String get deskSendStrategySmallest => 'Наименьшие';

  @override
  String get deskSendStrategyAll => 'Все';

  @override
  String get deskSendBalanceAfter => 'Баланс после';

  @override
  String get deskSendSpendableWhile => 'Доступно до подтверждения';

  @override
  String deskSendSplitLine(int outputs, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      outputs,
      locale: localeName,
      other: 'Сдача делится на $outputs выхода (+$fee EPIC комиссии)',
      many: 'Сдача делится на $outputs выходов (+$fee EPIC комиссии)',
      few: 'Сдача делится на $outputs выхода (+$fee EPIC комиссии)',
      one: 'Сдача делится на $outputs выход (+$fee EPIC комиссии)',
    );
    return '$_temp0';
  }

  @override
  String deskSendSplitWhy(int outputs, String each) {
    String _temp0 = intl.Intl.pluralLogic(
      outputs,
      locale: localeName,
      other:
          'Чтобы следующий платёж не ждал подтверждения этого. Сдача вернётся $outputs выхода примерно по $each EPIC, а не одним.',
      many:
          'Чтобы следующий платёж не ждал подтверждения этого. Сдача вернётся $outputs выходами примерно по $each EPIC, а не одним.',
      few:
          'Чтобы следующий платёж не ждал подтверждения этого. Сдача вернётся $outputs выходами примерно по $each EPIC, а не одним.',
      one:
          'Чтобы следующий платёж не ждал подтверждения этого. Сдача вернётся $outputs выходом примерно по $each EPIC, а не одним.',
    );
    return '$_temp0';
  }

  @override
  String get deskSendSplitWhyLabel => 'Почему сдача делится';

  @override
  String deskSendLockNoChange(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Без сдачи: $count выхода потрачено без остатка, ничего не ждёт.',
      many: 'Без сдачи: $count выходов потрачено без остатка, ничего не ждёт.',
      few: 'Без сдачи: $count выхода потрачены без остатка, ничего не ждёт.',
      one: 'Без сдачи: $count выход потрачен без остатка, ничего не ждёт.',
    );
    return '$_temp0';
  }

  @override
  String deskSendLockAll(int count, String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'до $blocks подтверждения',
      many: 'до $blocks подтверждений',
      few: 'до $blocks подтверждений',
      one: 'до $blocks подтверждения',
    );
    String _temp1 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'до $blocks подтверждения',
      many: 'до $blocks подтверждений',
      few: 'до $blocks подтверждений',
      one: 'до $blocks подтверждения',
    );
    String _temp2 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'до $blocks подтверждения',
      many: 'до $blocks подтверждений',
      few: 'до $blocks подтверждений',
      one: 'до $blocks подтверждения',
    );
    String _temp3 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'до $blocks подтверждения',
      many: 'до $blocks подтверждений',
      few: 'до $blocks подтверждений',
      one: 'до $blocks подтверждения',
    );
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Заблокировано всё: $count выхода, $amount EPIC, $_temp0.',
      many: 'Заблокировано всё: $count выходов, $amount EPIC, $_temp1.',
      few: 'Заблокировано всё: $count выхода, $amount EPIC, $_temp2.',
      one: 'Заблокировано всё: $count выход, $amount EPIC, $_temp3.',
    );
    return '$_temp4';
  }

  @override
  String deskSendLockSome(int count, String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'до $blocks подтверждения',
      many: 'до $blocks подтверждений',
      few: 'до $blocks подтверждений',
      one: 'до $blocks подтверждения',
    );
    String _temp1 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'до $blocks подтверждения',
      many: 'до $blocks подтверждений',
      few: 'до $blocks подтверждений',
      one: 'до $blocks подтверждения',
    );
    String _temp2 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'до $blocks подтверждения',
      many: 'до $blocks подтверждений',
      few: 'до $blocks подтверждений',
      one: 'до $blocks подтверждения',
    );
    String _temp3 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'до $blocks подтверждения',
      many: 'до $blocks подтверждений',
      few: 'до $blocks подтверждений',
      one: 'до $blocks подтверждения',
    );
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Заблокировано $count выхода, $amount EPIC, $_temp0.',
      many: 'Заблокировано $count выходов, $amount EPIC, $_temp1.',
      few: 'Заблокированы $count выхода, $amount EPIC, $_temp2.',
      one: 'Заблокирован $count выход, $amount EPIC, $_temp3.',
    );
    return '$_temp4';
  }

  @override
  String deskSendStrategyLine(int count, String strategy) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Стратегия для этого платежа: $strategy · $count выхода.',
      many: 'Стратегия для этого платежа: $strategy · $count выходов.',
      few: 'Стратегия для этого платежа: $strategy · $count выхода.',
      one: 'Стратегия для этого платежа: $strategy · $count выход.',
    );
    return '$_temp0';
  }

  @override
  String deskSendReviewSplit(int outputs, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      outputs,
      locale: localeName,
      other: 'Сдача делится на $outputs выхода (+$fee EPIC).',
      many: 'Сдача делится на $outputs выходов (+$fee EPIC).',
      few: 'Сдача делится на $outputs выхода (+$fee EPIC).',
      one: 'Сдача делится на $outputs выход (+$fee EPIC).',
    );
    return '$_temp0';
  }

  @override
  String deskSendReviewSetAsideNone(String locked) {
    return '$locked EPIC уходит целиком; ничего не откладывается.';
  }

  @override
  String deskSendReviewSetAsideAll(String locked, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '($blocks блока)',
      many: '($blocks блоков)',
      few: '($blocks блока)',
      one: '($blocks блок)',
    );
    return 'Всё: $locked EPIC отложено до подтверждения этого платежа $_temp0. Ничего не остаётся доступным.';
  }

  @override
  String deskSendReviewSetAsideEverything(String locked, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '($blocks блока)',
      many: '($blocks блоков)',
      few: '($blocks блока)',
      one: '($blocks блок)',
    );
    return '$locked EPIC отложено до подтверждения этого платежа $_temp0. До тех пор больше ничего не доступно.';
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
      other: '($blocks блока)',
      many: '($blocks блоков)',
      few: '($blocks блока)',
      one: '($blocks блок)',
    );
    return '$locked EPIC отложено до подтверждения этого платежа $_temp0. $spendable EPIC остаётся доступным.';
  }

  @override
  String get deskSendFactLocks => 'Блокирует';

  @override
  String get deskSendFactStrategy => 'Стратегия';

  @override
  String deskSendFactStrategyValue(String strategy) {
    return '$strategy выходы, для этого платежа';
  }

  @override
  String get deskSendAdvSmallest => '· Наименьшие выходы';

  @override
  String get deskSendAdvSmallestNoSplit =>
      '· Наименьшие выходы, сдача не делится';

  @override
  String get deskSendAdvAll => '· Все выходы';

  @override
  String get deskSendAdvAllNoSplit => '· Все выходы, сдача не делится';

  @override
  String get deskSendAdvanced => 'Параметры отправки';

  @override
  String get deskSendAdvStrategy => 'Стратегия для этого платежа';

  @override
  String get deskSendAdvSmallestText =>
      'Тратит наименьшие выходы, которых хватает на сумму; остальное остаётся доступным.';

  @override
  String get deskSendAdvAllText =>
      'Тратит все доступные выходы и возвращает один выход сдачи. Всё заблокировано до подтверждения; потом выходов меньше и они крупнее.';

  @override
  String get deskSendDefaultTag => 'по умолчанию';

  @override
  String get deskSendAdvAllNote =>
      'При отправке всего баланса тратятся все выходы.';

  @override
  String get deskSendAdvSplit => 'Делить сдачу';

  @override
  String get deskSendAdvSplitText =>
      'Возвращает сдачу несколькими выходами, если их осталось бы мало, чтобы следующий платёж не ждал.';

  @override
  String get deskSendAdvDefaults =>
      'Только для этого платежа. Значения по умолчанию: ';

  @override
  String get deskSendAdvOutputsLink => 'Выходы';

  @override
  String get deskSendPickNone => 'Контактов пока нет';

  @override
  String get deskSendPickNoneText =>
      'Сохраните получателей в «Контактах» и выбирайте их здесь.';

  @override
  String get deskSendPickOpen => 'Открыть контакты';

  @override
  String deskSendPickNoMatch(String query) {
    return 'Нет контактов по запросу «$query».';
  }

  @override
  String get deskSendPickTitle => 'Выбор контакта';

  @override
  String get deskSendPickDesc => 'Адрес подставится в поле получателя.';

  @override
  String get deskSendPickSearch => 'Поиск контактов';

  @override
  String get deskSendTitle => 'Отправить';

  @override
  String get deskSendErrNoAddress => 'Укажите адрес получателя.';

  @override
  String get deskSendErrEpicbox => 'Это недействительный адрес Epicbox.';

  @override
  String get deskSendErrOwn => 'Это собственный адрес кошелька.';

  @override
  String get deskSendNoAnswer => 'Получатель не ответил. Ничего не отправлено.';

  @override
  String get deskSendTorOnFailed => 'Tor не включён';

  @override
  String get deskSendTorOffFailed => 'Tor не выключен';

  @override
  String get deskSendEpicboxOnFailed => 'Epicbox не включён';

  @override
  String get deskSendNothingSpendable => 'Нет доступных монет для отправки.';

  @override
  String get deskSendAllFailed =>
      'Не удалось посчитать, сколько можно отправить. Повторите чуть позже.';

  @override
  String get deskSendErrAmountEnter => 'Введите сумму.';

  @override
  String get deskSendErrAmountDecimals =>
      'У EPIC не больше 8 знаков после запятой.';

  @override
  String get deskSendErrAmountZero => 'Сумма должна быть больше 0.';

  @override
  String get deskSendErrAmountMore => 'Больше доступного баланса.';

  @override
  String get deskSendFileReadyTitle => 'Файл платежа готов';

  @override
  String get deskSendFileReadyText =>
      'Передайте этот файл получателю, затем завершите платёж по файлу ответа, который вернётся.';

  @override
  String get deskSendFinalize => 'Завершить';

  @override
  String get deskSendNewSend => 'Отправить ещё';

  @override
  String get deskSendNodeNotSynced => 'Узел не синхронизирован';

  @override
  String get deskSendNodeSyncing =>
      'Отправка станет возможна, когда узел синхронизируется.';

  @override
  String get deskSendTorBlocked => 'Tor не подключён';

  @override
  String get deskSendTorBlockedText =>
      'Ничего не отправится, пока Tor не подключится или пока его не выключат.';

  @override
  String get deskSendTorStarting => 'Tor запускается';

  @override
  String get deskSendTorStartingText => 'Отправка ждёт Tor.';

  @override
  String get deskSendEpicboxOff => 'Epicbox выключен';

  @override
  String deskSendEpicboxOffTab(String method) {
    return 'Включите старый адрес Epicbox, чтобы отправлять через Epicbox, или используйте «$method».';
  }

  @override
  String get deskSendEpicboxTurnOn => 'Включить старый адрес Epicbox';

  @override
  String get deskSendDoneViaEpicbox =>
      'Передано в Epicbox. Завершится, когда получатель ответит.';

  @override
  String get deskSendViewTx => 'Открыть в «Активности»';

  @override
  String get deskSendFailedTitle => 'Отправка не удалась';

  @override
  String get deskSendReviewAgain => 'Проверить снова';

  @override
  String get deskSendTo => 'Кому';

  @override
  String get deskSendToHelp =>
      'Вставьте адрес или платёжную ссылку либо введите имя контакта.';

  @override
  String get deskSendToHint => 'Адрес, платёжная ссылка или контакт';

  @override
  String get deskSendToSem => 'Получатель';

  @override
  String get deskSendClearTo => 'Очистить получателя';

  @override
  String get deskSendContacts => 'Контакты';

  @override
  String get deskSendNeedsTor => 'Для «Ссылка · Tor» нужен Tor';

  @override
  String get deskSendNeedsTorText => 'Адрес .onion доступен только через Tor.';

  @override
  String get deskSendNoTorBuild => 'В этой сборке нет Tor.';

  @override
  String get deskSendTurnOnTor => 'Включить Tor';

  @override
  String get deskSendHttpClearnet =>
      '«Ссылка · HTTP» работает напрямую, без Tor.';

  @override
  String get deskSendClear => 'Очистить';

  @override
  String get deskSendAmount => 'Сумма';

  @override
  String get deskSendAvailableNone => 'Доступно —';

  @override
  String deskSendAvailable(String amount) {
    return 'Доступно $amount EPIC';
  }

  @override
  String get deskSendAmountSem => 'Сумма в EPIC';

  @override
  String get deskSendAllButton => 'Макс.';

  @override
  String get deskSendConfirmingHidden =>
      'Часть баланса ещё подтверждается, её пока нельзя отправить.';

  @override
  String deskSendConfirming(String amount) {
    return '$amount EPIC ещё на подтверждении: отправить их пока нельзя.';
  }

  @override
  String get deskSendMessage => 'Сообщение';

  @override
  String get deskSendMessageHelp => 'Получатель его увидит.';

  @override
  String get deskSendHintSent => 'Отправлено.';

  @override
  String get deskSendHintNode => 'Ожидание синхронизации узла.';

  @override
  String get deskSendHintEpicbox => 'Ожидание подключения Epicbox.';

  @override
  String get deskSendHintTorWait => 'Ожидание подключения Tor.';

  @override
  String get deskSendHintTorBlocked =>
      'Повторите подключение Tor или выключите его.';

  @override
  String get deskSendHintNeedsTor =>
      'Чтобы отправить на адрес .onion, включите Tor.';

  @override
  String get deskSendHintFix => 'Исправьте отмеченные поля.';

  @override
  String get deskSendHintChecking => 'Расчёт комиссии для этой суммы.';

  @override
  String get deskSendHintDefault => 'Ничего не отправится до проверки.';

  @override
  String get deskSendReviewWaitTor => 'Ожидание Tor';

  @override
  String get deskSendReviewTorOff => 'Tor не подключён';

  @override
  String get deskSendReview => 'Проверить';

  @override
  String get deskSendSummary => 'Итог';

  @override
  String get deskSendNetworkFee => 'Комиссия сети';

  @override
  String get deskSendTotal => 'Итого';

  @override
  String get deskSendUpdating => 'Баланс обновляется, пока кошелёк сканирует.';

  @override
  String get deskSendFileLine1 => 'Соединение не нужно.';

  @override
  String get deskSendMatching => 'Подходящие контакты';

  @override
  String deskSendMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Подходят $count контакта',
      many: 'Подходят $count контактов',
      few: 'Подходят $count контакта',
      one: 'Подходит $count контакт',
    );
    return '$_temp0';
  }

  @override
  String get deskSendWrongPassword => 'Неверный пароль.';

  @override
  String get deskSendNotConfirmed =>
      'Не подтверждено. Проверьте «Активность», прежде чем отправлять снова.';

  @override
  String get deskSendViaEpicbox => 'Epicbox (получатель может быть не в сети)';

  @override
  String get deskSendViaDirect =>
      'Ссылка · HTTP (кошелёк получателя должен быть открыт)';

  @override
  String get deskSendViaTor =>
      'Ссылка · Tor (кошелёк получателя должен быть открыт)';

  @override
  String get deskSendViaFile => 'Файл платежа';

  @override
  String deskSendUsesAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Использует все $count выхода · сдача 1 выход',
      many: 'Использует все $count выходов · сдача 1 выход',
      few: 'Использует все $count выхода · сдача 1 выход',
      one: 'Использует свой $count выход · сдача 1 выход',
    );
    return '$_temp0';
  }

  @override
  String get deskSendReviewTitle => 'Проверка и отправка';

  @override
  String get deskSendReviewDesc => 'После публикации платёж нельзя отменить.';

  @override
  String get deskSendFactTo => 'Кому';

  @override
  String get deskSendCheckChars =>
      'Сверьте выделенные символы с тем, что дал получатель.';

  @override
  String get deskSendFactMessage => 'Сообщение';

  @override
  String get deskSendPassword => 'Пароль';

  @override
  String get deskSendBusyFile => 'Создание файла.';

  @override
  String get deskSendBusyTor =>
      'Связь с кошельком получателя через Tor… Это может занять время. Не закрывайте приложение.';

  @override
  String get deskSendBusy =>
      'Отправка. Это может занять несколько секунд; не закрывайте окно.';

  @override
  String get deskSendBack => 'Назад';

  @override
  String get deskSendSending => 'Отправка';

  @override
  String deskSendConfirm(String amount) {
    return 'Отправить $amount EPIC';
  }

  @override
  String deskSendEpicboxSwitched(String domain) {
    return 'Переключено на $domain';
  }

  @override
  String get deskFinOpenFolder => 'Открыть папку';

  @override
  String get deskFinFolderNotOpened => 'Папка не открыта';

  @override
  String get deskFinWrongType => 'Это не файл ответа';

  @override
  String get deskFinWrongTypeText =>
      'Этот файл не является файлом ответа. Выберите файл, который вернул получатель.';

  @override
  String get deskFinUnreadable => 'Файл не читается';

  @override
  String get deskFinUnreadableText =>
      'Не удалось прочитать файл. Возможно, он повреждён или ещё копируется.';

  @override
  String get deskFinFailed => 'Не удалось завершить';

  @override
  String get deskFinFailedText =>
      'Кошелёк не смог завершить платёж по этому файлу. Возможно, файл относится к другой транзакции или платёж уже завершён.';

  @override
  String get deskFinNotPosted => 'Не опубликовано';

  @override
  String get deskFinNotPostedText =>
      'Транзакция завершена, но узел её не принял. Проверьте узел и повторите попытку.';

  @override
  String get deskFinPickTitle => 'Файл ответа';

  @override
  String get deskFinPosted => 'Платёж опубликован';

  @override
  String get deskFinTitle => 'Завершить по файлу ответа';

  @override
  String get deskFinTryAgain => 'Повторить';

  @override
  String get deskFinPostedText =>
      'Платёж завершён и опубликован в сети. Следите за ним в «Активности».';

  @override
  String get deskFinAnother => 'Завершить по другому файлу';

  @override
  String get deskFinViewActivity => 'Открыть в «Активности»';

  @override
  String get deskFinBusy => 'Завершение и публикация';

  @override
  String get deskFinChoose => 'Выберите файл ответа';

  @override
  String get deskFinChooseFile => 'Выбрать файл';

  @override
  String get deskImpWrongType => 'Это не файл платежа';

  @override
  String get deskImpWrongTypeText =>
      'Это не файл платежа. Выберите файл .tx, который передал отправитель.';

  @override
  String get deskImpUnreadable => 'Файл не читается';

  @override
  String get deskImpUnreadableText =>
      'Не удалось прочитать файл. Возможно, он повреждён или ещё копируется.';

  @override
  String get deskImpNoPlace => 'Ничего не подписано';

  @override
  String get deskImpNoPlaceText =>
      'Место для файла ответа не выбрано, поэтому ничего не подписано.';

  @override
  String get deskImpFailed => 'Не удалось подписать';

  @override
  String get deskImpFailedText =>
      'Кошелёк не смог подписать этот файл. Возможно, он для другого кошелька или уже использован.';

  @override
  String deskImpFailedDetail(String detail) {
    return 'Кошелёк не смог подписать этот файл. Возможно, он для другого кошелька или уже использован. $detail.';
  }

  @override
  String get deskImpPickTitle => 'Файл платежа';

  @override
  String get deskImpTitle => 'Подписать файл платежа';

  @override
  String get deskImpNoticeTitle => 'Подпись ничего не тратит';

  @override
  String get deskImpNoticeText =>
      'Верните файл ответа отправителю тем же путём, каким пришёл файл.';

  @override
  String get deskImpSaved => 'Ответ сохранён';

  @override
  String get deskImpSavedText =>
      'Верните файл ответа отправителю. EPIC поступят, когда отправитель завершит платёж.';

  @override
  String get deskImpAmount => 'Сумма ';

  @override
  String get deskImpAnother => 'Подписать другой файл';

  @override
  String get deskImpBusy => 'Подпись файла';

  @override
  String get deskImpChoose => 'Выберите файл платежа';

  @override
  String get deskImpChooseText =>
      'Кошелёк подпишет его и сохранит ответ для отправителя.';

  @override
  String get deskActNotUpdated => 'Не обновлено';

  @override
  String get deskActSearchHint => 'Поиск платежей';

  @override
  String get deskActSearchLabel => 'Поиск платежей';

  @override
  String get deskActClearSearch => 'Очистить поиск';

  @override
  String get deskActRefresh => 'Обновить';

  @override
  String get deskActTitle => 'Активность';

  @override
  String get deskActDetailReceived => 'Входящий платёж';

  @override
  String get deskActDetailSent => 'Исходящий платёж';

  @override
  String get deskActLoading => 'Загрузка платежей';

  @override
  String get deskActWaitingNode => 'Ожидание синхронизации узла.';

  @override
  String get deskActFilterAll => 'Все';

  @override
  String get deskActFilterReceived => 'Полученные';

  @override
  String get deskActFilterSent => 'Отправленные';

  @override
  String deskActNoMatchTitle(String query) {
    return 'По запросу «$query» ничего не найдено.';
  }

  @override
  String deskActPageOf(int page, int pages) {
    return 'Страница $page из $pages';
  }

  @override
  String get deskActPrevPage => 'Предыдущая страница';

  @override
  String get deskActNextPage => 'Следующая страница';

  @override
  String get deskActPages => 'Страницы';

  @override
  String get deskActColFromTo => 'От / кому';

  @override
  String get deskActColStatus => 'Статус';

  @override
  String get deskActColTime => 'Время';

  @override
  String get deskActColAmount => 'Сумма';

  @override
  String get deskActEmptyTitle => 'Платежей пока нет';

  @override
  String get deskActEmptyText =>
      'Отправленные и полученные платежи, сначала новые.';

  @override
  String get deskActShowAddress => 'Показать адрес';

  @override
  String get deskActReceiveFile => 'Получить файл';

  @override
  String get deskConTitle => 'Контакты';

  @override
  String get deskConLoading => 'Загрузка контактов';

  @override
  String get deskConNewTitle => 'Новый контакт';

  @override
  String get deskConEditTitle => 'Изменить контакт';

  @override
  String get deskConDetailsTitle => 'Подробности';

  @override
  String get deskConSearchHint => 'Имя или адрес';

  @override
  String get deskConSearchLabel => 'Поиск контактов';

  @override
  String get deskConClearSearch => 'Очистить поиск';

  @override
  String deskConCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count контакта',
      many: '$count контактов',
      few: '$count контакта',
      one: '$count контакт',
    );
    return '$_temp0';
  }

  @override
  String get deskConNoMatches => 'Ничего не найдено';

  @override
  String deskConMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count совпадения',
      many: '$count совпадений',
      few: '$count совпадения',
      one: '$count совпадение',
    );
    return '$_temp0';
  }

  @override
  String get deskConSortName => 'Имя';

  @override
  String get deskConSortRecent => 'Недавние';

  @override
  String get deskConNone => 'Контактов пока нет';

  @override
  String get deskConNoMatchList => 'Контакты не найдены';

  @override
  String get deskConAdd => 'Добавить контакт';

  @override
  String get deskConIdle => 'Выберите контакт.';

  @override
  String get deskConEmptyTitle => 'Контактов пока нет';

  @override
  String get deskConEmptyText => 'Контакт — это имя для адреса.';

  @override
  String get deskConSendToAddress => 'Отправить на адрес';

  @override
  String deskConLastTx(String when) {
    return 'Последний платёж: $when';
  }

  @override
  String get deskConSend => 'Отправить';

  @override
  String get deskConEdit => 'Изменить';

  @override
  String get deskConStar => 'В избранное';

  @override
  String get deskConUnstar => 'Из избранного';

  @override
  String get deskConDelete => 'Удалить';

  @override
  String get deskConNotDeleted => 'Не удалено';

  @override
  String deskConDeleted(String name) {
    return 'Контакт «$name» удалён';
  }

  @override
  String get deskConNote => 'Заметка';

  @override
  String deskConTxWith(String name) {
    return 'Платежи с контактом «$name»';
  }

  @override
  String get deskConAllTx => 'Все платежи';

  @override
  String get deskConTxNone =>
      'Платежей с этим контактом пока нет. Платежи со страницы «Отправить» появятся здесь.';

  @override
  String get deskConTxReceived => 'Получено';

  @override
  String get deskConTxSent => 'Отправлено';

  @override
  String get deskConErrName => 'Укажите имя контакта.';

  @override
  String get deskConErrAddressEmpty => 'Добавьте адрес.';

  @override
  String get deskConErrAddressInvalid =>
      'Недействительный адрес. Используйте адрес Epicbox (es5x…@сервер), адрес «Ссылка» (https://…), onion-адрес (….onion) или ссылку epic1 (epic:epic1…).';

  @override
  String get deskConAddPicture => 'Добавить фото';

  @override
  String get deskConChangePicture => 'Сменить фото';

  @override
  String get deskConRemovePicture => 'Удалить';

  @override
  String get deskConPictureHelp =>
      'PNG, JPEG, WebP или GIF, до 10 МБ. В приложении хранится уменьшенная копия.';

  @override
  String get deskConFieldName => 'Имя';

  @override
  String get deskConFieldAddress => 'Адрес';

  @override
  String get deskConSaveFailed => 'Контакт не сохранён';

  @override
  String get deskConSave => 'Сохранить контакт';

  @override
  String deskConDeleteTitle(String name) {
    return 'Удалить контакт «$name»?';
  }

  @override
  String get deskConDeleteBody =>
      'Удаляет контакт; прошлые платежи остаются в «Активности». Это нельзя отменить.';

  @override
  String get deskConKeep => 'Оставить';

  @override
  String get deskConDeleteAction => 'Удалить контакт';

  @override
  String get deskOutNotUpdated => 'Не обновлено';

  @override
  String get deskOutTitle => 'Выходы';

  @override
  String get deskOutRefresh => 'Обновить';

  @override
  String get deskOutLockedNote =>
      'Заблокированные выходы тратятся текущей транзакцией. Сдача показана в «Заблокировано в отправках» и не входит во «Всего», пока транзакция не завершена, поэтому «Всего» считает монеты один раз.';

  @override
  String get deskOutIntro =>
      'Выходы — это части, из которых состоит баланс. Платёж тратит выходы целиком и возвращает сдачу новым выходом.';

  @override
  String deskOutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count выхода',
      many: '$count выходов',
      few: '$count выхода',
      one: '$count выход',
    );
    return '$_temp0';
  }

  @override
  String deskOutCardWait(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks подтверждения',
      many: '$blocks подтверждений',
      few: '$blocks подтверждения',
      one: '$blocks подтверждение',
    );
    return 'Дождитесь, когда текущая транзакция получит $_temp0.';
  }

  @override
  String get deskOutSplitNothing => 'Пока нечего разделять.';

  @override
  String deskOutSplitSpends(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Тратит $count выхода.',
      many: 'Тратит $count выходов.',
      few: 'Тратит $count выхода.',
      one: 'Тратит $count выход.',
    );
    return '$_temp0';
  }

  @override
  String deskOutSplitSpendsFee(int count, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Тратит $count выхода. Комиссия не менее $fee EPIC.',
      many: 'Тратит $count выходов. Комиссия не менее $fee EPIC.',
      few: 'Тратит $count выхода. Комиссия не менее $fee EPIC.',
      one: 'Тратит $count выход. Комиссия не менее $fee EPIC.',
    );
    return '$_temp0';
  }

  @override
  String get deskOutConsNothing => 'Пока нечего объединять.';

  @override
  String get deskOutConsOne => 'Нечего объединять: доступен один выход.';

  @override
  String deskOutConsInto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count выхода в 1.',
      many: '$count выходов в 1.',
      few: '$count выхода в 1.',
      one: '$count выход в 1.',
    );
    return '$_temp0';
  }

  @override
  String deskOutConsIntoFee(int count, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count выхода в 1. Комиссия $fee EPIC.',
      many: '$count выходов в 1. Комиссия $fee EPIC.',
      few: '$count выхода в 1. Комиссия $fee EPIC.',
      one: '$count выход в 1. Комиссия $fee EPIC.',
    );
    return '$_temp0';
  }

  @override
  String get deskOutSplitCardTitle => 'Разделить';

  @override
  String get deskOutSplitCardText =>
      'Делает из доступного баланса больше выходов, чтобы несколько платежей могли идти друг за другом без ожидания.';

  @override
  String get deskOutSplitCardButton => 'Разделить…';

  @override
  String get deskOutConsCardTitle => 'Объединить';

  @override
  String get deskOutConsCardText =>
      'Объединяет все доступные выходы в один. Комиссия за следующий платёж меньше; до подтверждения всё заблокировано.';

  @override
  String get deskOutConsCardButton => 'Объединить…';

  @override
  String get deskOutNotLoadedTitle => 'Выходы не загружены';

  @override
  String get deskOutNotLoadedText => 'Обновите, чтобы попробовать снова.';

  @override
  String get deskOutLoading => 'Загрузка данных кошелька';

  @override
  String get deskOutNoneTitle => 'Выходов пока нет';

  @override
  String get deskOutNoneText => 'Первый полученный платёж создаст выход.';

  @override
  String get deskOutFilterAll => 'Все';

  @override
  String get deskOutFilterSpendable => 'Доступные';

  @override
  String get deskOutFilterConfirming => 'Подтверждаются';

  @override
  String get deskOutFilterLocked => 'Заблокированы';

  @override
  String get deskOutSearchHint => 'Коммитмент';

  @override
  String get deskOutSearchLabel => 'Поиск выходов';

  @override
  String get deskOutClearSearch => 'Очистить поиск';

  @override
  String get deskOutShowSpent => 'Показать потраченные';

  @override
  String get deskOutNoMatchTitle => 'Выходы не найдены';

  @override
  String get deskOutNoMatchText =>
      'Попробуйте другой коммитмент или сбросьте фильтр.';

  @override
  String get deskOutClearFilter => 'Сбросить фильтр';

  @override
  String get deskOutTileSpendable => 'Доступно';

  @override
  String get deskOutTileConfirming => 'Подтверждается';

  @override
  String get deskOutTileImmature => 'Награды за майнинг';

  @override
  String get deskOutTileLocked => 'Заблокировано в отправках';

  @override
  String get deskOutTileTotal => 'Всего';

  @override
  String get deskOutStrategyTitle => 'Стратегия отправок';

  @override
  String get deskOutStrategySmallest => 'Наименьшие';

  @override
  String get deskOutStrategyAll => 'Все';

  @override
  String get deskOutStrategyHelpTitle => '«Наименьшие» или «Все»';

  @override
  String get deskOutSplitChangeTitle => 'Делить сдачу';

  @override
  String get deskOutSplitChangeText =>
      'Если после платежа осталось бы меньше 3 доступных выходов, а сдача не меньше 1 EPIC, она вернётся несколькими выходами, до 4, не меньше 0,5 EPIC каждый. Каждый дополнительный выход стоит 0,004 EPIC.';

  @override
  String get deskOutColValue => 'Сумма';

  @override
  String get deskOutColStatus => 'Статус';

  @override
  String get deskOutColConfirmations => 'Подтв.';

  @override
  String get deskOutColHeight => 'Высота';

  @override
  String get deskOutColTransaction => 'Транзакция';

  @override
  String get deskOutColCommitment => 'Коммитмент';

  @override
  String get deskOutStatusSpendable => 'Доступен';

  @override
  String get deskOutStatusConfirming => 'Подтверждается';

  @override
  String deskOutConfirmations(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number подтверждения',
      many: '$number подтверждений',
      few: '$number подтверждения',
      one: '$number подтверждение',
    );
    return '$_temp0';
  }

  @override
  String get deskOutStatusAwaiting => 'Ждёт ответа';

  @override
  String get deskOutNoteWaitingSender => 'ждёт отправителя';

  @override
  String get deskOutStatusUnpaid => 'Неоплаченный счёт';

  @override
  String get deskOutNoteNotInBalance => 'не входит в баланс';

  @override
  String get deskOutStatusImmature => 'Созревает';

  @override
  String deskOutNoteBlocksToGo(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'остаётся $number подтверждения',
      many: 'остаётся $number подтверждений',
      few: 'остаётся $number подтверждения',
      one: 'остаётся $number подтверждение',
    );
    return '$_temp0';
  }

  @override
  String get deskOutStatusMining => 'Майнинг';

  @override
  String get deskOutStatusLocked => 'Заблокирован';

  @override
  String deskOutNoteBySend(int id) {
    return 'отправкой #$id';
  }

  @override
  String deskOutNoteByPendingSend(String date) {
    return 'незавершённой отправкой · $date';
  }

  @override
  String get deskOutStatusSpent => 'Потрачен';

  @override
  String deskOutTxReceived(String date) {
    return 'Получено $date';
  }

  @override
  String deskOutTxSent(String date) {
    return 'Отправлено $date';
  }

  @override
  String deskOutCopyCommitment(String short) {
    return 'Копировать коммитмент $short';
  }

  @override
  String deskOutSplitSpentPart(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count выхода ($amount EPIC)',
      many: '$count выходов ($amount EPIC)',
      few: '$count выхода ($amount EPIC)',
      one: '$count выход ($amount EPIC)',
    );
    return '$_temp0';
  }

  @override
  String deskOutSplitMadePart(int count, String amount) {
    return 'новые выходы ($count) примерно по $amount EPIC';
  }

  @override
  String deskOutConsMadePart(String amount) {
    return 'один выход на $amount EPIC';
  }

  @override
  String deskOutSplitDialogText(String spent, String made, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks подтверждения',
      many: '$blocks подтверждений',
      few: '$blocks подтверждения',
      one: '$blocks подтверждение',
    );
    return 'Тратит $spent и создаёт $made. Всё доступное заблокировано на $_temp0.';
  }

  @override
  String deskOutConsDialogText(String spent, String made, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks подтверждения',
      many: '$blocks подтверждений',
      few: '$blocks подтверждения',
      one: '$blocks подтверждение',
    );
    return 'Тратит $spent и создаёт $made. Всё доступное заблокировано на $_temp0.';
  }

  @override
  String get deskOutFactFee => 'Комиссия сети';

  @override
  String get deskOutFactEach => 'Каждый выход';

  @override
  String deskOutFactAbout(String amount) {
    return 'около $amount EPIC';
  }

  @override
  String get deskOutFactLocked => 'Заблокировано';

  @override
  String deskOutFactLockedValue(String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: 'до $blocks подтверждения',
      many: 'до $blocks подтверждений',
      few: 'до $blocks подтверждений',
      one: 'до $blocks подтверждения',
    );
    return '$amount EPIC, $_temp0. Доступного не остаётся.';
  }

  @override
  String get deskOutMakeLabel => 'Сколько выходов';

  @override
  String get deskOutMakeRange => 'От 2 до 10.';

  @override
  String get deskOutStepperFewer => 'Меньше';

  @override
  String get deskOutStepperMore => 'Больше';

  @override
  String get deskOutFeeWorking => 'Расчёт комиссии';

  @override
  String get deskOutNoEstimate => 'Нет оценки';

  @override
  String get deskOutEachMin => 'Каждый выход должен быть не меньше 0,5 EPIC.';

  @override
  String get deskOutNotEnoughFee => 'Не хватает на комиссию.';

  @override
  String deskOutSplitInto(int count) {
    return 'Разделить на $count';
  }

  @override
  String get deskOutConsolidateButton => 'Объединить';

  @override
  String get deskOutPostingSplit =>
      'Создание и публикация разделения. Не закрывайте приложение.';

  @override
  String get deskOutPostingCons =>
      'Создание и публикация объединения. Не закрывайте приложение.';

  @override
  String get deskOutSplitPosted => 'Разделение опубликовано';

  @override
  String get deskOutConsPosted => 'Объединение опубликовано';

  @override
  String deskOutSplitDoneText(int count, String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks подтверждения',
      many: '$blocks подтверждений',
      few: '$blocks подтверждения',
      one: '$blocks подтверждение',
    );
    String _temp1 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks подтверждения',
      many: '$blocks подтверждений',
      few: '$blocks подтверждения',
      one: '$blocks подтверждение',
    );
    String _temp2 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks подтверждения',
      many: '$blocks подтверждений',
      few: '$blocks подтверждения',
      one: '$blocks подтверждение',
    );
    String _temp3 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks подтверждения',
      many: '$blocks подтверждений',
      few: '$blocks подтверждения',
      one: '$blocks подтверждение',
    );
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count выхода примерно по $amount EPIC, подтверждаются. Заблокировано на $_temp0.',
      many:
          '$count выходов примерно по $amount EPIC, подтверждаются. Заблокировано на $_temp1.',
      few:
          '$count выхода примерно по $amount EPIC, подтверждаются. Заблокировано на $_temp2.',
      one:
          '$count выход примерно по $amount EPIC, подтверждается. Заблокировано на $_temp3.',
    );
    return '$_temp4';
  }

  @override
  String deskOutConsDoneText(String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks подтверждения',
      many: '$blocks подтверждений',
      few: '$blocks подтверждения',
      one: '$blocks подтверждение',
    );
    return 'Один выход на $amount EPIC, подтверждается. Заблокировано на $_temp0.';
  }

  @override
  String get deskOutNotPostedTitle => 'Не опубликовано';

  @override
  String get deskOutNotPostedSplit =>
      'Разделение создано и сохранено, но узел его не принял. Опубликуйте его снова или отмените, чтобы разблокировать выходы.';

  @override
  String get deskOutNotPostedCons =>
      'Объединение создано и сохранено, но узел его не принял. Опубликуйте его снова или отмените, чтобы разблокировать выходы.';

  @override
  String get deskOutCancelSplit => 'Отменить разделение';

  @override
  String get deskOutCancelCons => 'Отменить объединение';

  @override
  String get deskOutPostAgain => 'Опубликовать снова';

  @override
  String get deskOutNotDoneTitle => 'Не выполнено';

  @override
  String deskOutNotDoneText(String error) {
    return '$error. Выходы не изменились.';
  }

  @override
  String get deskOutSomethingWrong => 'Что-то пошло не так';

  @override
  String get deskOutTryAgain => 'Повторить';

  @override
  String get deskOutToastNotPosted => 'Не опубликовано';

  @override
  String get deskOutToastNotCancelled => 'Не отменено';

  @override
  String get deskOutSplitDialogTitle => 'Разделение выходов';

  @override
  String get deskOutConsDialogTitle => 'Объединение выходов';

  @override
  String get deskOutPostingDesc => 'Публикация';

  @override
  String get deskOutDoneDesc => 'Готово';

  @override
  String get deskOutSplitDesc =>
      'Больше выходов, чтобы несколько платежей могли идти друг за другом.';

  @override
  String get deskOutConsDesc => 'Один выход вместо многих.';

  @override
  String deskOutNothingText(String what) {
    return 'Нечего объединять: в кошельке $what.';
  }

  @override
  String get deskOutWhatFewer => 'меньше двух доступных выходов';

  @override
  String get deskOutWhatOne => 'один доступный выход';

  @override
  String get deskOvNotUpdated => 'Не обновлено';

  @override
  String get deskOvNodeNotStarted => 'Узел не запущен';

  @override
  String get deskOvNodeAddrTitle => 'Адрес узла обновлён';

  @override
  String deskOvNodeAddrText(String node) {
    return 'Сохранено как $node.';
  }

  @override
  String get deskOvNodeIncompatTitle => 'Несовместимая версия узла';

  @override
  String deskOvNodeUrl(String url) {
    return 'Узел: $url';
  }

  @override
  String get deskOvUsePublicNode => 'Публичный узел';

  @override
  String get deskOvUseLocalNode => 'Локальный узел';

  @override
  String get deskOvHide => 'Скрыть';

  @override
  String deskOvCantReachNode(String url) {
    return 'Не удаётся связаться с узлом $url';
  }

  @override
  String get deskOvCantReachNodeText =>
      'Баланс может быть устаревшим. Проверьте узел или выберите другой в настройках узла.';

  @override
  String get deskOvStartNode => 'Запустить узел';

  @override
  String get deskOvNodeSettings => 'Настройки узла';

  @override
  String get deskOvTitle => 'Главная';

  @override
  String get deskOvShowAmounts => 'Показать суммы';

  @override
  String get deskOvHideAmounts => 'Скрыть суммы';

  @override
  String get deskOvRefresh => 'Обновить';

  @override
  String get deskOvStepDone => 'готово';

  @override
  String get deskOvStepNow => 'выполняется';

  @override
  String get deskOvStepWait => 'ожидает';

  @override
  String deskOvStepSemantics(String text, String state) {
    return '$text, $state';
  }

  @override
  String get deskOvStartingUp => 'Запуск';

  @override
  String get deskOvStepUnlocked => 'Кошелёк разблокирован';

  @override
  String get deskOvStepConnected => 'Подключено к узлу';

  @override
  String get deskOvStepUpdating => 'Обновление баланса';

  @override
  String get deskOvStepEpicbox => 'Запуск приёма через Epicbox';

  @override
  String deskOvSyncTitle(int percent) {
    return 'Синхронизация узла: $percent %';
  }

  @override
  String get deskOvSyncText => 'Загружаются блоки.';

  @override
  String get deskOvSyncProgress => 'Ход синхронизации узла';

  @override
  String deskOvSyncOfChain(int percent) {
    return '$percent % блокчейна';
  }

  @override
  String get deskOvReceiveEpic => 'Получить EPIC';

  @override
  String get deskOvSend => 'Отправить';

  @override
  String get deskOvReceive => 'Получить';

  @override
  String get deskOvSendWaits =>
      'Отправка возобновится, когда узел синхронизируется.';

  @override
  String deskOvAsOfBlock(String block) {
    return 'На блоке $block';
  }

  @override
  String get deskOvEmptyHint =>
      'Поделитесь адресом, чтобы получить первые EPIC.';

  @override
  String get deskOvFiatNote => '  весь баланс';

  @override
  String get deskOvBreakTotal => 'Всего';

  @override
  String get deskOvUpdating => 'Обновление';

  @override
  String get deskOvHiddenAmount => 'Сумма скрыта';

  @override
  String get deskOvLoading => 'Загрузка платежей';

  @override
  String get deskOvEmptyTitle => 'Платежей пока нет';

  @override
  String deskOvEmptyText(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other:
          'Полученные EPIC сначала подтверждаются, а после $blocks подтверждения становятся доступны.',
      many:
          'Полученные EPIC сначала подтверждаются, а после $blocks подтверждений становятся доступны.',
      few:
          'Полученные EPIC сначала подтверждаются, а после $blocks подтверждений становятся доступны.',
      one:
          'Полученные EPIC сначала подтверждаются, а после $blocks подтверждения становятся доступны.',
    );
    return '$_temp0';
  }

  @override
  String get deskOvShowAddress => 'Показать адрес';

  @override
  String get deskOvReceiveFile => 'Получить файл';

  @override
  String get deskOvRecent => 'Недавняя активность';

  @override
  String deskOvViewAll(int count) {
    return 'Все ($count)';
  }

  @override
  String deskOvPendingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count платежа файлом ждут завершения',
      many: '$count платежей файлом ждут завершения',
      few: '$count платежа файлом ждут завершения',
      one: '$count платёж файлом ждёт завершения',
    );
    return '$_temp0';
  }

  @override
  String get deskOvPendingText => 'Завершите по файлу ответа от получателя.';

  @override
  String get deskOvFinalize => 'Завершить';

  @override
  String get deskTxMiningReward => 'Награда за майнинг';

  @override
  String get deskTxReceived => 'Получено';

  @override
  String get deskTxSent => 'Отправлено';

  @override
  String get deskTxUnknownSender => 'Отправитель неизвестен';

  @override
  String get deskTxUnknownRecipient => 'Получатель неизвестен';

  @override
  String get deskTxNoteBlock => 'Время блока. Отправитель неизвестен.';

  @override
  String get deskTxNoteScanTime =>
      'Время сканирования; время блока прочитать не удалось. Отправитель не записан.';

  @override
  String get deskTxNoteUnknown => 'Отправитель не записан.';

  @override
  String get deskTxFoundRestoredLabel => 'Восстановлено';

  @override
  String get deskTxFoundRestoredLine => 'Найдено в блокчейне';

  @override
  String get deskTxFoundRestoredStep => 'Найдено в блокчейне';

  @override
  String get deskTxFoundRestoredTip =>
      'Найдено в блокчейне при восстановлении этого кошелька. Отправитель не записан.';

  @override
  String get deskTxFoundRescanLabel => 'Найдено при сверке';

  @override
  String get deskTxFoundRescanLine => 'Найдено при сверке';

  @override
  String get deskTxFoundRescanStep => 'Найдено при сверке';

  @override
  String get deskTxFoundRescanTip =>
      'Найдено в блокчейне при сверке баланса. Отправитель не записан.';

  @override
  String get deskTxFoundScanLine => 'Найдено сканированием';

  @override
  String get deskTxFoundScanStep => 'Найдено сканированием';

  @override
  String get deskTxFoundScanTip =>
      'Найдено в блокчейне сканированием. Отправитель не записан.';

  @override
  String get deskTxBackupTip => 'Импортировано из файла данных кошелька.';

  @override
  String get deskTxFromBackup => 'Импортирован';

  @override
  String get deskTxStatusImmature => 'Созревает';

  @override
  String get deskTxStatusWaitingSender => 'Ждёт отправителя';

  @override
  String get deskTxStatusWaitingResponseFile => 'Ждёт файл ответа';

  @override
  String get deskTxStatusWaitingRecipient => 'Ждёт получателя';

  @override
  String get deskTxStatusWaitingBlock => 'Ждёт блок';

  @override
  String deskTxStatusConfirming(int confirmations, int needed) {
    return 'Подтверждение $confirmations/$needed';
  }

  @override
  String get deskTxStatusCancelled => 'Отменён';

  @override
  String get deskTxToday => 'сегодня';

  @override
  String get deskTxYesterday => 'вчера';

  @override
  String deskTxDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '$count день назад',
    );
    return '$_temp0';
  }

  @override
  String deskTxTodayAt(String time) {
    return 'Сегодня $time';
  }

  @override
  String deskTxDayToday(String date) {
    return 'Сегодня · $date';
  }

  @override
  String deskTxDayYesterday(String date) {
    return 'Вчера · $date';
  }

  @override
  String deskTxFee(String amount) {
    return 'Комиссия $amount';
  }

  @override
  String get deskTxFinalize => 'Завершить';

  @override
  String deskTxSemReceived(String amount, String who, String status) {
    return 'Получено $amount, $who, $status';
  }

  @override
  String deskTxSemSent(String amount, String who, String status) {
    return 'Отправлено $amount, $who, $status';
  }

  @override
  String deskTxSemKind(String kind, String amount, String who, String status) {
    return '$kind $amount, $who, $status';
  }

  @override
  String get deskTxHiddenAmount => 'сумма скрыта';

  @override
  String get deskTxNowBackup =>
      'Импортировано из файла данных кошелька. Статус в блокчейне не проверялся.';

  @override
  String deskTxNowImmature(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Созревает. Можно потратить после $countString подтверждения. Награда может быть потеряна, если её блок будет заменён раньше.',
      many:
          'Созревает. Можно потратить после $countString подтверждений. Награда может быть потеряна, если её блок будет заменён раньше.',
      few:
          'Созревает. Можно потратить после $countString подтверждений. Награда может быть потеряна, если её блок будет заменён раньше.',
      one:
          'Созревает. Можно потратить после $countString подтверждения. Награда может быть потеряна, если её блок будет заменён раньше.',
    );
    return '$_temp0';
  }

  @override
  String get deskTxNowWaitingSender =>
      'Ждёт, пока отправитель опубликует платёж.';

  @override
  String get deskTxNowWaitingResponseFile =>
      'Ожидание файла ответа. Когда он придёт, завершите платёж.';

  @override
  String get deskTxNowWaitingRecipient =>
      'Ожидание подписи получателя. Пока платёж не завершён, из кошелька ничего не уйдёт.';

  @override
  String get deskTxNowPosted => 'Опубликовано в сети, ждёт блок.';

  @override
  String deskTxNowConfirming(int confirmations, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      needed,
      locale: localeName,
      other: 'В блоке, $confirmations из $needed подтверждения.',
      many: 'В блоке, $confirmations из $needed подтверждений.',
      few: 'В блоке, $confirmations из $needed подтверждений.',
      one: 'В блоке, $confirmations из $needed подтверждения.',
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
      other: 'Подтверждено, $confirmationsString подтверждения.',
      many: 'Подтверждено, $confirmationsString подтверждений.',
      few: 'Подтверждено, $confirmationsString подтверждения.',
      one: 'Подтверждено, $confirmationsString подтверждение.',
    );
    return '$_temp0';
  }

  @override
  String get deskTxNowCancelled => 'Отменён';

  @override
  String get deskTxNotCancelled => 'Не отменено';

  @override
  String get deskTxCancelled => 'Транзакция отменена';

  @override
  String get deskTxCancelling => 'Отмена';

  @override
  String get deskTxHeadRestored => 'восстановлено';

  @override
  String get deskTxHeadFoundOnChain => 'Найдено в блокчейне';

  @override
  String get deskTxHeadBackup => 'импортирован из файла данных кошелька';

  @override
  String deskTxHeadFrom(String who) {
    return 'от: $who';
  }

  @override
  String deskTxHeadTo(String who) {
    return 'кому: $who';
  }

  @override
  String get deskTxSubProgress => 'Ход платежа';

  @override
  String get deskTxSubDetails => 'Подробности';

  @override
  String get deskTxFactDate => 'Дата';

  @override
  String get deskTxFactFrom => 'От';

  @override
  String get deskTxFactTo => 'Кому';

  @override
  String get deskTxCopyAddress => 'Копировать адрес';

  @override
  String get deskTxFactMethod => 'Способ';

  @override
  String get deskTxFactAmount => 'Сумма';

  @override
  String get deskTxFactFee => 'Комиссия';

  @override
  String get deskTxFactTotal => 'Итого';

  @override
  String get deskTxFactMessage => 'Сообщение';

  @override
  String get deskTxTechTitle => 'Технические сведения';

  @override
  String get deskTxStepMined => 'Добыто в блоке';

  @override
  String get deskTxStepSpendable => 'Завершён';

  @override
  String deskTxStepBlocksToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'остаётся $count подтверждения',
      many: 'остаётся $count подтверждений',
      few: 'остаётся $count подтверждения',
      one: 'остаётся $count подтверждение',
    );
    return '$_temp0';
  }

  @override
  String get deskTxStepWaitingFile => 'Ожидание файла ответа';

  @override
  String get deskTxCancelIncomingTitle => 'Отменить этот платёж?';

  @override
  String get deskTxCancelOutgoingTitle => 'Отменить этот платёж?';

  @override
  String deskTxCancelOutgoingBody(String amount, String who) {
    return '$amount EPIC, получатель: $who. Пока ничего не оплачено: отмена бесплатна и надёжна.';
  }

  @override
  String get deskTxCancelKeep => 'Оставить';

  @override
  String get deskTxCancelIncomingAction => 'Отменить платёж';

  @override
  String get deskTxCancelOutgoingAction => 'Отменить платёж';

  @override
  String get deskOnbWelcomeAdd => 'Добавить кошелёк';

  @override
  String get deskOnbWelcomeTagline =>
      'Ключи и монеты остаются на этом компьютере под защитой пароля.';

  @override
  String get deskOnbWelcomeCreate => 'Создать новый кошелёк';

  @override
  String get deskOnbWelcomeImport => 'Импортировать кошельки';

  @override
  String get deskOnbWelcomeImportSub => 'Из старого Epic Wallet или из папки';

  @override
  String get deskOnbWelcomeCreateSub => 'С новой фразой восстановления';

  @override
  String get deskOnbWelcomeRestoreSub => 'Также из Stack Wallet или Epic Pay';

  @override
  String get deskOnbWelcomeRestore => 'Восстановить по фразе';

  @override
  String get deskOnbWelcomeTestNote =>
      'Новые кошельки создаются в этой тестовой сети.';

  @override
  String get deskOnbWelcomeBack => 'Назад к разблокировке';

  @override
  String get deskOnbWelcomeAdvanced => 'Сеть и папка';

  @override
  String get deskOnbWelcomeNetwork => 'Сеть';

  @override
  String get deskOnbWelcomeFolder => 'Папка данных приложения';

  @override
  String get deskOnbWelcomeHideDetails => 'Скрыть подробности';

  @override
  String get deskOnbWelcomeMoreAbout => 'Подробнее';

  @override
  String get deskOnbWelcomeFolderWhere =>
      'Где приложение хранит кошельки и настройки.';

  @override
  String get deskOnbWelcomeFolderDetail =>
      'С локальным узлом здесь хранится и блокчейн. Новая папка должна быть пустой: приложение создаст в ней свои папки и будет пользоваться ею дальше.';

  @override
  String deskOnbWelcomeUsing(String folder) {
    return 'Используется $folder. Чтобы перейти на неё, приложение перезапустится.';
  }

  @override
  String get deskOnbWelcomeLocked =>
      'Её можно изменить только до добавления первого кошелька.';

  @override
  String get deskOnbWelcomeChooseFolder => 'Выбрать папку';

  @override
  String get deskOnbWelcomeDefaultFolder => 'Папка по умолчанию';

  @override
  String get deskOnbWelcomeFolderNotEmpty =>
      'Эта папка не пустая. Выберите новую пустую папку.';

  @override
  String get deskOnbWelcomeFolderIsWallet =>
      'Это папка кошелька. Выберите новую пустую папку.';

  @override
  String get deskOnbWelcomeChoose => 'Выбрать';

  @override
  String get deskOnbStepPassword => 'Пароль';

  @override
  String get deskOnbStepPhrase => 'Фраза восстановления';

  @override
  String get deskOnbCreateStageCreate => 'Создание фразы восстановления';

  @override
  String get deskOnbCreateStageSave => 'Сохранение кошелька';

  @override
  String get deskOnbCreateNotCreated => 'Кошелёк не создан';

  @override
  String get deskOnbCreateCreating => 'Создание кошелька';

  @override
  String deskOnbCreateTestLead(String network) {
    return 'Кошелёк в сети: $network.';
  }

  @override
  String get deskOnbCreateDiskFull =>
      'Кошелёк не сохранён: диск заполнен. Освободите место и попробуйте снова.';

  @override
  String get deskOnbCreateWait => 'Не закрывайте приложение.';

  @override
  String get deskOnbCreateLocking => 'Блокировка открытого кошелька';

  @override
  String get deskOnbCreateSide => 'Новый кошелёк';

  @override
  String get deskOnbCreateTitle => 'Создать кошелёк';

  @override
  String get deskOnbCreateLead =>
      'Пароль открывает этот кошелёк на этом компьютере; вернуть монеты можно только по фразе восстановления.';

  @override
  String get deskOnbCreateTestNote =>
      'Кошелёк в тестовой сети, не для настоящих EPIC';

  @override
  String get deskOnbCreatePhraseLead =>
      'Запишите эти слова на бумаге по порядку. Только с их помощью можно восстановить этот кошелёк.';

  @override
  String get deskOnbCreateRevealFirst => 'Сначала покажите фразу';

  @override
  String get deskOnbCreateWarn =>
      'Любой, у кого есть эти слова, может забрать монеты.';

  @override
  String get deskOnbCreateReveal => 'Показать фразу';

  @override
  String get deskOnbCreateCheckScreen => 'Убедитесь, что никто не видит экран.';

  @override
  String get deskOnbCreateHide => 'Скрыть';

  @override
  String get deskOnbCreateShowQr => 'Показать QR-код';

  @override
  String get deskOnbCreateQrWarn =>
      'Любой, кто отсканирует этот код, может забрать монеты';

  @override
  String get deskOnbCreateQrWarnText =>
      'Сканируйте его только другим кошельком, которому доверяете.';

  @override
  String get deskOnbCreateQrLabel => 'Фраза восстановления в виде QR-кода';

  @override
  String deskOnbCreateWritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Все $count слова записаны',
      many: 'Все $count слов записаны',
      few: 'Все $count слова записаны',
      one: 'Все $count слово записаны',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbRestoreDone => 'Кошелёк восстановлен.';

  @override
  String get deskOnbRestoreNotRestored => 'Кошелёк не восстановлен';

  @override
  String get deskOnbRestoreRestoring => 'Восстановление кошелька';

  @override
  String deskOnbRestorePermission(String folder) {
    return 'Файлы кошелька не записаны: нет прав на $folder. Разрешите запись в эту папку и повторите попытку.';
  }

  @override
  String get deskOnbRestoreWait =>
      'Не закрывайте приложение. Баланс появится после первого сканирования.';

  @override
  String get deskOnbRestoreSide => 'Восстановить кошелёк';

  @override
  String get deskOnbRestorePasswordLead =>
      'Открывает этот кошелёк на этом компьютере.';

  @override
  String get deskOnbRestoreNothingToPaste =>
      'Нечего вставить: в буфере обмена нет слов.';

  @override
  String deskOnbRestoreBadWord(int position) {
    return 'Слова $position нет в списке слов.';
  }

  @override
  String deskOnbRestoreAllOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Все $count слова верны.',
      many: 'Все $count слов верны.',
      few: 'Все $count слова верны.',
      one: 'Все $count слово верны.',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbRestoreChecksumFirm =>
      'Контрольная сумма фразы не сходится. Сверьте каждое слово с бумагой.';

  @override
  String deskOnbRestoreChecksumSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Пока $count слова; контрольная сумма не сходится. Продолжайте ввод или сверьте каждое слово с бумагой.',
      many:
          'Пока $count слов; контрольная сумма не сходится. Продолжайте ввод или сверьте каждое слово с бумагой.',
      few:
          'Пока $count слова; контрольная сумма не сходится. Продолжайте ввод или сверьте каждое слово с бумагой.',
      one:
          'Пока $count слово; контрольная сумма не сходится. Продолжайте ввод или сверьте каждое слово с бумагой.',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbRestoreWordsLead =>
      'Введите слова по порядку или вставьте всю фразу в любое поле.';

  @override
  String get deskOnbRestoreClear => 'Очистить';

  @override
  String get deskOnbRestoreWords => 'Слова';

  @override
  String deskOnbRestoreFilledOf(int filled, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total слова',
      many: '$total слов',
      few: '$total слов',
      one: '$total слова',
    );
    return '$filled из $_temp0';
  }

  @override
  String get deskOnbSameTitle => 'Этот кошелёк уже добавлен';

  @override
  String get deskOnbSameBody =>
      'Фраза принадлежит кошельку из списка. Ничего не добавлено.';

  @override
  String get deskOnbSameWallet => 'Кошелёк';

  @override
  String get deskOnbSameNote =>
      'Откройте его с прежним паролем или задайте новый пароль по этой фразе.';

  @override
  String get deskOnbSameOpen => 'Открыть';

  @override
  String get deskOnbUnlockWhoWindows =>
      'Этот кошелёк может открыть любой, кто работает на этом компьютере под той же учётной записью.';

  @override
  String get deskOnbUnlockWho =>
      'Этот кошелёк может открыть любой, кто работает на этом компьютере под той же учётной записью.';

  @override
  String get deskOnbUnlockWrong =>
      'Неверный пароль. Проверьте Caps Lock и раскладку клавиатуры.';

  @override
  String deskOnbUnlockPortInUse(String port) {
    return 'Порт $port занят другой программой. Закройте её и повторите попытку.';
  }

  @override
  String get deskOnbUnlockStageCheck => 'Проверка файлов кошелька';

  @override
  String get deskOnbUnlockStageWallet => 'Запуск службы кошелька';

  @override
  String get deskOnbUnlockStageUnlock => 'Разблокировка кошелька';

  @override
  String get deskOnbUnlockEnter => 'Введите пароль';

  @override
  String get deskOnbUnlockRememberedUnavailable =>
      'Запомненный пароль недоступен. Введите пароль.';

  @override
  String get deskOnbUnlockRememberedForgotten =>
      'Запомненный пароль удалён. Введите пароль.';

  @override
  String get deskOnbUnlockNotRemembered => 'Пароль не запомнен';

  @override
  String get deskOnbUnlockKeyStore =>
      'Хранилище ключей этого компьютера недоступно.';

  @override
  String get deskOnbUnlockThisWallet => 'этот кошелёк';

  @override
  String get deskOnbUnlockFailed => 'Не удалось разблокировать';

  @override
  String deskOnbUnlockUnlocking(String name) {
    return 'Разблокировка: $name';
  }

  @override
  String get deskOnbUnlockNote =>
      'Затем узел, баланс и приём завершают загрузку в фоне.';

  @override
  String get deskOnbUnlockTitle => 'С возвращением';

  @override
  String get deskOnbUnlockRemember => 'Запомнить на этом компьютере';

  @override
  String deskOnbUnlockRememberFor(String who) {
    return 'На 30 дней. $who';
  }

  @override
  String get deskOnbUnlockMissingTitle => 'Папка этого кошелька не найдена';

  @override
  String deskOnbUnlockMissingText(String folder) {
    return 'Она была в $folder. Удалите кошелёк из списка или восстановите его по фразе восстановления.';
  }

  @override
  String get deskOnbUnlockRemove => 'Удалить';

  @override
  String get deskOnbUnlockTryAgain => 'Повторить';

  @override
  String get deskOnbUnlockButton => 'Разблокировать';

  @override
  String get deskOnbNodeFreeUnknown => 'свободное место неизвестно';

  @override
  String deskOnbNodeFreeHere(String size) {
    return 'свободно: $size';
  }

  @override
  String deskOnbNodeDiskAbout(String size) {
    return 'Сейчас около $size,';
  }

  @override
  String deskOnbNodeDisk(String size) {
    return 'Сейчас $size,';
  }

  @override
  String get deskOnbNodeFirewall => 'Windows один раз спросит,';

  @override
  String get deskOnbNodeFirewallText =>
      'пропустить ли его через брандмауэр. Разрешите для частных сетей.';

  @override
  String deskOnbNodeGrowing(String free) {
    return 'объём медленно растёт · $free';
  }

  @override
  String get deskOnbNodeFound => 'Найден';

  @override
  String deskOnbNodeFoundAt(String version, String address) {
    return 'Epic $version по адресу $address';
  }

  @override
  String deskOnbNodeHeight(String height) {
    return 'высота $height';
  }

  @override
  String get deskOnbNodeSynced => 'синхронизирован';

  @override
  String get deskOnbNodeNoAnswer => 'Узел не отвечает';

  @override
  String deskOnbNodeNoAnswerAt(String address) {
    return 'по адресу $address. Запустите его или проверьте адрес и порт.';
  }

  @override
  String get deskOnbNodeExisting =>
      'Использовать узел, уже запущенный на этом компьютере';

  @override
  String get deskOnbNodeExistingText =>
      'Подключается к уже запущенному здесь узлу Epic GUI или CLI.';

  @override
  String get deskOnbNodeAddress => 'Адрес узла на этом компьютере';

  @override
  String get deskOnbNodeCheck => 'Проверить';

  @override
  String get deskOnbNodeBundled => 'Запустить локальный узел';

  @override
  String get deskOnbNodeBundledText =>
      'После нажатия «Сохранить» загружает блокчейн в папку кошелька.';

  @override
  String deskOnbNodeFallback(String host) {
    return 'Использовать $host, пока локальный узел не синхронизирован';
  }

  @override
  String get deskOnbNodeDialogTitle => 'Локальный узел';

  @override
  String get deskOnbNodeDialogBody =>
      'Что значит запускать узел здесь и какой узел использовать.';

  @override
  String get deskOnbNodeUseThis => 'Использовать этот узел';

  @override
  String get deskOnbNodeStart => 'Запустить локальный узел';

  @override
  String deskOnbRestorePasteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вставлено $count слова; во фразе 12, 15, 18, 21 или 24 слова.',
      many: 'Вставлено $count слов; во фразе 12, 15, 18, 21 или 24 слова.',
      few: 'Вставлено $count слова; во фразе 12, 15, 18, 21 или 24 слова.',
      one: 'Вставлено $count слово; во фразе 12, 15, 18, 21 или 24 слова.',
    );
    return '$_temp0';
  }

  @override
  String deskOnbWordN(int number) {
    return 'Слово $number';
  }

  @override
  String get deskOnbImportEnterOld => 'Введите старый пароль';

  @override
  String deskOnbImportNewShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count символа',
      many: '$count символов',
      few: '$count символов',
      one: '$count символа',
    );
    return 'Новый пароль: не меньше $_temp0';
  }

  @override
  String get deskOnbImportNewDiffer => 'Новые пароли не совпадают';

  @override
  String deskOnbImportWalletsN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кошелька',
      many: '$count кошельков',
      few: '$count кошелька',
      one: '$count кошелёк',
    );
    return '$_temp0';
  }

  @override
  String deskOnbImportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировано $count кошелька.',
      many: 'Импортировано $count кошельков.',
      few: 'Импортировано $count кошелька.',
      one: 'Импортирован $count кошелёк.',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbImportFindingTitle => 'Поиск кошельков';

  @override
  String get deskOnbImportFindingLead =>
      'Поиск в папках старых версий Epic Wallet и программы epic.';

  @override
  String deskOnbImportFoundTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $count кошелька',
      many: 'Найдено $count кошельков',
      few: 'Найдено $count кошелька',
      one: 'Найден $count кошелёк',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbImportNoneTitle => 'Кошельки не найдены';

  @override
  String get deskOnbImportNoneLead =>
      'Выберите папку кошелька или восстановите его по фразе восстановления.';

  @override
  String get deskOnbImportChooseTitle => 'Выбор кошельков';

  @override
  String get deskOnbImportChooseLead =>
      'Отмеченные кошельки будут добавлены в приложение. История восстанавливается сканированием.';

  @override
  String get deskOnbImportCheckTitle => 'Проверка кошельков';

  @override
  String get deskOnbImportCheckLead =>
      'Кошелёк, который использует другая программа, не импортируется.';

  @override
  String get deskOnbImportTitle => 'Импорт';

  @override
  String get deskOnbImportLead =>
      'Каждый кошелёк один раз запросит свой старый пароль.';

  @override
  String get deskOnbImportDoneTitle => 'Кошельки импортированы';

  @override
  String get deskOnbImportDoneLead =>
      'При первой разблокировке каждого кошелька блокчейн сканируется в поисках его истории.';

  @override
  String deskOnbImportSelected(int selected, int total) {
    return 'Выбрано $selected из $total';
  }

  @override
  String get deskOnbImportChecking => 'Проверка…';

  @override
  String get deskOnbImportCloseOther =>
      'Закройте другую программу или пропустите кошелёк';

  @override
  String deskOnbImportImportedOf(int done, int total) {
    return 'Импортировано $done из $total';
  }

  @override
  String get deskOnbImportOpen => 'Открыть кошелёк';

  @override
  String get deskOnbImportStepFind => 'Поиск';

  @override
  String get deskOnbImportStepChoose => 'Выбор';

  @override
  String get deskOnbImportStepCheck => 'Проверка';

  @override
  String get deskOnbImportBack => 'Назад';

  @override
  String get deskOnbImportSkip => 'Пропустить';

  @override
  String get deskOnbImportOlder => 'Старый Epic Wallet';

  @override
  String get deskOnbImportOlderSub => 'Кошельки и папки';

  @override
  String get deskOnbImportEpicProgram => 'Программа epic';

  @override
  String get deskOnbImportSearching => 'Поиск…';

  @override
  String get deskOnbImportRestore => 'Восстановить по фразе';

  @override
  String deskOnbImportLastUsed(String date) {
    return 'Использовался $date';
  }

  @override
  String deskOnbImportSecondCopy(String reason) {
    return '$reason. Отметьте, чтобы добавить вторую копию.';
  }

  @override
  String deskOnbImportCannot(String name) {
    return '$name: импорт невозможен';
  }

  @override
  String get deskOnbImportInApp => 'Уже в приложении';

  @override
  String get deskOnbImportSameWallet => 'Тот же кошелёк';

  @override
  String get deskOnbImportNotInUse => 'Не используется';

  @override
  String get deskOnbImportNotChecked => 'Не проверен';

  @override
  String get deskOnbImportSkipped => 'Пропущен';

  @override
  String get deskOnbImportInUse => 'Используется';

  @override
  String get deskOnbImportInUseText =>
      'Используется другой программой. Закройте старый Epic Wallet или программу epic и проверьте снова.';

  @override
  String get deskOnbImportCheckAgain => 'Проверить снова';

  @override
  String get deskOnbImportImported => 'Импортирован';

  @override
  String get deskOnbImportImporting => 'Импорт…';

  @override
  String get deskOnbImportWaiting => 'Ожидает';

  @override
  String get deskOnbImportOldPassword => 'Старый пароль';

  @override
  String deskOnbImportOldHelp(String name) {
    return 'Пароль кошелька $name в старом приложении';
  }

  @override
  String deskOnbImportOldOf(String name) {
    return 'Старый пароль кошелька $name';
  }

  @override
  String deskOnbImportOldShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'не меньше $count символа.',
      many: 'не меньше $count символов.',
      few: 'не меньше $count символов.',
      one: 'не меньше $count символа.',
    );
    return 'Старый пароль слишком короткий. Придумайте новый, $_temp0';
  }

  @override
  String get deskOnbImportNewPassword => 'Новый пароль';

  @override
  String get deskOnbImportRepeat => 'Повтор';

  @override
  String get deskOnbImportRepeatNew => 'Повторите новый пароль';

  @override
  String get deskOnbImportUnchanged =>
      'Старые папки не изменены. Старое приложение по-прежнему может их открыть.';

  @override
  String get deskOnbImportStopTitle => 'Остановить импорт?';

  @override
  String get deskOnbImportStopBody =>
      'Уже импортированные кошельки будут удалены. Старые папки не изменены.';

  @override
  String get deskOnbImportGoBack => 'Вернуться';

  @override
  String get deskOnbImportStop => 'Остановить импорт';

  @override
  String get deskRailWaitingTor => 'Ожидание Tor';

  @override
  String get deskRailConnecting => 'Подключение';

  @override
  String get deskRailOverTor => 'Через Tor';

  @override
  String get deskRailWaitsForTor => 'Ждёт подключения Tor.';

  @override
  String deskRailOpenEpicbox(String name) {
    return 'Открыть $name';
  }

  @override
  String get deskRailStarting => 'Запуск';

  @override
  String get deskRailPortInUse => 'Порт занят';

  @override
  String get deskRailStopped => 'Остановлен';

  @override
  String deskRailPortInternet(String port) {
    return 'Порт $port · из интернета';
  }

  @override
  String deskRailPortLocal(String port) {
    return 'Порт $port · только этот компьютер';
  }

  @override
  String get deskRailOpenHttp => 'Открыть приём через «Ссылка · HTTP»';

  @override
  String get deskRailTorNotInBuild => 'Нет в этой сборке';

  @override
  String get deskRailStartingDots => 'Запуск…';

  @override
  String deskRailTorSlow(String problem) {
    return '$problem. Отправка работает.';
  }

  @override
  String get deskRailTorNoAddress => 'Адрес Tor не опубликован';

  @override
  String get deskRailNode => 'Узел';

  @override
  String get deskRailOpenNode => 'Открыть настройки узла';

  @override
  String get deskAppNodeSyncedTitle => 'Локальный узел синхронизирован';

  @override
  String get deskAppNodeSyncedBody =>
      'Локальный узел загрузил весь блокчейн, им уже можно пользоваться. Чтобы переключиться на него, приложение перезапустится.';

  @override
  String get deskAppNotNow => 'Не сейчас';

  @override
  String get deskAppRestartNow => 'Перезапустить';

  @override
  String get deskAppFirstScanTitle => 'Первое сканирование';

  @override
  String get deskAppFirstScanBody =>
      'Кошелёк ищет свои монеты в блокчейне; пока идёт сканирование, им можно пользоваться.';

  @override
  String get deskAppScanOutput => 'Ход сканирования';

  @override
  String get deskAppWaitingOutput => 'Ожидание первых строк…';

  @override
  String get deskShellNavOverview => 'Главная';

  @override
  String get deskShellNavActivity => 'Активность';

  @override
  String get deskShellNavSend => 'Отправить';

  @override
  String get deskShellNavReceive => 'Получить';

  @override
  String get deskShellNavOutputs => 'Выходы';

  @override
  String get deskShellNavContacts => 'Контакты';

  @override
  String get deskShellNavSettings => 'Настройки';

  @override
  String get deskShellTitleImportTx => 'Импорт транзакции';

  @override
  String get deskShellTitleFinalizeTx => 'Завершение транзакции';

  @override
  String get deskShellLocksAfterSend => 'Заблокируется после отправки платежа';

  @override
  String get deskShellNotQuitTitle => 'Выход отложен';

  @override
  String get deskShellNotQuitBody =>
      'Идёт платёж. Выйдите снова, когда он завершится.';

  @override
  String get deskShellLockedTitle => 'Кошелёк заблокирован';

  @override
  String get deskShellLockedBody =>
      'Выход закроет приложение, когда ядро кошелька будет подключено.';

  @override
  String deskShellLockWallet(String keys) {
    return 'Заблокировать кошелёк ($keys)';
  }

  @override
  String get deskShellMainNav => 'Основная навигация';

  @override
  String deskShellOpenWalletSettingsNamed(String name) {
    return 'Открыть настройки кошелька: $name';
  }

  @override
  String get deskShellSwitchWallet => 'Сменить кошелёк';

  @override
  String get deskTourOverviewTitle => 'Главная';

  @override
  String get deskTourOverviewText =>
      'Баланс и то, что ещё подтверждается, а ниже последние платежи. «Отправить» и «Получить» находятся здесь; остальное — во вкладках вверху.';

  @override
  String get deskTourSendTitle => 'Отправить';

  @override
  String get deskTourSendText =>
      'Заплатите на адрес, по платёжной ссылке или контакту либо создайте файл платежа, который подпишет получатель. Перед отправкой — проверка.';

  @override
  String get deskTourReceiveTitle => 'Получить';

  @override
  String get deskTourReceiveText =>
      'Адрес epic1 этого кошелька для платежей через Epicmail: поделитесь им, чтобы получить платёж. «Старый адрес Epicbox» и файлы платежей — в разделе «Другие способы приёма».';

  @override
  String get deskTourInvoicesTitle => 'Счета';

  @override
  String get deskTourInvoicesText =>
      'Оплатите присланный счёт или выставьте счёт тому, кто вам должен. Вкладки переключают между этими разделами.';

  @override
  String get deskTourActivityTitle => 'Активность';

  @override
  String get deskTourActivityText =>
      'Все платежи с ходом выполнения и подробностями. Число на этой вкладке значит, что что-то требует действия.';

  @override
  String get deskTourContactsTitle => 'Контакты';

  @override
  String get deskTourContactsText =>
      'Сохранённые адреса с именами. Экран «Отправить» берёт адреса отсюда.';

  @override
  String get deskTourNodeTitle => 'Настройки › Узел';

  @override
  String get deskTourNodeText =>
      'С какого узла кошелёк читает блокчейн. Остальные страницы настроек перечислены слева.';

  @override
  String get deskTourHelpTitle => 'Справка';

  @override
  String get deskTourHelpText =>
      'Темы справки, «Сообщить о проблеме» и «Показать тур снова».';

  @override
  String deskTourCounter(int current, int total) {
    return '$current из $total';
  }

  @override
  String get deskTourSemantics => 'Тур по кошельку';

  @override
  String get deskTourSkip => 'Пропустить тур';

  @override
  String get deskTourBack => 'Назад';

  @override
  String get deskTourNext => 'Далее';

  @override
  String get deskKitUnknown => 'Неизвестно';

  @override
  String get deskKitRingCancelled => 'Отменён';

  @override
  String get deskKitRingConfirmed => 'Подтверждён';

  @override
  String deskKitRingProgress(int confirmations, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      confirmations,
      locale: localeName,
      other: '$confirmations из $needed подтверждений',
      many: '$confirmations из $needed подтверждений',
      few: '$confirmations из $needed подтверждений',
      one: '$confirmations из $needed подтверждений',
    );
    return '$_temp0';
  }

  @override
  String get deskKitHiddenAmount => 'Сумма скрыта';

  @override
  String get deskKitChooseFile => 'Выбрать файл';

  @override
  String deskKitNeedAction(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ждут действия',
      many: '$count ждут действия',
      few: '$count ждут действия',
      one: '$count ждёт действия',
    );
    return '$label, $_temp0';
  }

  @override
  String get deskKitCloseEsc => 'Закрыть (Esc)';

  @override
  String get deskKitOptional => 'Необязательно';

  @override
  String get deskKitBackAlt => 'Назад (Alt+←)';

  @override
  String deskKitStepOf(int current, int total) {
    return 'Шаг $current из $total';
  }

  @override
  String get deskKitReachCheck => 'Проверить';

  @override
  String get deskKitReachChecking => 'Проверка из интернета…';

  @override
  String get deskKitReachNoIpTitle => 'Публичный IP не найден';

  @override
  String get deskKitReachNoIpText =>
      'Не удалось узнать его через интернет. Попробуйте позже.';

  @override
  String deskKitReachNoIpTextLan(String address) {
    return 'Не удалось узнать его через интернет. Попробуйте позже. В локальной сети: $address.';
  }

  @override
  String get deskKitReachClosedTitle => 'Недоступен из интернета';

  @override
  String deskKitReachClosedText(String port) {
    return 'Перенаправьте TCP-порт $port на роутере на этот компьютер и проверьте снова.';
  }

  @override
  String deskKitReachClosedTextLan(String port, String address) {
    return 'Перенаправьте TCP-порт $port на роутере на этот компьютер ($address) и проверьте снова.';
  }

  @override
  String get deskKitReachUnknownTitle => 'Доступность неизвестна';

  @override
  String get deskKitReachUnknownText =>
      'Проверка порта не ответила. Попробуйте позже.';

  @override
  String deskKitReachUnknownTextLan(String address) {
    return 'Проверка порта не ответила. Попробуйте позже. В локальной сети: $address.';
  }

  @override
  String get deskKitReachOpenTitle => 'Доступен из интернета';

  @override
  String deskKitReachOpenText(String port) {
    return 'Порт $port перенаправлен.';
  }

  @override
  String deskKitReachOpenTextLan(String port, String address) {
    return 'Порт $port перенаправлен. В локальной сети: $address.';
  }

  @override
  String deskKitAgeSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count с назад',
      many: '$count с назад',
      few: '$count с назад',
      one: '$count с назад',
    );
    return '$_temp0';
  }

  @override
  String deskKitAgeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count мин назад',
      many: '$count мин назад',
      few: '$count мин назад',
      one: '$count мин назад',
    );
    return '$_temp0';
  }

  @override
  String deskKitAgeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ч назад',
      many: '$count ч назад',
      few: '$count ч назад',
      one: '$count ч назад',
    );
    return '$_temp0';
  }

  @override
  String deskKitAgeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дн. назад',
      many: '$count дн. назад',
      few: '$count дн. назад',
      one: '$count дн. назад',
    );
    return '$_temp0';
  }

  @override
  String get deskKitNodeBefore410 => 'узел до версии 4.1.0';

  @override
  String get deskKitNodeNoAnswer => 'нет ответа';

  @override
  String get deskKitNodesDisagree => 'Узлы расходятся в последнем блоке';

  @override
  String deskKitNodesAgree(String height) {
    return 'Узлы сходятся на высоте $height';
  }

  @override
  String deskKitNodesUp(int up, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      up,
      locale: localeName,
      other: '$up из $total узлов работают',
      many: '$up из $total узлов работают',
      few: '$up из $total узлов работают',
      one: '$up из $total узлов работает',
    );
    return '$_temp0';
  }

  @override
  String deskKitEpicboxUp(int up, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      up,
      locale: localeName,
      other: '$up из $total серверов Epicbox работают',
      many: '$up из $total серверов Epicbox работают',
      few: '$up из $total серверов Epicbox работают',
      one: '$up из $total серверов Epicbox работает',
    );
    return '$_temp0';
  }

  @override
  String deskKitLastBlock(String age) {
    return 'последний блок $age';
  }

  @override
  String deskKitLimitedNetwork(String site) {
    return 'Сайт $site недоступен; сведения получены только от узла.';
  }

  @override
  String get deskKitFactHeight => 'Высота';

  @override
  String get deskKitFactVersion => 'Версия';

  @override
  String get deskKitFactAccepts => 'Принимает транзакции';

  @override
  String get deskKitFactYes => 'Да';

  @override
  String get deskKitFactNotYet => 'Пока нет';

  @override
  String get deskKitFactUnknown => 'Неизвестно';

  @override
  String get deskKitFactLatency => 'Задержка';

  @override
  String get deskKitFactUptime => 'Доступность';

  @override
  String get deskKitFactPeers => 'Пиры';

  @override
  String get deskKitFactOperator => 'Оператор';

  @override
  String get deskKitAtTip => 'синхронизирован';

  @override
  String deskKitBehind(int count, String blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'отстаёт на $blocks блока',
      many: 'отстаёт на $blocks блоков',
      few: 'отстаёт на $blocks блока',
      one: 'отстаёт на $blocks блок',
    );
    return '$_temp0';
  }

  @override
  String deskKitVersionOut(String version) {
    return 'вышла $version';
  }

  @override
  String get deskKitVersionLatest => 'последняя';

  @override
  String get deskKitUptimeWindow => 'за 24 ч';

  @override
  String deskKitAtTime(String time) {
    return 'в $time';
  }

  @override
  String get deskKitListedOfficial => 'в списке официальных';

  @override
  String deskKitSourceChecked(String time, String site) {
    return '$site, проверено в $time';
  }

  @override
  String deskKitLatencyMeasured(String where) {
    return 'задержка измерена $where';
  }

  @override
  String deskKitSiteLastReached(String time, String site) {
    return '$site, последний ответ в $time';
  }

  @override
  String deskKitSince(String time) {
    return 'с $time';
  }

  @override
  String deskKitNodeSemantics(String status, String host) {
    return 'Узел $status: $host';
  }

  @override
  String get deskKitNodeDownHead => 'Узел не отвечает';

  @override
  String deskKitNodeDownText(String host) {
    return 'Переключиться на $host, самый надёжный из остальных узлов?';
  }

  @override
  String get deskKitSwitch => 'Переключить';

  @override
  String get deskKitLimitedInfo => 'Неполные данные';

  @override
  String deskKitFromStatusSite(String site) {
    return 'с $site';
  }

  @override
  String get deskKitOverTor => 'через Tor';

  @override
  String get deskKitFromThisComputer => 'с этого компьютера';

  @override
  String deskKitNodeUse(String host) {
    return 'Использовать $host';
  }

  @override
  String deskKitNodeUseOperator(String host, String operator) {
    return 'Использовать $host, $operator';
  }

  @override
  String deskKitNodeUseDown(String host) {
    return 'Использовать $host, не отвечает';
  }

  @override
  String deskKitNodeUseOperatorDown(String host, String operator) {
    return 'Использовать $host, $operator, не отвечает';
  }

  @override
  String deskKitLocalNodeUse(String state) {
    return 'Использовать локальный узел, $state';
  }

  @override
  String get deskKitMethodWaitingTor => 'Ожидание Tor';

  @override
  String deskKitMethodOverTor(String host) {
    return '$host, через Tor';
  }

  @override
  String get deskKitMethodOff => 'Выкл.';

  @override
  String get deskKitMethodEpicboxOffDetail =>
      'Платежи на этот адрес ждут на сервере Epicbox.';

  @override
  String get deskKitMethodSlow => 'Медленно';

  @override
  String deskKitMethodEpicboxDown(String host) {
    return '$host. Кошелёк продолжает попытки.';
  }

  @override
  String get deskKitMethodHttpOffDetail =>
      'Напрямую из другого кошелька, пока этот открыт.';

  @override
  String deskKitMethodHttpInternet(String port) {
    return 'из интернета, порт $port';
  }

  @override
  String get deskKitMethodHttpLocal => 'только этот компьютер (127.0.0.1)';

  @override
  String get deskKitMethodNotReceiving => 'Приём не работает';

  @override
  String deskKitMethodPortInUse(String port) {
    return 'Порт $port занят другой программой. Закройте её или измените порт ниже.';
  }

  @override
  String get deskKitMethodNotInBuild => 'Нет в этой сборке';

  @override
  String get deskKitMethodTorOffDetail =>
      'Медленнее и приватнее. В некоторых странах заблокирован или запрещён.';

  @override
  String get deskKitMethodTorNotPublished => 'Не опубликован';

  @override
  String deskKitMethodTorSendsWork(String reason) {
    return '$reason. Отправка работает.';
  }

  @override
  String get deskKitMethodTorNotReachableYet => 'Адрес Tor пока недоступен';

  @override
  String get deskKitMethodTorStoppedDetail => 'Tor остановился.';

  @override
  String get deskKitMethodFiles => 'Напрямую · Передача файла';

  @override
  String get deskKitChipOverTor => 'Через Tor';

  @override
  String get deskKitChipStarting => 'Tor запускается';

  @override
  String get deskKitChipNotConnected => 'Tor не подключён';

  @override
  String get deskKitChipNotOverTor => 'Без Tor';

  @override
  String get deskKitPasswordNote =>
      'Оценка сделана на этом устройстве по длине, распространённым словам, именам и шаблонам — для атакующего, который перебирает 100 000 вариантов в секунду на быстром оборудовании. Это ориентир, а не гарантия.';

  @override
  String get deskKitPasswordNoteLabel => 'Как оценивается время';

  @override
  String get deskKitNotCopied => 'Не скопировано';

  @override
  String get deskKitCopied => 'Скопировано';

  @override
  String deskKitQrOf(String title) {
    return 'QR-код: $title';
  }

  @override
  String deskKitQrOfTag(String title, String tag) {
    return 'QR-код: $title, $tag';
  }

  @override
  String deskKitQrShowOf(String title) {
    return 'Показать код: $title';
  }

  @override
  String get deskKitQrShow => 'Показать QR-код';

  @override
  String get deskKitQrHide => 'Скрыть код';

  @override
  String get deskKitQrHideCode => 'Скрыть код';

  @override
  String get deskSetAcctNotForgotten => 'Пароль не забыт';

  @override
  String get deskSetAcctForgotten => 'Пароль забыт на этом компьютере';

  @override
  String get deskSetAcctForgottenText =>
      'При следующем запуске нужно будет ввести пароль.';

  @override
  String get deskSetAcctLabelNotSaved => 'Название не сохранено';

  @override
  String get deskSetAcctEnterLabel => 'Введите название';

  @override
  String get deskSetAcctLabelSaved => 'Название сохранено';

  @override
  String get deskSetAcctLabel => 'Название';

  @override
  String get deskSetAcctLabelHint => 'Видно только в этом приложении.';

  @override
  String get deskSetAcctSaveLabel => 'Сохранить название';

  @override
  String get deskSetAcctWalletFolder => 'Папка кошелька';

  @override
  String get deskSetAcctAppFiles => 'Файлы приложения';

  @override
  String get deskSetAcctAppFilesHint => 'Настройки и журнал.';

  @override
  String get deskSetAcctNetwork => 'Сеть';

  @override
  String get deskSetAcctNetworkHint => 'Задаётся при создании кошелька.';

  @override
  String get deskSetAcctRunSetup => 'Запустить настройку…';

  @override
  String get deskSetAcctRemembered => 'Запомнен на этом компьютере';

  @override
  String deskSetAcctRememberedHint(String who) {
    return 'Открывается при запуске без пароля в течение 30 дней с момента настройки. Для отправки пароль всё равно нужен. $who';
  }

  @override
  String get deskSetAcctForget => 'Забыть на этом компьютере';

  @override
  String get deskSetAcctPasswordHint => 'Открывает этот кошелёк.';

  @override
  String get deskSetAcctChangePassword => 'Сменить пароль…';

  @override
  String get deskSetAcctDeleteHint => 'Удаляет его ключи и базу данных.';

  @override
  String get deskSetAcctFolderNotFound => 'Папка не найдена';

  @override
  String deskSetAcctCopyPath(String title) {
    return 'Копировать путь: $title';
  }

  @override
  String deskSetBackupWhenToday(String time) {
    return 'сегодня, $time';
  }

  @override
  String deskSetBackupWhenYesterday(String time) {
    return 'вчера, $time';
  }

  @override
  String deskSetBackupWhenDate(String day, String time) {
    return '$day, $time';
  }

  @override
  String get deskSetBackupNeverExported => 'Экспорта ещё не было.';

  @override
  String deskSetBackupLastExportNothingNew(String when) {
    return 'Последний экспорт: $when · с тех пор ничего нового.';
  }

  @override
  String deskSetBackupLastExportSince(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'с тех пор $count платежа',
      many: 'с тех пор $count платежей',
      few: 'с тех пор $count платежа',
      one: 'с тех пор $count платёж',
    );
    return 'Последний экспорт: $when · $_temp0.';
  }

  @override
  String deskSetBackupWriteFailedHere(String reason) {
    return 'Не удалось записать в папку: $reason. Выберите другую папку.';
  }

  @override
  String deskSetBackupWriteFailedIn(String folder, String reason) {
    return 'Не удалось записать в $folder: $reason. Выберите другую папку.';
  }

  @override
  String get deskSetBackupWriteFailed =>
      'Не удалось записать файл. Выберите другую папку.';

  @override
  String get deskSetBackupExportTitle => 'Экспорт данных кошелька';

  @override
  String get deskSetBackupExportHint =>
      'История платежей, контакты, счета и настройки в файле, который откроет только кошелёк с этой фразой восстановления. Сама фраза возвращает баланс, но не эти данные.';

  @override
  String get deskSetBackupExporting => 'Экспорт…';

  @override
  String get deskSetBackupExportButton => 'Экспорт…';

  @override
  String get deskSetBackupImportTitle => 'Импорт данных кошелька';

  @override
  String get deskSetBackupImportHint =>
      'Возвращает из файла данных кошелька историю платежей, контакты, счета и настройки этого кошелька. Ничего не удаляется; повторный импорт того же файла ничего не меняет.';

  @override
  String get deskSetBackupImportButton => 'Импорт…';

  @override
  String get deskSetBackupCsvHint =>
      'Простая таблица для табличных редакторов. Без шифрования, импортировать нельзя.';

  @override
  String get deskSetBackupSaveDialogTitle => 'Сохранить данные кошелька';

  @override
  String get deskSetBackupNotSaved => 'Не сохранено';

  @override
  String get deskSetBackupInFile => 'В файле';

  @override
  String deskSetBackupInFileCounts(int payments, int contacts) {
    String _temp0 = intl.Intl.pluralLogic(
      payments,
      locale: localeName,
      other: '$payments платежа',
      many: '$payments платежей',
      few: '$payments платежа',
      one: '$payments платёж',
    );
    String _temp1 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts контакта',
      many: '$contacts контактов',
      few: '$contacts контакта',
      one: '$contacts контакт',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get deskSetBackupInFileSub =>
      'Кто кому платил, комиссии, заметки и метки; счета; настройки';

  @override
  String get deskSetBackupNotIn => 'Не входит';

  @override
  String get deskSetBackupNotInValue => 'Фраза восстановления, ключи, пароль';

  @override
  String get deskSetBackupOpensWith => 'Откроет';

  @override
  String get deskSetBackupOpensWithValue =>
      'Этот кошелёк или кошелёк, восстановленный по его фразе восстановления';

  @override
  String get deskSetBackupFile => 'Файл';

  @override
  String get deskSetBackupFileNote => 'Файл содержит всё на текущий момент.';

  @override
  String get deskSetBackupExportDesc =>
      'Файл с историей платежей, контактами, счетами и настройками этого кошелька.';

  @override
  String get deskSetBackupSaved => 'Сохранено';

  @override
  String get deskSetBackupKeepCopy =>
      'Храните копию вне этого компьютера: на флешке, другом диске или в облаке.';

  @override
  String get deskSetBackupOpenFolder => 'Открыть папку';

  @override
  String get deskSetBackupSaving => 'Сохранение…';

  @override
  String get deskSetBackupTryAgain => 'Повторить';

  @override
  String get deskSetBackupSaveAs => 'Сохранить как…';

  @override
  String get deskSetBackupOpenDialogTitle => 'Открыть файл данных кошелька';

  @override
  String get deskSetBackupNothingNew => 'Ничего нового';

  @override
  String deskSetBackupNothingNewBody(String file) {
    return 'Все записи из $file уже есть в кошельке.';
  }

  @override
  String get deskSetBackupImported => 'Импортировано';

  @override
  String deskSetBackupReading(String file) {
    return 'Чтение $file…';
  }

  @override
  String get deskSetBackupNotImported => 'Не импортировано';

  @override
  String get deskSetBackupBringsBack => 'Вернёт';

  @override
  String get deskSetBackupBringsBackValue =>
      'Сведения о платежах и заметки, старые платежи, пропавшие из списка, контакты, счета и настройки';

  @override
  String get deskSetBackupNeeds => 'Нужен';

  @override
  String get deskSetBackupNeedsValue =>
      'Файл этого кошелька (та же фраза восстановления). Сначала восстановите кошелёк по его фразе.';

  @override
  String get deskSetBackupChooseFile => 'Выбрать файл…';

  @override
  String get deskSetBackupImportDesc =>
      'Возвращает историю платежей, контакты, счета и настройки этого кошелька; существующие записи остаются.';

  @override
  String get deskSetBackupSaveCsvDialogTitle => 'Сохранить платежи в CSV';

  @override
  String get deskSetBackupCsvDialogTitle => 'Экспорт в CSV';

  @override
  String get deskSetBackupCsvDialogDesc =>
      'Простая таблица платежей этого кошелька для табличных редакторов.';

  @override
  String deskSetBackupCsvSavedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count платежа',
      many: '$count платежей',
      few: '$count платежа',
      one: '$count платёж',
    );
    return '$_temp0, сначала новые. Суммы в EPIC с 8 знаками после запятой; даты в UTC.';
  }

  @override
  String get deskSetBackupDateError => 'Введите дату в виде 2026-01-31';

  @override
  String get deskSetBackupDateHint => 'ГГГГ-ММ-ДД';

  @override
  String get deskSetBackupRange => 'Период';

  @override
  String get deskSetBackupRangeAll => 'Всё время';

  @override
  String get deskSetBackupRangeThisYear => 'Этот год';

  @override
  String get deskSetBackupRangeLastYear => 'Прошлый год';

  @override
  String get deskSetBackupRangeCustom => 'Свой';

  @override
  String get deskSetBackupFrom => 'С';

  @override
  String get deskSetBackupTo => 'По';

  @override
  String deskSetBackupCsvInfo(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count платежа',
      many: '$count платежей',
      few: '$count платежа',
      one: '$count платёж',
    );
    return '$_temp0 · $file';
  }

  @override
  String deskSetBackupCsvInfoNoCount(String file) {
    return '$file';
  }

  @override
  String get deskSetBackupNotEncrypted => 'Без шифрования.';

  @override
  String get deskSetBackupNotEncryptedBody =>
      'Любой, у кого есть файл, увидит суммы, даты, адреса и заметки.';

  @override
  String deskSetBackupReminderNever(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count платежа не входят в экспортированные данные кошелька.',
      many: '$count платежей не входят в экспортированные данные кошелька.',
      few: '$count платежа не входят в экспортированные данные кошелька.',
      one: '$count платёж не входит в экспортированные данные кошелька.',
    );
    return '$_temp0';
  }

  @override
  String deskSetBackupReminderChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count платежа добавлены или изменены после последнего экспорта данных кошелька.',
      many:
          '$count платежей добавлены или изменены после последнего экспорта данных кошелька.',
      few:
          '$count платежа добавлены или изменены после последнего экспорта данных кошелька.',
      one:
          '$count платёж добавлен или изменён после последнего экспорта данных кошелька.',
    );
    return '$_temp0';
  }

  @override
  String get deskSetBackupReminderBody =>
      'Восстановление по фразе вернёт баланс, но не историю того, кто кому платил.';

  @override
  String get deskSetBackupNotNow => 'Не сейчас';

  @override
  String get deskSetDlgPwChanged => 'Пароль изменён.';

  @override
  String get deskSetDlgPwTitle => 'Сменить пароль';

  @override
  String get deskSetDlgPwDescPlain =>
      'Теперь кошелёк открывается новым паролем, и этот компьютер его больше не запоминает.';

  @override
  String get deskSetDlgPwCurrent => 'Текущий пароль';

  @override
  String get deskSetDlgPwWrong => 'Неверный пароль';

  @override
  String get deskSetDlgPwNew => 'Новый пароль';

  @override
  String get deskSetDlgPwRepeat => 'Повторите новый пароль';

  @override
  String deskSetDlgRemoveToastList(String name) {
    return 'Кошелёк $name убран из списка';
  }

  @override
  String deskSetDlgRemoveToastDeleted(String name) {
    return 'Кошелёк $name удалён';
  }

  @override
  String get deskSetDlgRemoveFilesKept => 'Файлы сохранены.';

  @override
  String deskSetDlgRemoveTitle(String name) {
    return 'Убрать кошелёк $name?';
  }

  @override
  String get deskSetDlgRemoveWhat => 'Что убрать';

  @override
  String get deskSetDlgRemoveFromList => 'Убрать из списка';

  @override
  String deskSetDlgRemoveFromListHint(String folder) {
    return 'Файлы останутся в $folder; «Добавить кошелёк» вернёт его.';
  }

  @override
  String get deskSetDlgDeleteWallet => 'Удалить кошелёк';

  @override
  String deskSetDlgRemoveDeleteHint(String folder) {
    return 'Удаляет его ключи и базу данных из $folder. Восстановить его можно только по фразе восстановления; без неё монеты потеряны.';
  }

  @override
  String get deskSetDlgRemoveUnlock => 'Разблокировать этот кошелёк';

  @override
  String get deskSetDlgRemoveIrreversible => 'Это нельзя отменить';

  @override
  String get deskSetDlgRemoveIrreversibleBody =>
      'Восстановить кошелёк можно только по фразе восстановления; без неё монеты будут потеряны навсегда.';

  @override
  String get deskSetDlgRemoveName => 'Название кошелька';

  @override
  String deskSetDlgRemoveTypeName(String name) {
    return 'Введите $name для подтверждения.';
  }

  @override
  String get deskSetDlgRemoveNameMismatch => 'Название не совпадает';

  @override
  String get deskSetDlgPassword => 'Пароль';

  @override
  String get deskSetDlgPhraseWritten => 'Фраза восстановления записана';

  @override
  String get deskSetDlgRemoving => 'Удаление…';

  @override
  String get deskSetDlgWalletLocked => 'Кошелёк заблокирован';

  @override
  String get deskSetDlgDeleteTitle => 'Удалить этот кошелёк?';

  @override
  String get deskSetDlgDeleteDesc =>
      'Удаляет кошелёк и его сид с этого компьютера. Восстановить его можно только по фразе восстановления; без неё монеты потеряны.';

  @override
  String get deskSetFrameTitle => 'Настройки';

  @override
  String get deskSetFrameSections => 'Разделы настроек';

  @override
  String get deskSetFrameNode => 'Узел';

  @override
  String get deskSetFramePrivacy => 'Приватность';

  @override
  String get deskSetFrameAppearance => 'Внешний вид';

  @override
  String get deskSetFrameThisWallet => 'Этот кошелёк';

  @override
  String get deskSetFrameAllWallets => 'Все кошельки';

  @override
  String get deskSetFramePhrase => 'Фраза восстановления';

  @override
  String get deskSetFrameRescan => 'Сверка баланса';

  @override
  String get deskSetFrameAbout => 'О приложении';

  @override
  String get deskSetFrameHelp => 'Справка';

  @override
  String get deskSetFrameChecking => 'Проверка…';

  @override
  String get deskSetFrameNodeSynced => 'Синхронизирован';

  @override
  String get deskSetFrameNodeSyncing => 'Синхронизация';

  @override
  String get deskSetFrameNever => 'никогда';

  @override
  String get deskSetFrameJustNow => 'только что';

  @override
  String deskSetFrameMinAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count мин назад',
      many: '$count мин назад',
      few: '$count мин назад',
      one: '$count мин назад',
    );
    return '$_temp0';
  }

  @override
  String deskSetFrameHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ч назад',
      many: '$count ч назад',
      few: '$count ч назад',
      one: '$count ч назад',
    );
    return '$_temp0';
  }

  @override
  String deskSetFrameDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дн. назад',
      many: '$count дн. назад',
      few: '$count дн. назад',
      one: '$count дн. назад',
    );
    return '$_temp0';
  }

  @override
  String get deskSetComboOpens => 'Открывает список';

  @override
  String get deskSetComboNoAnswer => 'Ответа пока нет';

  @override
  String deskSetComboUse(String host) {
    return 'Использовать $host';
  }

  @override
  String get deskSetLnodeDidNotStart => 'Узел не запустился';

  @override
  String get deskSetLnodeDidNotStop => 'Узел не остановился';

  @override
  String get deskSetLnodeDidNotRestart => 'Узел не перезапустился';

  @override
  String get deskSetLnodeMoved => 'Данные блокчейна перемещены';

  @override
  String get deskSetLnodeFolderChanged => 'Папка данных изменена';

  @override
  String get deskSetLnodeFolderFailed => 'Папка не изменена';

  @override
  String get deskSetLnodeStart => 'Запустить';

  @override
  String get deskSetLnodeStop => 'Остановить';

  @override
  String get deskSetLnodeRestart => 'Перезапустить';

  @override
  String get deskSetLnodeTabStatus => 'Состояние';

  @override
  String get deskSetLnodeTabPeers => 'Пиры';

  @override
  String get deskSetLnodeWhileSyncing => 'Во время синхронизации';

  @override
  String deskSetLnodeWhileSyncingText(String host) {
    return 'Использовать $host, пока локальный узел не синхронизирован';
  }

  @override
  String get deskSetLnodeChange => 'Изменить…';

  @override
  String deskSetLnodeUseWhileSyncing(String host) {
    return 'Использовать $host во время синхронизации';
  }

  @override
  String get deskSetLnodeDataFolder => 'Папка данных';

  @override
  String deskSetLnodeUsed(String size) {
    return 'Занято $size';
  }

  @override
  String get deskSetLnodeFreeUnknown => 'свободное место неизвестно';

  @override
  String deskSetLnodeFree(String size) {
    return 'свободно $size';
  }

  @override
  String get deskSetLnodeOpen => 'Открыть';

  @override
  String get deskSetLnodeFolderNotOpened => 'Папка не открыта';

  @override
  String get deskSetLnodeChainData => 'Данные блокчейна';

  @override
  String get deskSetLnodeChainPointed =>
      'Этот узел читает папку другой программы; удаляйте данные там.';

  @override
  String get deskSetLnodeChainText =>
      'Используйте данные блокчейна, которые оставил на этом компьютере другой узел Epic, или удалите данные этого узла и загрузите блокчейн заново.';

  @override
  String get deskSetLnodeReuse => 'Использовать найденные…';

  @override
  String get deskSetLnodeDelete => 'Удалить…';

  @override
  String get deskSetLnodeAutostart => 'Запускать с приложением';

  @override
  String get deskSetLnodeAutostartHint =>
      'Запускает узел при запуске приложения и синхронизирует его, пока приложение открыто.';

  @override
  String get deskSetLnodeViewLog => 'Журнал узла';

  @override
  String get deskSetLnodeChangeFolder => 'Сменить папку…';

  @override
  String deskSetLnodeUseMeanwhile(String host) {
    return 'Пока использовать $host';
  }

  @override
  String get deskSetLnodeWaitingPeers => 'ждёт пиров';

  @override
  String get deskSetLnodeSyncingLower => 'синхронизация';

  @override
  String deskSetLnodeStageUsing(String stage, String host) {
    return '$stage · пока используется $host';
  }

  @override
  String get deskSetLnodeNothingUntilSynced =>
      'Пока локальный узел не синхронизирован, ничего нельзя отправить или получить.';

  @override
  String get deskSetLnodeAtTip => 'актуален';

  @override
  String get deskSetLnodeStalledDetail =>
      'нет прогресса 5 мин; один перезапуск уже был';

  @override
  String get deskSetLnodeNoProgress => 'Синхронизация узла не продвигается.';

  @override
  String get deskSetLnodeNoProgressText =>
      'Запустите узел снова или проверьте журнал узла.';

  @override
  String deskSetLnodePortInUse(String port) {
    return 'Порт $port занят другой программой.';
  }

  @override
  String get deskSetLnodePortInUseText =>
      'Закройте другую программу или выберите этот узел в строке «Сервер узла».';

  @override
  String get deskSetLnodeDiskLow => 'На этом томе свободно меньше 2 ГБ.';

  @override
  String get deskSetLnodeDiskLowText =>
      'Освободите место или смените папку данных.';

  @override
  String get deskSetLnodeMissing => 'В этой установке нет программы узла.';

  @override
  String get deskSetLnodeMissingText => 'Переустановите кошелёк.';

  @override
  String get deskSetLnodeStopped => 'Узел остановился сам.';

  @override
  String get deskSetLnodeStoppedText =>
      'Причина может быть в последних строках журнала.';

  @override
  String deskSetLnodeUsesMeanwhile(String host) {
    return 'пока кошелёк использует $host';
  }

  @override
  String get deskSetLnodeNothingUntilRuns =>
      'пока он не запущен, отправить ничего нельзя';

  @override
  String get deskSetLnodeTilePeers => 'Пиры';

  @override
  String get deskSetLnodeTileSync => 'Синхронизация';

  @override
  String get deskSetLnodeTileDownload => 'Загрузка';

  @override
  String deskSetLnodeSoFar(String size) {
    return 'всего $size';
  }

  @override
  String get deskSetLnodeTileDisk => 'Блокчейн на диске';

  @override
  String deskSetLnodeThisSession(String size) {
    return '+$size за сеанс';
  }

  @override
  String deskSetLnodeVersion(String version) {
    return 'Версия $version';
  }

  @override
  String deskSetLnodeRunning(String duration) {
    return 'работает $duration';
  }

  @override
  String deskSetLnodeStoppedAt(String time) {
    return 'остановлен в $time';
  }

  @override
  String deskSetLnodePeersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пира',
      many: '$count пиров',
      few: '$count пира',
      one: '$count пир',
    );
    return '$_temp0';
  }

  @override
  String deskSetLnodeMoving(String done, String total) {
    return 'Перемещение данных блокчейна · $done из $total';
  }

  @override
  String get deskSetLnodeConnectingPeers => 'Подключение к пирам';

  @override
  String deskSetLnodeStartedSecAgo(int seconds) {
    return 'запущен $seconds с назад';
  }

  @override
  String deskSetLnodeStartedAgo(String duration) {
    return 'запущен $duration назад';
  }

  @override
  String get deskSetLnodeSettingsChanged => 'Настройки изменены.';

  @override
  String get deskSetLnodeSettingsChangedText =>
      'Изменения вступят в силу после перезапуска.';

  @override
  String get deskSetLnodeSampled =>
      'Обновляется каждые 30 с, пока открыта эта страница.';

  @override
  String get deskSetLnodeTomlEdited =>
      'epic-server.toml изменён вручную; настройки пиров и папки здесь не действуют.';

  @override
  String get deskSetLnodeSyncProgress => 'Ход синхронизации';

  @override
  String get deskSetLnodeStepHeaders => 'Заголовки';

  @override
  String get deskSetLnodeStepChainState => 'Состояние';

  @override
  String get deskSetLnodeStepBlocks => 'Блоки';

  @override
  String get deskSetLnodeStepsNone => 'Шаги синхронизации: ни один не начат';

  @override
  String deskSetLnodeStepOf(int n, String name) {
    return 'Шаг синхронизации $n из 4: $name';
  }

  @override
  String deskSetLndAskTitle(String host) {
    return 'Использовать $host, пока локальный узел не синхронизирован?';
  }

  @override
  String deskSetLndAskDesc(String host) {
    return '$host, публичный узел, может заменить локальный, пока тот не синхронизируется.';
  }

  @override
  String get deskSetLndAskNote =>
      'Вопрос задаётся один раз. Узел и выбор можно изменить в разделе «Настройки › Узел › Во время синхронизации».';

  @override
  String get deskSetLndAskWait => 'Ждать локальный узел';

  @override
  String deskSetLndAskUse(String host) {
    return 'Использовать $host';
  }

  @override
  String get deskSetLndPickTitle => 'Узел на время синхронизации';

  @override
  String get deskSetLndPickDesc =>
      'Публичный узел, который кошелёк использует, пока локальный узел не синхронизирован.';

  @override
  String get deskSetLndDeleted => 'Данные блокчейна удалены';

  @override
  String deskSetLndFreed(String size) {
    return 'Освобождено $size';
  }

  @override
  String get deskSetLndNotDeleted => 'Данные блокчейна не удалены';

  @override
  String get deskSetLndDeleteTitle => 'Удалить данные блокчейна';

  @override
  String deskSetLndDeleteDesc(String size, String path) {
    return 'Удаляет $size из $path; при следующем запуске блокчейн загрузится заново. Ключи и история остаются.';
  }

  @override
  String deskSetLndDeleteDescNoSize(String path) {
    return 'Удаляет данные блокчейна из $path. Узел остановится, и при следующем запуске весь блокчейн загрузится заново (несколько часов). Ключи и история кошелька не затрагиваются.';
  }

  @override
  String deskSetLndTypeToConfirm(String word) {
    return 'Введите «$word» для подтверждения';
  }

  @override
  String deskSetLndTypeToConfirmLabel(String word) {
    return 'Введите $word для подтверждения';
  }

  @override
  String get deskSetLndSourceCli => 'epic (узел для командной строки)';

  @override
  String get deskSetLndSourceGui => 'Epic GUI';

  @override
  String get deskSetLndSourceBundled => 'старый Epic Wallet';

  @override
  String get deskSetLndSourceCustom => 'другая папка';

  @override
  String get deskSetLndInUse => 'Данные блокчейна используются';

  @override
  String get deskSetLndNotInUse => 'Папка не используется';

  @override
  String get deskSetLndReuseTitle => 'Найдены данные блокчейна';

  @override
  String get deskSetLndReuseDesc =>
      'Другой узел Epic оставил здесь данные блокчейна. Локальный узел может читать эту папку вместо загрузки блокчейна.';

  @override
  String get deskSetLndLooking => 'Поиск…';

  @override
  String deskSetLndLastWritten(String date) {
    return 'последняя запись $date';
  }

  @override
  String get deskSetLndLocked => 'Используется другой программой';

  @override
  String get deskSetLndNothingCopied =>
      'Ничего не копируется: узел читает эту папку, а «Удалить данные блокчейна» для неё отключено.';

  @override
  String get deskSetLndFresh => 'Загрузить заново';

  @override
  String deskSetLndFreshLine(String size) {
    return 'В собственную папку кошелька. Около $size.';
  }

  @override
  String get deskSetLndLogTitle => 'Журнал узла';

  @override
  String get deskSetLndReading => 'Чтение…';

  @override
  String get deskSetLndLogNote =>
      'Последние 200 строк epic-server.log из папки данных. Новые внизу.';

  @override
  String get deskSetLndBadFolder => 'Эта папка не подходит';

  @override
  String get deskSetLndChooseAnother => 'Выбрать другую';

  @override
  String deskSetLndMoveTitle(String size, String folder) {
    return 'Переместить $size в $folder?';
  }

  @override
  String get deskSetLndMoveDesc =>
      'Узел остановится на время перемещения, затем запустится из новой папки.';

  @override
  String get deskSetLndStartFresh => 'Начать там заново';

  @override
  String get deskSetLndMove => 'Переместить';

  @override
  String get deskSetLndProbNotEmpty => 'Папка не пустая.';

  @override
  String get deskSetLndProbInsideSource => 'Она внутри текущей папки.';

  @override
  String get deskSetLndProbSourceInside =>
      'Текущая папка находится внутри неё.';

  @override
  String deskSetLndProbSpace(String needed, String free) {
    return 'Недостаточно места: нужно $needed, свободно $free.';
  }

  @override
  String deskSetLndProbSpaceUnknown(String needed) {
    return 'Недостаточно места: нужно $needed, сколько свободно — неизвестно.';
  }

  @override
  String get deskSetLndProbLocked => 'Её занимает другая программа.';

  @override
  String get deskSetLndProbMissing => 'Текущих данных блокчейна нет.';

  @override
  String get deskSetLndProbNotWritable => 'В неё нельзя записывать.';

  @override
  String get deskSetLndProbIncomplete => 'Текущие данные блокчейна неполные.';

  @override
  String get deskSetLndProbForeign => 'Там данные блокчейна другой программы.';

  @override
  String get deskSetPeersBannedToast => 'Пир заблокирован';

  @override
  String get deskSetPeersUnbannedToast => 'Пир разблокирован';

  @override
  String deskSetPeersNotAddress(String port) {
    return 'Это не IP-адрес с портом, например 203.0.113.5:$port.';
  }

  @override
  String get deskSetPeersAlreadyPreferred => 'Уже в предпочтительных.';

  @override
  String deskSetPeersMaxRange(int min, int max) {
    return 'От $min до $max.';
  }

  @override
  String get deskSetPeersReading => 'Чтение пиров…';

  @override
  String deskSetPeersSummary(int connected, int inbound, int outbound) {
    return 'Подключено $connected · входящих $inbound · исходящих $outbound';
  }

  @override
  String deskSetPeersSummaryBanned(
    int connected,
    int inbound,
    int outbound,
    int banned,
  ) {
    return 'Подключено $connected · входящих $inbound · исходящих $outbound · заблокировано $banned';
  }

  @override
  String get deskSetPeersIn => 'вх.';

  @override
  String get deskSetPeersOut => 'исх.';

  @override
  String get deskSetPeersBan => 'Заблокировать';

  @override
  String get deskSetPeersColAddress => 'Адрес';

  @override
  String get deskSetPeersColDirection => 'Направл.';

  @override
  String get deskSetPeersColVersion => 'Версия';

  @override
  String get deskSetPeersColHeight => 'Высота';

  @override
  String get deskSetPeersColFirstSeen => 'Впервые';

  @override
  String get deskSetPeersNone => 'Нет подключённых пиров.';

  @override
  String deskSetPeersMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count',
      many: 'Ещё $count',
      few: 'Ещё $count',
      one: 'Ещё $count',
    );
    return '$_temp0';
  }

  @override
  String deskSetPeersRefreshed(int seconds) {
    return 'Обновляется каждые $seconds с';
  }

  @override
  String get deskSetPeersBanned => 'Заблокированные';

  @override
  String deskSetPeersBannedAt(String time) {
    return 'заблокирован в $time';
  }

  @override
  String get deskSetPeersUnban => 'Разблокировать';

  @override
  String get deskSetPeersPreferred => 'Предпочтительные пиры';

  @override
  String get deskSetPeersPreferredLabel =>
      'Предпочтительный пир, IP-адрес и порт';

  @override
  String get deskSetPeersAdd => 'Добавить';

  @override
  String get deskSetPeersMaxIn => 'Макс. входящих';

  @override
  String get deskSetPeersMaxInLabel => 'Максимум входящих пиров';

  @override
  String get deskSetPeersMaxOut => 'Макс. исходящих';

  @override
  String get deskSetPeersMaxOutLabel => 'Максимум исходящих пиров';

  @override
  String deskSetPeersPreferredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Предпочтительных $count:',
      many: 'Предпочтительных $count:',
      few: 'Предпочтительных $count:',
      one: 'Предпочтительных $count:',
    );
    return '$_temp0';
  }

  @override
  String deskSetPeersForget(String peer) {
    return 'Забыть $peer';
  }

  @override
  String deskSetPeersNote(int min, int max, int def) {
    return 'Макс. входящих и исходящих: от $min до $max (по умолчанию $def).';
  }

  @override
  String get deskSetLndDeleteQuestion => 'Удалить данные блокчейна?';

  @override
  String get deskSetLogsMemoryOnly => 'Журнал хранится только в памяти.';

  @override
  String get deskSetLogsClearTitle => 'Очистить журналы?';

  @override
  String get deskSetLogsClearDesc =>
      'Удаляет файлы журналов. В отчёт, отправленный позже, попадёт только то, что записано с этого момента.';

  @override
  String get deskSetLogsClear => 'Очистить журналы';

  @override
  String get deskSetLogsCleared => 'Журналы очищены';

  @override
  String deskSetLogsToday(String time) {
    return '$time сегодня';
  }

  @override
  String deskSetLogsTomorrow(String time) {
    return '$time завтра';
  }

  @override
  String get deskSetLogsTitle => 'Журналы';

  @override
  String get deskSetLogsLevel => 'Уровень журнала';

  @override
  String get deskSetLogsLevelNormal =>
      'Обычный. «Подробный» хранит больше строк на диске в течение 24 часов; в файле могут быть адреса, в отчётах их нет.';

  @override
  String deskSetLogsLevelDetailed(String until) {
    return 'Подробный до $until, затем обычный. В файле могут быть адреса; в отчётах их нет.';
  }

  @override
  String deskSetLogsLevelDetailedCore(String until) {
    return 'Подробный до $until, затем обычный. В файле могут быть адреса; в отчётах их нет. Строки ядра кошелька станут подробными со следующего запуска приложения.';
  }

  @override
  String get deskSetLogsNormal => 'Обычный';

  @override
  String get deskSetLogsDetailed => 'Подробный';

  @override
  String get deskSetLogsFiles => 'Файлы журнала';

  @override
  String deskSetLogsSize(String size, String max) {
    return 'Текущий размер $size из $max. Хранится ещё один старый файл.';
  }

  @override
  String get deskSetLogsOpenFolder => 'Открыть папку журналов';

  @override
  String deskSetNodePortNote(String port) {
    return 'Проверьте адрес и порт (обычно $port).';
  }

  @override
  String deskSetNodeListNote(String site) {
    return 'Состояние по данным $site; задержка измерена с этого компьютера.';
  }

  @override
  String get deskSetNodeRowNotSetUp => 'Не настроен';

  @override
  String get deskSetNodeRowStopped => 'Остановлен';

  @override
  String get deskSetNodeRowStarting => 'Запуск';

  @override
  String deskSetNodeRowSyncingPct(String percent) {
    return 'Синхронизация $percent';
  }

  @override
  String get deskSetNodeRowStalled => 'Застрял';

  @override
  String get deskSetNodeRowFailed => 'Ошибка';

  @override
  String get deskSetNodeLocalInUse => 'Используется локальный узел';

  @override
  String get deskSetNodeLocalInUseText =>
      'Он загружает весь блокчейн. Нужно 5 ГБ свободного места.';

  @override
  String get deskSetNodeLocalNode => 'Локальный узел';

  @override
  String get deskSetNodeGroupComputer => 'Этот компьютер';

  @override
  String get deskSetNodeServer => 'Сервер узла';

  @override
  String get deskSetNodeServerHint =>
      'Узел, через который кошелёк читает блокчейн и отправляет платежи.';

  @override
  String get deskSetNodeBackground => 'Синхронизация в фоне';

  @override
  String get deskSetNodeBackgroundHint =>
      'После закрытия окна узел продолжает синхронизацию. Приложение остаётся в области уведомлений.';

  @override
  String get deskSetPhraseNotCopied => 'Не скопировано';

  @override
  String get deskSetPhraseClipboardRefused => 'Буфер обмена не принял текст.';

  @override
  String get deskSetPhraseCopied => 'Фраза скопирована';

  @override
  String get deskSetPhraseCleared => 'Буфер обмена очистится через 60 с.';

  @override
  String get deskSetPhraseEnterPassword => 'Введите пароль.';

  @override
  String get deskSetPhraseWrongPassword => 'Неверный пароль.';

  @override
  String get deskSetPhraseIntro =>
      'Запишите эти слова на бумаге по порядку. Только с их помощью можно восстановить этот кошелёк.';

  @override
  String get deskSetPhrasePanel => 'Введите пароль, чтобы показать слова';

  @override
  String get deskSetPhraseShowWords => 'Показать фразу восстановления';

  @override
  String deskSetPhraseWordsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Фраза восстановления, $count слова',
      many: 'Фраза восстановления, $count слов',
      few: 'Фраза восстановления, $count слова',
      one: 'Фраза восстановления, $count слово',
    );
    return '$_temp0';
  }

  @override
  String get deskSetPhraseShowQr => 'Показать QR-код';

  @override
  String get deskSetPhraseHideWords => 'Скрыть фразу восстановления';

  @override
  String deskSetPhraseHidesIn(int seconds) {
    return 'Скроется через $seconds с';
  }

  @override
  String get deskSetPhraseBackUp => 'Сохраните фразу';

  @override
  String get deskSetPhraseBackUpText =>
      'Любой, у кого есть эти слова, может забрать монеты. Убедитесь, что никто не видит экран.';

  @override
  String get deskSetPrivTor => 'Tor';

  @override
  String deskSetPrivUseStatus(String site) {
    return 'Использовать $site';
  }

  @override
  String get deskSetPrivUseStatusHint =>
      'Показывает, какие узлы и серверы Epicbox в сети, по публичному списку на status.btlabs.uk.';

  @override
  String deskSetRecvMethodOnFailed(String method) {
    return '$method: не удалось включить';
  }

  @override
  String deskSetRecvMethodOffFailed(String method) {
    return '$method: не удалось выключить';
  }

  @override
  String get deskSetRecvServerNotChanged => 'Сервер не изменён';

  @override
  String get deskSetRecvReceiving => 'Приём';

  @override
  String deskSetRecvSwitching(String method) {
    return 'Переключение приёма: $method';
  }

  @override
  String deskSetRecvMethodReceiving(String method) {
    return 'Приём: $method';
  }

  @override
  String get deskSetRecvNotSaved => 'Не сохранено';

  @override
  String get deskSetRecvAutostart => 'Запускать с кошельком';

  @override
  String get deskSetRecvAutostartHint => 'Включается при разблокировке.';

  @override
  String deskSetRecvMethodAutostart(String method) {
    return '$method: запускать с кошельком';
  }

  @override
  String get deskSetRecvEpicboxText =>
      'Сервер Epicbox хранит платежи, пока кошелёк не откроется.';

  @override
  String get deskSetRecvEpicboxServer => 'Старый сервер Epicbox';

  @override
  String get deskSetRecvEpicboxServerHint =>
      'Используемый сервер — часть вашего старого адреса Epicbox. Меняете его только вы.';

  @override
  String get deskSetRecvSwitchingServer => 'Переключение сервера Epicbox…';

  @override
  String deskSetRecvListNote(String site) {
    return 'Состояние по данным $site.';
  }

  @override
  String get deskSetRecvHttpText =>
      'Напрямую из другого кошелька на веб-адрес этого компьютера, пока этот кошелёк открыт.';

  @override
  String get deskSetRecvHttpOffTitle => 'Выключено, пока включён Tor';

  @override
  String get deskSetRecvHttpOffText =>
      'Платежи напрямую из другого кошелька вместо этого приходят на адрес «Ссылка · Tor».';

  @override
  String get deskSetHttpNotChanged => 'Не изменено';

  @override
  String get deskSetHttpPortError => 'Порт должен быть от 1024 до 65535';

  @override
  String get deskSetHttpGuideHelp => 'Приём из интернета: как это работает';

  @override
  String get deskSetHttpPort => 'Порт';

  @override
  String deskSetHttpPortHint(String port) {
    return 'От 1024 до 65535. По умолчанию $port.';
  }

  @override
  String get deskSetHttpPortLabel => 'Порт HTTP';

  @override
  String get deskSetHttpGuideTitle => 'Приём из интернета';

  @override
  String get deskSetHttpGuideNowPublic => 'Сейчас: из интернета.';

  @override
  String get deskSetHttpGuideNowLocal =>
      'Сейчас: только локально. Адрес HTTP доступен только программам на этом компьютере.';

  @override
  String get deskSetHttpStep1 => 'Слушать на всех интерфейсах';

  @override
  String deskSetHttpStep1Text(String port) {
    return 'Кошелёк отвечает на 0.0.0.0, порт $port, и другие устройства могут отправлять на него платежи.';
  }

  @override
  String get deskSetHttpStep2 => 'Перенаправить порт';

  @override
  String deskSetHttpStep2Text(String port) {
    return 'На странице роутера (часто 192.168.1.1) найдите «Перенаправление портов» (Port forwarding) и перенаправьте TCP $port на этот компьютер.';
  }

  @override
  String get deskSetHttpStep3 => 'Поделиться публичным адресом';

  @override
  String deskSetHttpStep3Text(String port) {
    return 'Отправители используют http://<публичный IP>:$port. Публичный IP может меняться.';
  }

  @override
  String get deskSetHttpNoRouter => 'Без настройки роутера?';

  @override
  String get deskSetHttpNoRouterText =>
      'Tor работает откуда угодно, ничего перенаправлять не нужно.';

  @override
  String get deskSetHttpTurnOnTor => 'Включить Tor';

  @override
  String get deskSetHttpExposed =>
      'Открыт только API приёма. Обычный HTTP не шифруется.';

  @override
  String get deskSetHttpBackLocal => 'Снова только локально';

  @override
  String get deskSetReportNotSent => 'Отчёт не отправлен. Попробуйте ещё раз.';

  @override
  String get deskSetReportSaveDialog => 'Сохранить отчёт';

  @override
  String get deskSetReportSaved =>
      'Сохранено. Секретные данные удалены, без шифрования.';

  @override
  String get deskSetReportNotSaved => 'Файл не сохранён. Попробуйте ещё раз.';

  @override
  String get deskSetReportText => 'Текст отчёта';

  @override
  String deskSetReportAppLog(String size) {
    return 'Журнал приложения (последние $size)';
  }

  @override
  String get deskSetReportSent => 'Отчёт отправлен';

  @override
  String get deskSetReportArrived => 'Отчёт получен.';

  @override
  String deskSetReportArrivedRef(String id) {
    return 'Отчёт получен. Его номер: $id.';
  }

  @override
  String get deskSetReportDescribe => 'Опишите, что произошло.';

  @override
  String get deskSetReportTitle => 'Сообщить о проблеме';

  @override
  String get deskSetReportDesc =>
      'Зашифрован, чтобы прочитать его мог только разработчик. «Сохранить в файл» сохраняет незашифрованную копию.';

  @override
  String get deskSetReportWhat => 'Что произошло';

  @override
  String get deskSetReportWhatHint =>
      'Что вы делали, чего ожидали и что произошло вместо этого';

  @override
  String get deskSetReportAttach => 'Приложить журналы';

  @override
  String get deskSetReportAttachHint =>
      'Последняя часть журнала приложения, без фразы восстановления, пароля и других секретных данных.';

  @override
  String get deskSetReportSentWhat => 'Что отправляется';

  @override
  String get deskSetReportNotSentTitle => 'Не отправлено';

  @override
  String get deskSetReportOff => 'В этой сборке отправка отключена';

  @override
  String get deskSetReportSaveToFile => 'Сохранить в файл';

  @override
  String get deskSetReportSend => 'Отправить';

  @override
  String get deskSetRescanComplete => 'Сканирование завершено';

  @override
  String get deskSetRescanStoppedLine => 'Сканирование остановлено';

  @override
  String get deskSetRescanLog => 'Журнал сверки';

  @override
  String get deskSetRescanText =>
      'Заново ищет в блокчейне монеты этого кошелька. Используйте, если баланс выглядит неверным.';

  @override
  String get deskSetRescanDeleteUnconfirmed => 'Удалить неподтверждённые';

  @override
  String get deskSetRescanDeleteHint =>
      'Также отменяет каждый открытый платёж и разблокирует его монеты. Платёж, уже опубликованный в сети, отменяется возвратом его монет в этот кошелёк, за это взимается комиссия.';

  @override
  String get deskSetRescanScanning =>
      'Сканирование блокчейна. Кошельком можно пользоваться; баланс обновится по окончании.';

  @override
  String get deskSetRescanStopping => 'Остановка…';

  @override
  String deskSetRescanChecking(int percent) {
    return 'Проверка… $percent %';
  }

  @override
  String get deskSetRescanFailed => 'Сканирование не удалось';

  @override
  String get deskSetRescanNoneFound => 'Неподтверждённых платежей не найдено.';

  @override
  String get deskSetRescanCancelled =>
      'Неподтверждённые платежи отменены, монеты разблокированы.';

  @override
  String get deskSetRescanNotRead => 'Не прочитано';

  @override
  String get deskSetRescanFinished => 'Сверка завершена';

  @override
  String get deskSetRescanUpToDate => 'Баланс актуален.';

  @override
  String get deskSetRescanResumed =>
      'Сканирование продолжилось с места остановки; числа относятся к этой части.';

  @override
  String get deskSetRescanStoppedEarly =>
      'Остановлено до конца. Баланс прочитан заново; запустите снова, чтобы продолжить.';

  @override
  String get deskSetRescanNotDeleted =>
      'Неподтверждённые платежи не отменены: это выполняется только после полного сканирования.';

  @override
  String get deskSetRescanBefore => 'Баланс до';

  @override
  String get deskSetRescanAfter => 'Баланс после';

  @override
  String get deskSetRescanFound => 'Найдено выходов';

  @override
  String get deskSetRescanRestored => 'Восстановлено';

  @override
  String get deskSetRescanRevived => 'Снова разблокировано';

  @override
  String get deskSetRescanUnlocked => 'Разблокировано';

  @override
  String get deskSetRescanDeleted => 'Удалено';

  @override
  String deskSetWalletsAddedBack(String name) {
    return 'Кошелёк $name снова в списке';
  }

  @override
  String get deskSetWalletsNotAddedBack => 'Не возвращён в список';

  @override
  String get deskSetWalletsOpenNow => 'Открыт';

  @override
  String get deskSetWalletsFolderMissing => 'Нет папки';

  @override
  String deskSetWalletsShowFolder(String name) {
    return 'Показать кошелёк $name в папке';
  }

  @override
  String deskSetWalletsRemove(String name) {
    return 'Убрать кошелёк $name…';
  }

  @override
  String get deskSetWalletsRemovedGroup => 'Убраны из списка';

  @override
  String get deskSetWalletsAddBack => 'Вернуть в список';

  @override
  String get deskSetWalletsAdd => 'Добавить кошелёк';

  @override
  String get deskSetWalletsCreate => 'Создать кошелёк';

  @override
  String get deskSetWalletsCreateText =>
      'Новый кошелёк с новой фразой восстановления.';

  @override
  String get deskSetWalletsImport => 'Импортировать кошельки';

  @override
  String get deskSetWalletsImportText => 'Из старого Epic Wallet или из папки';

  @override
  String get deskSetWalletsRestore => 'Восстановить по фразе';

  @override
  String get deskSetWalletsRestoreText => 'По фразе восстановления';

  @override
  String get deskSetupConfirmPassword => 'Повторите пароль';

  @override
  String get deskSetupPasswordShort => 'Не меньше 8 символов';

  @override
  String get deskSetupPasswordsDiffer => 'Пароли не совпадают';

  @override
  String get deskSetupBack => 'Назад';

  @override
  String get deskSetupNewWalletAdded => 'Новый кошелёк добавлен.';

  @override
  String get deskSetupCapsLock => 'Включён Caps Lock';

  @override
  String deskSetupStepSem(int number, int total, String label) {
    return 'Шаг $number из $total: $label';
  }

  @override
  String get deskSetupTryAgain => 'Повторить';

  @override
  String get deskSetupNotSaved => 'Не сохранено';

  @override
  String get deskSetupStepPrefs => 'Параметры';

  @override
  String get deskSetupStepNode => 'Узел';

  @override
  String get deskSetupStepEpicbox => 'Epicbox';

  @override
  String get deskSetupAgain =>
      'Повторная настройка. Ничего не изменится до нажатия «Сохранить настройки» на последнем шаге.';

  @override
  String get deskSetupNodeTitle => 'Выберите узел';

  @override
  String get deskSetupNodeLead =>
      'Кошелёк читает блокчейн и отправляет платежи через узел Epic.';

  @override
  String get deskSetupLocalTitle => 'Локальный узел';

  @override
  String get deskSetupLocalLead =>
      'Что значит запускать узел здесь и какой узел использовать.';

  @override
  String get deskSetupEpicboxTitle => 'Epicbox';

  @override
  String get deskSetupSideTitle => 'Настройка';

  @override
  String get deskSetupBackToWallet => 'Назад к кошельку';

  @override
  String get deskSetupSave => 'Сохранить настройки';

  @override
  String get deskSetupNodeServer => 'Сервер узла';

  @override
  String get deskSetupCheckingNodes => 'Проверка узлов…';

  @override
  String get deskSetupPickNode => 'Выберите узел';

  @override
  String get deskSetupRemoteNode => 'Удалённый узел';

  @override
  String get deskSetupRemoteNodeText => 'Любой публичный узел. Готов сразу.';

  @override
  String get deskSetupLocalNodeText =>
      'Работает на этом компьютере: приватно, но нужны место на диске и первая синхронизация.';

  @override
  String get deskSetupEpicboxText =>
      'Сервер Epicbox хранит платежи, пока кошелёк не откроется.';

  @override
  String get deskSetupEpicboxServer => 'Старый сервер Epicbox';

  @override
  String deskSetupSaveStartsFallback(String node) {
    return 'Сохранение запустит узел; пока он не синхронизирован, его заменяет $node.';
  }

  @override
  String get deskSetupSaveStarts =>
      'Сохранение запустит узел. Первая синхронизация занимает несколько часов; кошелёк тем временем откроется.';

  @override
  String get deskSetAboutLicencesLead =>
      'Программы с открытым исходным кодом в этом кошельке, каждая под своей лицензией.';

  @override
  String get deskSetAboutLicenceApp => 'BT Wallet от BT Labs: Apache-2.0.';

  @override
  String get deskSetAboutBrowserNotOpened => 'Браузер не открылся';

  @override
  String get deskSetAboutOpen => 'Открыть';

  @override
  String deskSetAboutVersion(String version) {
    return 'Версия $version';
  }

  @override
  String deskSetAboutNode(String version) {
    return 'Узел $version';
  }

  @override
  String get deskSetAboutLicences => 'Лицензии';

  @override
  String get deskSetAboutSource => 'Исходный код';

  @override
  String get deskSetAboutView => 'Открыть';

  @override
  String deskSetAboutChecked(String ago) {
    return 'Проверено $ago.';
  }

  @override
  String deskSetAboutLatest(String version) {
    return '$version — последняя версия';
  }

  @override
  String deskSetAboutAvailable(String version) {
    return 'Доступно обновление: $version';
  }

  @override
  String get deskSetAboutCouldNotCheck => 'Не удалось проверить';

  @override
  String get deskSetAboutUpdates => 'Обновления';

  @override
  String get deskSetAboutCheckNow => 'Проверить';

  @override
  String get deskSetAboutAgoNow => 'только что';

  @override
  String deskSetAboutAgoMin(int count) {
    return '$count мин назад';
  }

  @override
  String deskSetAboutAgoHours(int count) {
    return '$count ч назад';
  }

  @override
  String deskSetAboutAgoDays(int count) {
    return '$count дн. назад';
  }

  @override
  String get deskSetAboutCopyLink => 'Копировать ссылку';

  @override
  String get deskSetAppearTheme => 'Тема';

  @override
  String get deskSetAppearThemeHint =>
      '«Системная» следует настройке компьютера.';

  @override
  String get deskSetAppearSystem => 'Системная';

  @override
  String get deskSetAppearDark => 'Тёмная';

  @override
  String get deskSetAppearLight => 'Светлая';

  @override
  String get deskSetAppearScale => 'Масштаб интерфейса';

  @override
  String get deskSetAppearScaleHint =>
      'Текст и элементы управления крупнее или мельче. Применяется сразу.';

  @override
  String get deskSetAppearLanguage => 'Язык';

  @override
  String get deskSetAppearLanguageHint => 'Применяется сразу.';

  @override
  String get deskSetAppearHideHint => 'Показывает точки вместо баланса и сумм.';

  @override
  String deskSetHelpNoMatchText(String query) {
    return 'Нет тем по запросу «$query». Попробуйте другое слово.';
  }

  @override
  String deskSetHelpFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $count темы',
      many: 'Найдено $count тем',
      few: 'Найдено $count темы',
      one: 'Найдена $count тема',
    );
    return '$_temp0';
  }

  @override
  String get deskSetHelpNoMatch => 'Темы не найдены';

  @override
  String get deskSetHelpReportText =>
      'Опишите, что пошло не так; можно приложить очищенный журнал приложения, зашифрованный для разработчика.';

  @override
  String get deskSetHelpShowLess => 'Свернуть';

  @override
  String get deskSetHelpReadMore => 'Читать дальше';

  @override
  String get deskSetHelpEb1 =>
      'Кошелёк отправителя передаёт платёж в Epicbox и блокирует выходы.';

  @override
  String get deskSetHelpEb2 =>
      'Epicbox доставляет его, когда кошелёк получателя в сети. Тот добавляет свою часть и подписывает.';

  @override
  String get deskSetHelpEb3 =>
      'Кошелёк получателя отправляет его обратно в Epicbox.';

  @override
  String get deskSetHelpEb4 =>
      'Epicbox передаёт его обратно кошельку отправителя.';

  @override
  String get deskSetHelpSigns =>
      'Кошелёк отправителя тоже подписывает, завершает транзакцию и публикует её в сети.';

  @override
  String deskSetHelpFinal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Сеть включает её в блок. После $count подтверждения она окончательна.',
      many:
          'Сеть включает её в блок. После $count подтверждений она окончательна.',
      few:
          'Сеть включает её в блок. После $count подтверждений она окончательна.',
      one:
          'Сеть включает её в блок. После $count подтверждения она окончательна.',
    );
    return '$_temp0';
  }

  @override
  String get deskSetHelpFile1 =>
      'Кошелёк отправителя сохраняет файл платежа и блокирует выходы. Файл передаётся получателю любым способом.';

  @override
  String get deskSetHelpFile2 =>
      'Кошелёк получателя открывает его, добавляет свою часть, подписывает и сохраняет файл ответа.';

  @override
  String get deskSetHelpFile3 => 'Файл ответа возвращается к отправителю.';

  @override
  String get deskSetHelpFile4 =>
      'Отправитель открывает файл ответа на странице «Завершить по файлу ответа».';

  @override
  String get deskSetHelpSender => 'Отправитель';

  @override
  String get deskSetHelpFile => 'Передача файла';

  @override
  String get deskSetHelpRecipient => 'Получатель';

  @override
  String get deskSetHelpNetwork => 'Сеть';

  @override
  String get deskSetHelpTravels => 'Путь транзакции';

  @override
  String get deskSetHelpOverEpicbox => 'Через Epicbox';

  @override
  String get deskSetHelpWithFile => 'Файлом';

  @override
  String deskSetHelpStep(int number, int total) {
    return 'Шаг $number из $total';
  }

  @override
  String get deskSetHelpSearch => 'Поиск по справке';

  @override
  String get deskSetHelpSearchKeys =>
      'Нажмите /, чтобы искать. Esc очищает поиск.';

  @override
  String get deskSetHelpSearchHint => 'Например: файл, подтверждения, фраза';

  @override
  String get deskSetHelpClear => 'Очистить поиск';

  @override
  String get deskSetHelpTourAgain => 'Показать тур снова';

  @override
  String deskSetHelpTopics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count темы',
      many: '$count тем',
      few: '$count темы',
      one: '$count тема',
    );
    return '$_temp0';
  }

  @override
  String get deskErrSecretProtect =>
      'Windows не удалось защитить секреты кошелька (DPAPI отказал), поэтому ничего не сохранено. Войдите в Windows на этом компьютере под обычной учётной записью, а не через удалённый или служебный сеанс, и попробуйте снова.';

  @override
  String get deskKeyringMissingTitle => 'Связка ключей не найдена';

  @override
  String get deskKeyringMissingText =>
      'BT Wallet хранит свои настройки и запечатанный пароль кошелька в системной связке ключей, но ни одна не ответила. Установите или запустите связку ключей (GNOME Keyring или KWallet) либо используйте сеанс рабочего стола, где она работает, затем нажмите «Повторить».';

  @override
  String get deskKeyringLockedTitle => 'Связка ключей заблокирована';

  @override
  String get deskKeyringLockedText =>
      'BT Wallet хранит свои настройки и запечатанный пароль кошелька в системной связке ключей, а она заблокирована. Нажмите «Разблокировать сейчас», чтобы система запросила пароль связки ключей, или разблокируйте её другим способом и нажмите «Повторить».';

  @override
  String get deskKeyringUnlockNow => 'Разблокировать сейчас';

  @override
  String get txStatusNotDelivered => 'Не доставлено';

  @override
  String get txDetailsNotDeliveredBody =>
      'Этот платёж ещё не дошёл до сервера Epicbox, поэтому получатель его не получил. Монеты остаются заблокированными, пока платёж не отправят повторно или не отменят.';

  @override
  String get txDetailsSendAgainDone =>
      'Отправлено снова. Платёж завершится, когда кошелёк получателя выйдет в сеть.';

  @override
  String get deskTxThisWallet => 'Этот кошелёк';

  @override
  String get deskErrOldLinks =>
      'В папке этого кошелька есть ссылки, поэтому он не импортируется. Восстановите его по фразе восстановления.';

  @override
  String get deskErrOldIncomplete =>
      'Папку этого кошелька не удалось прочитать полностью, поэтому он не импортируется. Восстановите его по фразе восстановления.';

  @override
  String get deskErrOldSeedTooLarge =>
      'Файл wallet.seed слишком велик для сида кошелька.';

  @override
  String get deskErrSendUnbuildable =>
      'Эту транзакцию нельзя собрать из доступных монет.';

  @override
  String get deskErrNothingToConsolidate =>
      'Нечего объединять: доступно меньше двух выходов.';

  @override
  String deskSetReportFileNone(String name) {
    return '$name (не включён)';
  }

  @override
  String deskSetReportFileAll(String name, String size) {
    return '$name (целиком, $size)';
  }

  @override
  String deskSetReportFilePart(String name, String part, String size) {
    return '$name (последние $part из $size)';
  }

  @override
  String get deskErrTxNotFound => 'Транзакция не найдена';

  @override
  String get deskTxNowUndelivered =>
      'Не доставлено. Платёж не дошёл до сервера Epicbox, поэтому получатель его не получил. Отправьте его снова или отмените, чтобы освободить монеты.';

  @override
  String get deskTxStatusUndelivered => 'Не доставлено';

  @override
  String get deskTxSendAgain => 'Отправить снова';

  @override
  String get deskTxNotSent => 'Не отправлено';

  @override
  String get deskTxSentAgain => 'Отправлено снова';

  @override
  String get deskTxSentAgainText =>
      'Платёж завершится, когда кошелёк получателя выйдет в сеть.';

  @override
  String get deskSendFeeChangedTitle => 'Комиссия изменилась';

  @override
  String deskSendFeeChangedText(String fee, String was) {
    return 'Выходы кошелька изменились, поэтому комиссия теперь $fee EPIC вместо $was EPIC. Проверьте её и отправьте снова.';
  }

  @override
  String deskSendMessageCount(int used, int max) {
    return '$used / $max';
  }

  @override
  String get deskSendMessageTooLongPlain =>
      'Сообщение слишком длинное. Сократите его.';

  @override
  String get deskSetPhraseCopyTitle => 'Скопировать фразу восстановления?';

  @override
  String get deskSetPhraseCopyText =>
      'Любой, у кого есть эти слова, может забрать монеты. Храните копию в надёжном месте.';

  @override
  String get deskOutAdvanced => 'Управление выходами';

  @override
  String get deskOutStrategyHint =>
      'Какие выходы тратит платёж. «Наименьшие» тратит наименьшие выходы, которых хватает на сумму; «Все» тратит все выходы и возвращает один.';

  @override
  String get txStatusNotPosted => 'Не в сети';

  @override
  String get txStatusStalled => 'Застряло';

  @override
  String get txDetailsStalledBody =>
      'Получатель ещё не опубликовал этот платёж.';

  @override
  String get txDetailsNotDeliveredDirectBody =>
      'Этот платёж не дошёл до кошелька получателя. Монеты остаются заблокированными, пока платёж не отправят повторно или не отменят.';

  @override
  String invoiceDetailsStalled(String service) {
    return 'Сервис $service ещё не опубликовал платёж.';
  }

  @override
  String get deskTxStatusNotPosted => 'Не в сети';

  @override
  String get deskTxNowNotPosted =>
      'Не в сети. Узел не принял этот платёж. Опубликуйте его снова; дважды он пройти не может.';

  @override
  String get deskTxBroadcastAgain => 'Опубликовать снова';

  @override
  String get deskTxBroadcastDone => 'Опубликовано в сети';

  @override
  String deskTxNowUndeliveredDirect(String method) {
    return 'Не доставлено. Кошелёк получателя не принял платёж ($method). Отправьте его снова или отмените, чтобы освободить монеты.';
  }

  @override
  String get deskInvPayStalled => 'Застряло';

  @override
  String deskInvPayerStalledTitle(String service) {
    return 'Платёж сервису $service застрял';
  }

  @override
  String get deskInvPayerStalledText =>
      'Не доставлено: платёж ещё не попал в сеть, монеты остаются заблокированными. «Отправить снова» отправит его ещё раз без повторного одобрения.';

  @override
  String get deskTxLabelAdd => 'Добавить метку';

  @override
  String get deskTxLabelEdit => 'Изменить метку';

  @override
  String get deskTxLabelHint => 'Добавить метку';

  @override
  String get deskTxLabelField => 'Метка';

  @override
  String get deskTxLabelAdded => 'Метка добавлена';

  @override
  String get deskTxLabelSaved => 'Метка сохранена';

  @override
  String get deskTxLabelRemoved => 'Метка удалена';

  @override
  String get deskTxLabelNotSaved => 'Метка не сохранена';

  @override
  String get deskTxDetailsAdd => 'Добавить сведения';

  @override
  String get deskTxDetailsEdit => 'Изменить';

  @override
  String get deskTxDetailsTitleAdd => 'Добавить сведения';

  @override
  String get deskTxDetailsTitleEdit => 'Изменить сведения';

  @override
  String get deskTxDetailsTip =>
      'Только для платежей, найденных при сверке баланса.';

  @override
  String get deskTxDetailsFrom => 'От';

  @override
  String get deskTxDetailsFromTip => 'Кто заплатил, для учёта. Не проверяется.';

  @override
  String get deskTxDetailsFromHint => 'Адрес отправителя';

  @override
  String get deskTxDetailsFromBad =>
      'Укажите адрес Epicbox, http(s) или .onion.';

  @override
  String get deskTxDetailsNote => 'Личная заметка';

  @override
  String get deskTxDetailsAdded => 'Сведения добавлены';

  @override
  String get deskTxDetailsSaved => 'Сведения сохранены';

  @override
  String get deskTxDetailsRemoved => 'Сведения удалены';

  @override
  String get deskTxDetailsNotSaved => 'Сведения не сохранены';

  @override
  String get deskTxManualTag => 'Добавлено вами';

  @override
  String deskTxManualTip(String date) {
    return 'Добавлено вами $date. Не из блокчейна.';
  }

  @override
  String get deskTxManualTipNoDate => 'Добавлено вами. Не из блокчейна.';

  @override
  String deskTxManualTipFrom(String date) {
    return 'Добавлено вами $date. Не из блокчейна, не проверено.';
  }

  @override
  String get deskTxManualTipFromNoDate =>
      'Добавлено вами. Не из блокчейна, не проверено.';

  @override
  String get deskHistConflictTitle => 'Сведения различаются';

  @override
  String deskHistConflictLead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'В файле другие сведения для $n платежа. Текущие сведения остаются; чтобы заменить их, выберите сведения из файла.',
      many:
          'В файле другие сведения для $n платежей. Текущие сведения остаются; чтобы заменить их, выберите сведения из файла.',
      few:
          'В файле другие сведения для $n платежей. Текущие сведения остаются; чтобы заменить их, выберите сведения из файла.',
      one:
          'В файле другие сведения для $n платежа. Текущие сведения остаются; чтобы заменить их, выберите сведения из файла.',
    );
    return '$_temp0';
  }

  @override
  String get deskHistConflictMine => 'Текущие';

  @override
  String get deskHistConflictBackup => 'Файл';

  @override
  String get deskHistConflictKeepAll => 'Оставить все текущие';

  @override
  String get deskHistConflictImport => 'Импортировать';

  @override
  String get deskHistConflictEmpty => 'пусто';

  @override
  String deskHistImportedReplaced(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Заменено сведений: $n. Остальные сохранены.',
      many: 'Заменено сведений: $n. Остальные сохранены.',
      few: 'Заменено сведений: $n. Остальные сохранены.',
      one: 'Заменено сведений: $n. Остальные сохранены.',
    );
    return '$_temp0';
  }

  @override
  String relayNoAnswer(String relay) {
    return 'Сервер $relay не ответил.';
  }

  @override
  String txDetailsNotDeliveredRelayBody(String relay) {
    return 'Сервер $relay не ответил, поэтому получатель не получил этот платёж. Монеты остаются заблокированными, пока платёж не отправят повторно или не отменят.';
  }

  @override
  String deskErrNotDeliveredRelay(String relay) {
    return 'Не доставлено: сервер $relay не ответил. Платёж ждёт в «Активности»; отмените его там, чтобы освободить монеты.';
  }

  @override
  String deskErrRelayNoAnswer(String relay) {
    return 'Сервер $relay не ответил.';
  }

  @override
  String deskTxNowUndeliveredRelay(String relay) {
    return 'Не доставлено: сервер Epicbox $relay не ответил. Отправьте платёж снова или отмените его, чтобы освободить монеты.';
  }

  @override
  String get deskInvNoticeReceiveSuperseded =>
      'Другое устройство с этим кошельком получило платёж, который получало и это устройство. Запустите «Сверку баланса», чтобы увидеть его здесь.';

  @override
  String deskHistConflictLeadOldWallet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'В истории старого кошелька другие сведения для $n платежа. Текущие сведения остаются; чтобы заменить их, выберите сведения из старого кошелька.',
      many:
          'В истории старого кошелька другие сведения для $n платежей. Текущие сведения остаются; чтобы заменить их, выберите сведения из старого кошелька.',
      few:
          'В истории старого кошелька другие сведения для $n платежей. Текущие сведения остаются; чтобы заменить их, выберите сведения из старого кошелька.',
      one:
          'В истории старого кошелька другие сведения для $n платежа. Текущие сведения остаются; чтобы заменить их, выберите сведения из старого кошелька.',
    );
    return '$_temp0';
  }

  @override
  String get deskHistConflictOldWallet => 'Старый кошелёк';

  @override
  String get deskHistConflictApply => 'Применить';

  @override
  String get deskUpdAvailable => 'Доступно обновление';

  @override
  String deskUpdDownload(String version) {
    return 'Скачать $version';
  }

  @override
  String get deskUpdOpensPage => 'Открывает страницу загрузки';

  @override
  String deskUpdDownloading(String percent) {
    return 'Загрузка: $percent %';
  }

  @override
  String get deskUpdRestart => 'Перезапустить и обновить';

  @override
  String deskUpdReady(String version) {
    return 'Версия $version готова';
  }

  @override
  String get deskUpdRestartHint =>
      'Приложение закроется, установит обновление и откроется снова.';

  @override
  String get deskUpdFailed => 'Не удалось скачать обновление';

  @override
  String get deskUpdTryAgain => 'Повторить';

  @override
  String get deskUpdInstallFailed => 'Не удалось установить обновление';

  @override
  String get deskUpdOpenPage => 'Открыть страницу загрузки';

  @override
  String get deskUpdErrDamaged =>
      'Файл не совпадает с подписанными данными обновления.';

  @override
  String get deskUpdErrStopped => 'Загрузка прервалась.';

  @override
  String get deskUpdErrInstall =>
      'Не удалось заменить приложение новой версией.';

  @override
  String get deskUpdUnfinished =>
      'Обновление не завершилось. Повторите попытку.';

  @override
  String get advExperimental => 'Экспериментально';

  @override
  String get advTitle => 'Дополнительно';

  @override
  String get advIntro =>
      'Каждый переключатель показывает ещё одну часть кошелька там, где ей место.';

  @override
  String get advOutputs => 'Выходы';

  @override
  String get advOutputsHint =>
      'Показывает страницу «Выходы» в разделе «Этот кошелёк» и на главном экране. На ней перечислены монеты, из которых состоит баланс; их можно разделять и объединять. Пока идёт разделение или объединение, страница остаётся видимой.';

  @override
  String get advTechnical => 'Технические сведения';

  @override
  String get advTechnicalHint =>
      'Показывает технические строки в сведениях о платеже: ядро, ID слейта, коммитменты и высоту блока. В настройках счетов показывает, сколько времени счёт можно оплатить.';

  @override
  String get advSendOptions => 'Параметры отправки';

  @override
  String get advSendOptionsHint =>
      'Показывает «Стратегия отправок», «Делить сдачу» и «Публикация платежей» в разделе «Настройки › Платежи»: какие выходы тратит платёж, делится ли сдача и как он публикуется. Настройки остаются видимыми, пока хотя бы одна из них отличается от значения по умолчанию.';

  @override
  String get advServerDetails => 'Сведения о серверах';

  @override
  String get advServerDetailsHint =>
      'Показывает хосты, задержку, версию и высоту блока в списках серверов и на карточке состояния, а также адрес Epicbox на экране «Получить».';

  @override
  String get advRecheckHeight => 'Сверка с заданной высоты';

  @override
  String get advRecheckHeightHint =>
      'Позволяет начать «Сверку баланса» с высоты блока или с даты, а не с первого блока. Быстрее, и это единственный способ пропустить раннюю историю. При восстановлении выбор есть всегда.';

  @override
  String get advModeStandard => 'Все подключения';

  @override
  String get advModeTorOnly => 'Только Tor';

  @override
  String get advModeTorOnlyLine =>
      'Каждое соединение идёт через Tor. Пока Tor не готов, ничего не подключается.';

  @override
  String get advReset => 'Скрыть всё снова';

  @override
  String get advBuiltInNode => 'Локальный узел';

  @override
  String get advLogs => 'Журналы';

  @override
  String get deskSetFrameAdvanced => 'Дополнительно';

  @override
  String get deskSetAdvShows => 'Показывает больше';

  @override
  String get deskSetAdvOutputs => 'Выходы';

  @override
  String get deskSetAdvOutputsHint =>
      'Показывает вкладку «Выходы». На ней перечислены монеты, из которых состоит баланс; их можно разделять и объединять. Пока идёт разделение или объединение, вкладка остаётся видимой.';

  @override
  String get deskSetAdvTechnical => 'Технические сведения';

  @override
  String get deskSetAdvTechnicalHint =>
      'Показывает раздел «Технические сведения» у каждой транзакции: ядро, ID слейта, коммитменты и высоту блока. Без этого ссылка «Ещё» у транзакции показывает их один раз. В «Счетах» показывает дополнительные разделы.';

  @override
  String get deskSetAdvSendOptions => 'Параметры отправки';

  @override
  String get deskSetAdvSendOptionsHint =>
      'Добавляет на страницу «Отправить» раздел, где для каждого платежа можно выбрать, какие выходы он тратит («Наименьшие» или «Все») и делить ли сдачу. Значения по умолчанию — в разделе «Настройки › Транзакции».';

  @override
  String get deskSetAdvServerDetails => 'Сведения о серверах';

  @override
  String get deskSetAdvServerDetailsHint =>
      'Показывает хосты, задержку, версию и высоту блока в списках узлов и серверов Epicbox и в строке состояния.';

  @override
  String get deskSetAdvRecheck => 'Сверка с заданной высоты';

  @override
  String get deskSetAdvRecheckHint =>
      'Позволяет при сверке баланса также отменять неподтверждённые платежи. Восстановление предлагает начальный блок всем, что бы здесь ни было выбрано.';

  @override
  String get deskSetAdvBuiltInNode => 'Локальный узел';

  @override
  String get deskSetAdvBuiltInNodeHint =>
      'Позволяет запустить на этом компьютере собственный узел: пункт «Этот компьютер» в разделе «Узел», панель синхронизации и «Запустить узел» на главном экране. Блокчейну нужно несколько гигабайт на диске, и сначала он должен синхронизироваться. Пока узел работает, эти строки остаются.';

  @override
  String get deskSetAdvLogs => 'Журналы';

  @override
  String get deskSetAdvLogsHint =>
      'Показывает группу «Журналы» в разделе «Файлы и журналы»: открыть папку журналов, очистить журналы. «Сообщить о проблеме» прикладывает журнал в любом случае.';

  @override
  String get deskSetAdvNetwork => 'Сеть';

  @override
  String get deskSetAdvModeTorOnlyText =>
      'Каждое соединение идёт через Tor. Пока Tor не готов, ничего не подключается.';

  @override
  String get deskSetAdvNotInBuild => 'Нет в этой сборке';

  @override
  String get deskSetAdvReset => 'Скрыть всё снова';

  @override
  String deskSetAdvOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n переключателя включено',
      many: '$n переключателей включено',
      few: '$n переключателя включены',
      one: '$n переключатель включён',
    );
    return '$_temp0';
  }

  @override
  String get deskSetAcctAutoLockHint =>
      'Блокирует кошелёк, если столько времени не нажимали клавиши и не двигали мышь. Если выбрано «Никогда», кошелёк блокируется только кнопкой «Заблокировать кошелёк». Все кошельки.';

  @override
  String restoreScanningFrom(String month) {
    return 'Начало сканирования: $month';
  }

  @override
  String get restoreScanningFromStart => 'Сканирование с начала';

  @override
  String get restoreScanFromStart => 'Сканировать с начала';

  @override
  String restoreScanningFromBlock(String height) {
    return 'Начало сканирования: блок $height';
  }

  @override
  String get scanStartChange => 'Изменить начало';

  @override
  String get scanStartInfoTitle => 'Начало сканирования';

  @override
  String get scanStartInfo =>
      'Находятся только монеты начиная с этой точки. Более раннее начало найдёт старые монеты, но займёт больше времени.';

  @override
  String get scanStartTip =>
      'Более новый кошелёк сканируется быстрее с месяца его создания.';

  @override
  String get slNodeField => 'Адрес узла';

  @override
  String get slRelayField => 'Старый сервер Epicbox';

  @override
  String get slRestoreHint =>
      'Выберите сервер, которым заканчивается старый адрес, чтобы сохранить этот адрес.';

  @override
  String backupServerLine(String server) {
    return 'Старый сервер Epicbox: $server';
  }

  @override
  String get backupServerTitle => 'Настройки из этого файла';

  @override
  String get slFieldHint => 'Вставьте или введите: поиск или добавление';

  @override
  String slSwitchTitle(String host) {
    return 'Переключиться на $host?';
  }

  @override
  String get slSwitchBody => 'Переключение меняет старый адрес Epicbox.';

  @override
  String get slSwitch => 'Переключить';

  @override
  String get slHelpAddable => 'Нет в списке.';

  @override
  String slHelpMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count совпадения.',
      many: '$count совпадений.',
      few: '$count совпадения.',
      one: '$count совпадение.',
      zero: 'Ничего не найдено.',
    );
    return '$_temp0';
  }

  @override
  String get slClear => 'Очистить';

  @override
  String slAddRow(String host) {
    return 'Добавить $host';
  }

  @override
  String get slAddTestsNode =>
      'Сначала проверит узел, затем предложит переключиться.';

  @override
  String get slAddTestsRelay =>
      'Сначала проверит сервер, затем предложит переключиться.';

  @override
  String slAdded(String host) {
    return 'Добавлено: $host.';
  }

  @override
  String get slRemove => 'Удалить';

  @override
  String slRemoved(String host) {
    return 'Удалено: $host.';
  }

  @override
  String get slUndo => 'Отменить';

  @override
  String get slInUseSwitchFirst => 'Используется. Сначала переключитесь.';

  @override
  String get slRelayWarning => 'Переключение меняет старый адрес Epicbox.';

  @override
  String get slNotAnAddress =>
      'Это не адрес сервера. Введите хост или хост:порт.';

  @override
  String get slRelayNoAnswer => 'Сервер не отвечает. Ничего не добавлено.';

  @override
  String deskSlRemoveHost(String host) {
    return 'Удалить $host';
  }

  @override
  String get deskSlInUse => 'Используется';

  @override
  String get deskSlNodeNoAnswer => 'Узел не отвечает. Ничего не добавлено.';

  @override
  String get deskSlTorWait => 'Tor ещё не подключён. Ничего не добавлено.';

  @override
  String deskSlLatency(String ms) {
    return '$ms мс';
  }

  @override
  String get deskSlDefault => 'По умолчанию';

  @override
  String deskSlTesting(String host) {
    return 'Проверка: $host…';
  }

  @override
  String get deskSlSetupEpicboxOn => 'Старый адрес Epicbox';

  @override
  String get deskSlHelpChoose =>
      'Выберите сервер или введите текст, чтобы отфильтровать список или добавить сервер.';

  @override
  String get deskNetSendFileHint => '«Передача файла» по-прежнему работает.';

  @override
  String get deskNetRecvWaitTorText =>
      'Приём начнётся, когда Tor подключится. «Передача файла» по-прежнему работает.';

  @override
  String get deskTourAdvancedTitle => 'Дополнительно';

  @override
  String get deskTxMore => 'Ещё';

  @override
  String get deskTxLess => 'Меньше';

  @override
  String get settingsSectionTransactions => 'Транзакции';

  @override
  String get txMethodsHeader => 'Способы оплаты';

  @override
  String get txLinkTorNeedsTorNet =>
      'Нужен Tor. Включите его в разделе «Сеть и приватность».';

  @override
  String get txLastMethodNotice =>
      'Хотя бы один способ оплаты должен остаться включённым.';

  @override
  String get txDefaultsHeader => 'Настройки отправки';

  @override
  String get outputsDefaultsMoved =>
      'Настройки отправки — в разделе «Настройки › Платежи»';

  @override
  String get advNodeFailover => 'Автопереключение узла';

  @override
  String get advNodeFailoverHint =>
      'Когда используемый узел перестаёт отвечать, кошелёк на время этого сеанса берёт следующий работающий узел из списка.';

  @override
  String get advBalanceHeader => 'Баланс';

  @override
  String get advConfirmations => 'Подтверждения';

  @override
  String advConfirmationsHint(int byDefault, int min, int max) {
    return 'Сколько блоков полученный платёж ждёт, прежде чем его выходы можно тратить. По умолчанию $byDefault; можно выбрать от $min до $max.';
  }

  @override
  String get advConfirmationsDefault => 'По умолчанию';

  @override
  String advConfirmationsReset(int count) {
    return 'Сбросить до $count';
  }

  @override
  String get advConfirmationsFewer => 'Меньше подтверждений';

  @override
  String get advConfirmationsMore => 'Больше подтверждений';

  @override
  String advConfirmationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подтверждения',
      many: '$count подтверждений',
      few: '$count подтверждения',
      one: '$count подтверждение',
    );
    return '$_temp0';
  }

  @override
  String get advConfirmationsLowNote =>
      'Меньше подтверждений — быстрее, но менее надёжно.';

  @override
  String nodeFailoverInsteadOf(String host) {
    return 'Вместо $host';
  }

  @override
  String get deskSetAdvNodeFailover => 'Автопереключение узла';

  @override
  String get deskSetAdvNodeFailoverHint =>
      'Когда используемый узел перестаёт отвечать или отстаёт, кошелёк на время этого сеанса берёт следующий работающий узел из списка.';

  @override
  String deskNodeFailoverInsteadOf(String host) {
    return 'Вместо $host';
  }

  @override
  String get netOfflineNoPeers =>
      'Узел не подключён к другим узлам. Платёж ждёт, пока узел не подключится снова.';

  @override
  String get netOfflineNodeHint =>
      'Использует узел для чтения блокчейна и публикации. Для наибольшей приватности используйте локальный узел.';

  @override
  String get netOfflineNodeLine => 'Использует узел';

  @override
  String get netBlockEpicboxOff =>
      'Старый адрес Epicbox выключен в настройках платежей.';

  @override
  String netBlockMethodOff(String method) {
    return 'Способ «$method» выключен в настройках платежей.';
  }

  @override
  String get txEpicboxOffTitle => 'Выключить старый адрес Epicbox?';

  @override
  String txEpicboxOffPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count платежа на старые адреса Epicbox ждут ответов. Ответы придут, когда старый адрес Epicbox снова будет включён.',
      many:
          '$count платежей на старые адреса Epicbox ждут ответов. Ответы придут, когда старый адрес Epicbox снова будет включён.',
      few:
          '$count платежа на старые адреса Epicbox ждут ответов. Ответы придут, когда старый адрес Epicbox снова будет включён.',
      one:
          '$count платёж на старый адрес Epicbox ждёт ответа. Ответ придёт, когда старый адрес Epicbox снова будет включён.',
    );
    return '$_temp0';
  }

  @override
  String get txEpicboxOffAction => 'Выключить';

  @override
  String sendContactOnlyEpicbox(String name) {
    return 'У контакта $name есть только адрес Epicbox.';
  }

  @override
  String sendContactOnlyMethod(String name, String method) {
    return 'У контакта $name есть только адрес для способа «$method».';
  }

  @override
  String get receiveEpicboxOffText =>
      'Платежи ждут на сервере Epicbox, пока старый адрес Epicbox снова не будет включён.';

  @override
  String get deskNetOfflineNoPeers =>
      'Узел не подключён к сети: платёж ждёт на нём, пока узел не подключится снова.';

  @override
  String get deskOutDefaultsMoved =>
      '«Стратегия отправок» и «Делить сдачу» задаются в разделе «Настройки › Транзакции».';

  @override
  String get deskOutDefaultsOpen => 'Открыть «Транзакции»';

  @override
  String get deskSetFrameTransactions => 'Транзакции';

  @override
  String get deskSetTxMethods => 'Способы';

  @override
  String get deskSetTxEpicboxHint =>
      'Принимает и отправляет на старые адреса Epicbox. Контакты, связанные устройства, ссылки epic1 и сопряжение используют почтовые ящики и продолжают работать, когда это выключено.';

  @override
  String deskSetTxDirectHint(String port) {
    return 'Платежи от кошелька к кошельку по веб-адресу (http://host:$port), без сервера посередине. Оба кошелька должны быть открыты; выключено, пока включён Tor. Добавляет способ «Ссылка · HTTP» на страницу «Отправить», а его адрес — на страницу «Получить». Все кошельки.';
  }

  @override
  String get deskSetTxFileHint =>
      'Платите и получайте платежи, передавая файл платежа; сеть не нужна. Добавляет способ «Передача файла» на страницу «Отправить», а шаги с файлами — на страницу «Получить». Все кошельки.';

  @override
  String get deskSetTxStart => 'Способ по умолчанию';

  @override
  String get deskSetTxStartHint =>
      'Способ, с которым открывается страница «Отправить»; его можно изменить для каждого платежа. Все кошельки.';

  @override
  String get sendRequestCheck => 'Проверьте сумму, затем продолжите.';

  @override
  String get sendRequestDismiss => 'Скрыть';

  @override
  String get sendAmountFromCode => 'Запрошено кодом';

  @override
  String sendAmountCodeAsked(String amount) {
    return 'В коде указана сумма $amount.';
  }

  @override
  String get sendCodeAmountInvalid =>
      'Сумма в этом коде недействительна и не учтена.';

  @override
  String get sendCodeAmountTooLarge =>
      'Сумма в этом коде слишком велика и не учтена.';

  @override
  String get sendCodeTooLong => 'Часть этого кода слишком длинная и не учтена.';

  @override
  String get payeeNoteLabel => 'Сообщение от получателя';

  @override
  String get sendNoteRequiredHelper =>
      'Получателю нужно это сообщение. Оставьте его без изменений.';

  @override
  String sendMinimumAmount(String amount) {
    return 'Минимум $amount';
  }

  @override
  String get sendBelowMinimumTitle => 'Меньше минимума';

  @override
  String sendBelowMinimum(String amount) {
    return 'Минимум: $amount. Меньшую сумму получатель может не зачислить.';
  }

  @override
  String get sendCodeMinimumInvalid =>
      'Минимум в этом коде недействителен и не учтён.';

  @override
  String get sendNoteMissingTitle => 'Нет сообщения';

  @override
  String get sendNoteMissingCode =>
      'Для этого кода нужно сообщение. Без него получатель может не зачислить платёж.';

  @override
  String get serviceHintExchangeCheckNote =>
      'Похоже, это адрес биржи. Проверьте сообщение. Биржи могут называть его ончейн-заметкой.';

  @override
  String get sendNoteFromCodeHelper => 'Из кода. Получатель тоже его увидит.';

  @override
  String get sendOriginQr => 'Из QR-кода';

  @override
  String get sendOriginLink => 'Из ссылки';

  @override
  String get sendOriginPasted => 'Вставлено';

  @override
  String get sendDirectHost => 'Хост';

  @override
  String get scanNotEpicTitle => 'Это не код Epic';

  @override
  String get scanNotEpicBody => 'Это не адрес Epic и не код оплаты.';

  @override
  String get scanBadAddress => 'Адрес в этом коде недействителен.';

  @override
  String get scanWrongNetworkTitle => 'Другая сеть';

  @override
  String get scanWrongNetworkBody =>
      'Этот адрес принадлежит другой сети Epic. Этот кошелёк не может его оплатить.';

  @override
  String get scanSlateTextBody => 'Это текст файла платежа, а не адрес.';

  @override
  String get commonOpen => 'Открыть';

  @override
  String get scanPairingTitle => 'Ссылка для сопряжения';

  @override
  String get scanPairingUnavailable => 'Сопряжение недоступно в этой версии.';

  @override
  String get scanCodeTextLabel => 'Отсканированный текст';

  @override
  String get scanCopied => 'Скопировано';

  @override
  String get linkWaitingPairingNotice => 'Получена ссылка для сопряжения';

  @override
  String get linkWaitingNotice => 'Получена платёжная ссылка';

  @override
  String get linkFinishCurrentFirst => 'Сначала завершите текущий платёж.';

  @override
  String get deskSendToQrPayment =>
      'Это одна часть анимированного QR-кода. Отсканируйте код камерой или вставьте весь текст платежа.';

  @override
  String get deskSetTxLastMethod =>
      'Хотя бы один способ оплаты должен остаться включённым.';

  @override
  String get deskSetupSaveFailedTitle => 'Настройки не сохранены';

  @override
  String deskSetupSaveFailedText(String reason) {
    return '$reason. Сохраните ещё раз или пропустите, чтобы оставить уже сохранённые настройки.';
  }

  @override
  String get deskSetupResumeLead =>
      'Настройка в прошлый раз не была завершена. Кошелёк читает блокчейн и отправляет платежи через узел Epic.';

  @override
  String deskErrProofContactsMerged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count контакта объединены с существующими',
      many: '$count контактов объединены с существующими',
      few: '$count контакта объединены с существующими',
      one: '$count контакт объединён с существующим',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofContactsKnown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count контакта уже были сохранены',
      many: '$count контактов уже были сохранены',
      few: '$count контакта уже были сохранены',
      one: '$count контакт уже был сохранён',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofContactsSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пропущено $count контакта: нет действительного адреса',
      many: 'Пропущено $count контактов: нет действительного адреса',
      few: 'Пропущено $count контакта: нет действительного адреса',
      one: 'Пропущен $count контакт: нет действительного адреса',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofContactAddressesLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count адреса не добавлены: конфликт с сохранёнными контактами',
      many: '$count адресов не добавлены: конфликт с сохранёнными контактами',
      few: '$count адреса не добавлены: конфликт с сохранёнными контактами',
      one: '$count адрес не добавлен: конфликт с сохранённым контактом',
    );
    return '$_temp0';
  }

  @override
  String get deskErrProofContactsUnreadable =>
      'Часть старых контактов не удалось прочитать: старая адресная книга повреждена';

  @override
  String get deskErrProofContactsFailed =>
      'Не все контакты сохранены: не удалось записать адресную книгу';

  @override
  String get deskTxStatusSenderPosted => 'Отправитель сообщил о публикации';

  @override
  String get deskTxNowSenderPosted =>
      'По словам отправителя, этот платёж опубликован. Он будет завершён, когда сеть его подтвердит.';

  @override
  String get deskImpWrongTypePasted =>
      'Вставленный текст — не текст платежа. Вставьте весь текст от отправителя или выберите файл.';

  @override
  String get pairTitle => 'Сопрячь';

  @override
  String pairWithName(String name) {
    return 'Сопрячь: $name';
  }

  @override
  String get pairOfflineHint =>
      'Офлайн. Приглашение и ответ передаются вручную.';

  @override
  String get pairNotPaired => 'Не сопряжён';

  @override
  String get pairNotPairedHint =>
      'Сопряжение запечатывает файлы платежей и позволяет разрешить счета.';

  @override
  String get pairShowMyCode => 'Показать приглашение';

  @override
  String get pairExpiresIn => 'Приглашение истекает через';

  @override
  String get contactsPairHint =>
      'Сопряжение с другим кошельком запечатывает файлы платежей и счета между двумя кошельками.';

  @override
  String pairInviteMessage(String link) {
    return 'Приглашение к сопряжению в BT Wallet: $link';
  }

  @override
  String pairReplyMessage(String link) {
    return 'Мой ответ на сопряжение в BT Wallet: $link';
  }

  @override
  String pairFinishLinkMessage(String link) {
    return 'Завершите сопряжение в BT Wallet: $link';
  }

  @override
  String get pairAwaitReplyTitle => 'Ожидание ответа';

  @override
  String pairAlreadyPaired(String name) {
    return 'Уже сопряжено: $name.';
  }

  @override
  String pairIncomingTitle(String name) {
    return 'Запрос на сопряжение от: $name';
  }

  @override
  String get pairIncomingServer => 'Сервер';

  @override
  String get pairIncomingSource => 'Источник';

  @override
  String get pairIncomingSourceScanned => 'Отсканированный QR';

  @override
  String get pairIncomingSourcePasted => 'Вставленное приглашение';

  @override
  String get pairIncomingSourceOpened => 'Открыто из другого приложения';

  @override
  String pairCallsThemselves(String name) {
    return 'Называет себя «$name»';
  }

  @override
  String pairIncomingBody(String name) {
    return 'После сопряжения файлы платежей и счета между этим кошельком и контактом $name будут запечатаны. Затем выполните проверку вместе.';
  }

  @override
  String get pairNotNow => 'Не сейчас';

  @override
  String get pairWaitingBody =>
      'Ответ придёт, когда тот кошелёк будет открыт. Этот экран можно закрыть; проверочные слова появятся, когда придёт ответ.';

  @override
  String get pairRelayUnreachableTitle => 'Сервер недоступен';

  @override
  String get pairRelayUnreachableBody => 'Отправить ответ вручную?';

  @override
  String get pairByHandYourAnswer => 'Ответ';

  @override
  String get pairExpiredTitle => 'Это приглашение истекло';

  @override
  String pairExpiredBody(String name) {
    return 'Попросите новое.';
  }

  @override
  String get pairUsedTitle => 'Это приглашение уже использовано';

  @override
  String get pairUsedBody => 'Попросите новое.';

  @override
  String pairCancelledTitle(String name) {
    return 'Контакт $name отменил это сопряжение';
  }

  @override
  String get pairCancelledBody => 'Ничего не сохранено.';

  @override
  String pairNoAnswerTitle(String name) {
    return 'Нет ответа от контакта $name';
  }

  @override
  String get pairNoAnswerBody =>
      'Возможно, приглашение отменено. Попросите новое или выполните сопряжение лично.';

  @override
  String get pairNotCompletedTitle => 'Не завершено';

  @override
  String pairNotCompletedBody(String name) {
    return 'Кошелёк контакта $name не завершил сопряжение вовремя. Ничего не сохранено. Попробуйте снова.';
  }

  @override
  String get msgChecking => 'Проверка сообщений';

  @override
  String get msgCheckFailedPayments =>
      'Нет связи с Epicbox · платежи могут задержаться';

  @override
  String get msgCheckFailedContacts =>
      'Нет связи с почтовыми ящиками контактов · сообщения могут задержаться';

  @override
  String get msgCheckFailedWhatPayments => 'Адрес для платежей на Epicbox';

  @override
  String get msgCheckFailedWhatContacts => 'Почтовые ящики контактов';

  @override
  String get msgCheckGroupFailed => 'Нет связи';

  @override
  String get msgCheckedJustNow => 'Проверено только что';

  @override
  String msgCheckedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Проверено $count мин назад',
      many: 'Проверено $count мин назад',
      few: 'Проверено $count мин назад',
      one: 'Проверено $count мин назад',
    );
    return '$_temp0';
  }

  @override
  String msgCheckedHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Проверено $count ч назад',
      many: 'Проверено $count ч назад',
      few: 'Проверено $count ч назад',
      one: 'Проверено $count ч назад',
    );
    return '$_temp0';
  }

  @override
  String msgCheckedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Проверено $count дня назад',
      many: 'Проверено $count дней назад',
      few: 'Проверено $count дня назад',
      one: 'Проверено $count день назад',
    );
    return '$_temp0';
  }

  @override
  String msgCheckSumWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ждёт',
      many: '$count ждут',
      few: '$count ждут',
      one: '$count ждёт',
    );
    return '$_temp0';
  }

  @override
  String msgCheckSumProblems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count требует внимания',
      many: '$count требуют внимания',
      few: '$count требуют внимания',
      one: '$count требует внимания',
    );
    return '$_temp0';
  }

  @override
  String get msgCheckShowDetails => 'Показать подробности';

  @override
  String get msgCheckHideDetails => 'Скрыть подробности';

  @override
  String get msgCheckGroupWaiting => 'Ожидают';

  @override
  String get msgCheckGroupProblems => 'Требуют внимания';

  @override
  String msgCheckItemHeld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сообщения ждёт следующей проверки',
      many: '$count сообщений ждут следующей проверки',
      few: '$count сообщения ждут следующей проверки',
      one: '$count сообщение ждёт следующей проверки',
    );
    return '$_temp0';
  }

  @override
  String msgCheckItemUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сообщения не удалось прочитать',
      many: '$count сообщений не удалось прочитать',
      few: '$count сообщения не удалось прочитать',
      one: '$count сообщение не удалось прочитать',
    );
    return '$_temp0';
  }

  @override
  String get msgCheckWhyUnreadableOpen =>
      'Хранится на этом устройстве. Откройте, чтобы повторить попытку или удалить.';

  @override
  String get msgCheckOpenKept => 'Показать непрочитанные сообщения';

  @override
  String get msgKeptTitle => 'Непрочитанные сообщения';

  @override
  String msgKeptIntro(int days) {
    return 'Эти сообщения прислал сопряжённый контакт, но этот кошелёк не смог их прочитать. Они хранятся на этом устройстве $days дн., затем удаляются.';
  }

  @override
  String get msgKeptEmpty => 'Сейчас здесь нет ожидающих сообщений.';

  @override
  String get msgKeptLoadFailed =>
      'Не удалось загрузить сообщения. Закройте окно и попробуйте снова.';

  @override
  String msgKeptArrived(String when) {
    return 'Получено $when';
  }

  @override
  String msgKeptFrom(String name) {
    return 'От: $name';
  }

  @override
  String get msgKeptFromUnknown => 'От сопряжённого контакта';

  @override
  String get msgKeptKindPayment => 'Платёж';

  @override
  String get msgKeptKindSlate => 'Платёж или счёт';

  @override
  String get msgKeptKindNotice => 'Сообщение контакта';

  @override
  String get msgKeptKindUnknown => 'Сообщение';

  @override
  String get msgKeptWhyHold =>
      'Этот кошелёк пробовал несколько раз, но не смог завершить обработку.';

  @override
  String get msgKeptWhySlate =>
      'Эта версия приложения не может его прочитать. Возможно, у отправителя более новая или старая версия, либо сообщение повредилось в пути.';

  @override
  String get msgKeptWhyNotice =>
      'Эта версия приложения не знает такого вида сообщений. Обновление может помочь его прочитать.';

  @override
  String get msgKeptWhyCap =>
      'Слишком много входящих платежей ещё не завершено. Попробуйте снова, когда часть завершится.';

  @override
  String get msgKeptWhyRefused =>
      'Этот кошелёк не принял платёж, например потому, что срок платежа истёк или платёж уже получен.';

  @override
  String get msgKeptWhyOther => 'Причина не записана.';

  @override
  String get msgKeptAdvanced => 'Для опытных пользователей';

  @override
  String get msgKeptReasonCode => 'Код причины';

  @override
  String get msgKeptTries => 'Попытки';

  @override
  String get msgKeptSize => 'Размер';

  @override
  String msgKeptSizeBytes(int count) {
    return '$count байт';
  }

  @override
  String get msgKeptMessageId => 'ID сообщения';

  @override
  String get msgKeptContactId => 'ID контакта';

  @override
  String get msgKeptAddress => 'Адрес';

  @override
  String get msgKeptRetry => 'Повторить';

  @override
  String get msgKeptRemove => 'Удалить с этого устройства';

  @override
  String get msgKeptCopy => 'Копировать сведения';

  @override
  String get msgKeptRetried => 'Прочитано. Оно больше не хранится.';

  @override
  String get msgKeptStillKept => 'Всё ещё не прочитано. Оно остаётся здесь.';

  @override
  String get msgKeptActionFailed =>
      'Не получилось. Ничего не изменилось; попробуйте снова.';

  @override
  String get msgKeptRemoveTitle => 'Удалить это сообщение?';

  @override
  String get msgKeptRemoveBody =>
      'Оно будет удалено с этого устройства, и прочитать его позже будет нельзя. Отправителю об этом не сообщается.';

  @override
  String get msgKeptRemoveConfirm => 'Удалить';

  @override
  String noticeSealedUnopenable(String name) {
    return 'Не удалось открыть сообщение от контакта $name.';
  }

  @override
  String noticeUnpaired(String name) {
    return 'Контакт $name удалил сопряжение.';
  }

  @override
  String trustRemovedBy(String name) {
    return 'Удалено контактом $name';
  }

  @override
  String get trustRemovedShort => 'Удалено';

  @override
  String get pairChangedTitle => 'Приглашение изменено в пути';

  @override
  String pairChangedBody(String name) {
    return 'Ничего не сохранено. Повторите сопряжение лично или с новым приглашением от контакта $name.';
  }

  @override
  String get pairNewerTitle => 'Обновите BT Wallet, чтобы открыть это';

  @override
  String get pairNewerInviteBody =>
      'Это приглашение создано более новым кошельком.';

  @override
  String get pairNewerFileBody => 'Файл запечатан более новым кошельком.';

  @override
  String get pairCheckForUpdates => 'Проверить обновления';

  @override
  String pairSecondReplyTitle(String name) {
    return 'На это приглашение ответил ещё один кошелёк';
  }

  @override
  String get sasTitle => 'Проверьте слова';

  @override
  String sasLead(String name) {
    return 'Кошелёк контакта $name показывает те же четыре слова. Сравните их.';
  }

  @override
  String sasLeadExchange(String name) {
    return 'На странице сервиса $name показаны те же четыре слова. Сравните их, затем подтвердите с обеих сторон.';
  }

  @override
  String get sasMatch => 'Совпадают';

  @override
  String get sasNoMatch => 'Не совпадают';

  @override
  String get sasSkip => 'Пока пропустить';

  @override
  String get sasLater => 'Позже';

  @override
  String sasMatchedTitle(String name) {
    return 'Контакт $name проверен';
  }

  @override
  String sasMatchedBody(String name) {
    return 'Файлы платежей с контактом $name теперь запечатываются.';
  }

  @override
  String get sasNoMatchTitle => 'Слова не совпадают';

  @override
  String get sasNoMatchBody =>
      'Сопряжение прекратится с обеих сторон, и ничто из отправленного через него не будет завершено. Повторите сопряжение с новым приглашением.';

  @override
  String sasSkippedTitle(String name) {
    return 'Сопряжено: $name';
  }

  @override
  String sasSkippedBody(String name) {
    return 'Файлы платежей с контактом $name запечатываются. Проверьте слова на странице контакта $name, когда сможете; счета до тех пор ждут.';
  }

  @override
  String get sasCheckNow => 'Проверить сейчас';

  @override
  String sasAllowInvoicesHint(String name) {
    return 'Кошелёк контакта $name может присылать счета. Без PIN-кода ничего не оплачивается.';
  }

  @override
  String get trustVerified => 'Проверено';

  @override
  String get trustPaired => 'Сопряжено, не проверено';

  @override
  String get trustPairedShort => 'Сопряжено';

  @override
  String get trustKeysChanged => 'Ключи изменились';

  @override
  String get trustSealed => 'Запечатано';

  @override
  String trustSealedFor(String name) {
    return 'Запечатано для: $name';
  }

  @override
  String get trustAllowsInvoices => 'Счета разрешены';

  @override
  String get contactTitle => 'Контакт';

  @override
  String get contactAddresses => 'Адреса';

  @override
  String get contactPairing => 'Сопряжение';

  @override
  String contactWordsChecked(String date) {
    return 'Проверено $date';
  }

  @override
  String get contactSealPayments => 'Запечатывать файлы платежей';

  @override
  String contactSealTip(String name) {
    return 'Файлы платежей для контакта $name запечатаны: прочитать их может только кошелёк этого контакта. Выключайте, только если этот кошелёк не открывает запечатанные файлы.';
  }

  @override
  String get contactAllowInvoices => 'Разрешить счета';

  @override
  String contactAllowInfoDesktop(String name) {
    return 'Кошелёк контакта $name может присылать счета этому кошельку. Каждый счёт ждёт в «Счетах» одобрения с паролем кошелька. Само по себе ничего не оплачивается.';
  }

  @override
  String contactAllowInfo(String name) {
    return 'Кошелёк контакта $name может присылать счета этому кошельку. Каждый счёт ждёт в «Счетах» одобрения с PIN-кодом. Автоматически ничего не оплачивается.';
  }

  @override
  String get contactAllowInfoMore =>
      'Разрешить можно только проверенному контакту: проверка исключает подменённое приглашение.';

  @override
  String get contactCheckWordsFirst => 'Сначала проверьте';

  @override
  String get contactPausedUntilChecked => 'Приостановлено до проверки';

  @override
  String contactDeliveredVia(String relay) {
    return 'Доставка через $relay';
  }

  @override
  String get contactDomain => 'Домен';

  @override
  String get contactDomainVerified => 'подтверждён';

  @override
  String get contactDomainNotVerified => 'ещё не подтверждён';

  @override
  String get contactDomainRefused => 'отклонён';

  @override
  String relayMoveTitle(String name) {
    return '$name: переход на новый почтовый ящик';
  }

  @override
  String relayMoveBody(String name, String relay) {
    return '$name просит теперь отправлять платежи через $relay. Отказ ничего не изменит, и $name о нём не узнает.';
  }

  @override
  String get relayMoveAccept => 'Принять';

  @override
  String get relayMoveRefuse => 'Отказать';

  @override
  String contactMoveAsked(String relay) {
    return 'Просит перейти на $relay';
  }

  @override
  String contactMoveRefused(String relay) {
    return 'В переходе на $relay отказано.';
  }

  @override
  String contactMoveNotPublic(String relay) {
    return 'Просьба перейти на $relay. Не выполнено: это не публичный адрес сервера.';
  }

  @override
  String contactMovedOn(String date) {
    return 'Переход сюда: $date';
  }

  @override
  String contactRelayDownTitle(String name) {
    return 'Почтовый ящик контакта $name не отвечает';
  }

  @override
  String get contactRelayDownBody =>
      'Идут повторные попытки. Счета и платежи ждут, пока он не ответит.';

  @override
  String get contactRemovePairing => 'Удалить сопряжение';

  @override
  String contactRemovePairingTitle(String name) {
    return 'Удалить сопряжение с контактом $name?';
  }

  @override
  String contactRemovePairingBody(String name) {
    return 'Запечатанные платежи и счета от контакта $name прекратятся. Адреса контакта останутся в «Контактах».';
  }

  @override
  String get contactKeep => 'Оставить';

  @override
  String get contactRemove => 'Удалить';

  @override
  String contactKeysChangedTitle(String name) {
    return 'Ключи контакта $name изменились';
  }

  @override
  String get contactKeysChangedBody =>
      'Это может значить, что кошелёк теперь другой или что именем этого контакта пользуется кто-то другой. Проверьте контакт снова.';

  @override
  String get contactKeysChangedStatus => 'Запечатывание и счета приостановлены';

  @override
  String get contactKeysChangedPaused => 'Запечатывание и счета приостановлены';

  @override
  String get contactKeepOldKeys => 'Оставить старые ключи';

  @override
  String get contactUseNewKeys => 'Использовать новые ключи';

  @override
  String contactKeysBack(String name) {
    return 'Ключи контакта $name вернулись.';
  }

  @override
  String get contactKeysBackBody => 'Для вас ничего не изменилось.';

  @override
  String contactSealDegradedTitle(String name) {
    return 'Последний файл платежа для контакта $name ушёл открытым';
  }

  @override
  String contactSealDegradedBody(String name) {
    return 'При следующем файле кошелёк спросит: запечатанный или открытый. Запечатывание включится само, когда кошелёк контакта $name ответит запечатанным файлом.';
  }

  @override
  String get addrField => 'Адрес';

  @override
  String get addrAddAnother => 'Добавить ещё адрес';

  @override
  String addrOneFree(String type) {
    return 'Свободен ещё один тип: $type.';
  }

  @override
  String addrDuplicateType(String name, String type) {
    return 'У контакта $name уже есть адрес этого типа ($type).';
  }

  @override
  String get addrKeepOld => 'Оставить старый';

  @override
  String get addrReplace => 'Заменить';

  @override
  String get addrPasteAnother => 'Вставьте ещё один адрес или оставьте пустым';

  @override
  String get pendingTitle => 'Ожидающие приглашения';

  @override
  String get invSetTitle => 'Счета';

  @override
  String get invSetLead =>
      'Разрешённые сопряжённые контакты могут присылать счета этому кошельку. Каждый счёт ждёт в «Счетах» ввода PIN-кода.';

  @override
  String get invSetPaired => 'Сопряжённые контакты';

  @override
  String get invSetAllowed => 'Разрешено';

  @override
  String get invSetOff => 'Выкл.';

  @override
  String get invSetPairShop => 'Сопрячь с магазином или биржей';

  @override
  String get invSetEmpty =>
      'Сопряжённых контактов пока нет. Выполните сопряжение с магазином, биржей или человеком, проверьте контакт, затем разрешите счета здесь.';

  @override
  String invSetSwitchedOff(String name) {
    return 'Счета от контакта $name выключены.';
  }

  @override
  String invSetDeclinedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отклонено $count открытого счёта.',
      many: 'Отклонено $count открытых счетов.',
      few: 'Отклонено $count открытых счёта.',
      one: 'Отклонён $count открытый счёт.',
    );
    return '$_temp0';
  }

  @override
  String get invSetTimeToPay => 'Время на оплату';

  @override
  String invSetTimeToPayHint(int hours) {
    return '$hours ч · сколько времени счёт можно оплатить';
  }

  @override
  String get invoicesEmptyAction => 'Сопряжённые контакты';

  @override
  String get reqTitle => 'Проверка счёта';

  @override
  String reqRequests(String name) {
    return '$name запрашивает';
  }

  @override
  String reqSealedSigned(String name) {
    return 'Запечатано для этого кошелька, подпись: $name';
  }

  @override
  String get reqReference => 'Номер';

  @override
  String reqPaidWaiting(String name) {
    return 'Оплачено. Ожидание публикации: $name';
  }

  @override
  String get reqPaidWaitingBodyPerson =>
      'Часть этого кошелька выполнена. Кошелёк получателя завершит и опубликует платёж; счёт закроется сам.';

  @override
  String get reqPaidWaitingBody =>
      'Часть этого кошелька выполнена. Получатель завершит и опубликует платёж; счёт закроется сам.';

  @override
  String get reqTlPaid => 'Оплачено';

  @override
  String get reqTlDelivered => 'Доставлено через Epicbox';

  @override
  String reqTlPosted(String name) {
    return 'Опубликовано: $name';
  }

  @override
  String get reqTlConfirming => 'Подтверждается';

  @override
  String reqTlConfirmingHint(int n, int total) {
    return '$n из $total подтверждений';
  }

  @override
  String get reqTlConfirmed => 'Подтверждено';

  @override
  String reqNotPostedTitle(String name) {
    return '$name: ещё не опубликовано';
  }

  @override
  String get reqNotPostedBody =>
      '«Отправить снова» доставляет тот же платёж ещё раз. Дважды его оплатить нельзя.';

  @override
  String get reqSendAgain => 'Отправить снова';

  @override
  String reqUnreachableTitle(String name) {
    return 'Контакт $name пока недоступен';
  }

  @override
  String get reqUnreachableBody =>
      'Монеты разблокируются, если платёж не опубликуют. Доставка повторяется.';

  @override
  String get reqRelayRetrying => 'Сервер не отвечает · повтор';

  @override
  String reqWithdrewTitle(String name) {
    return '$name: счёт отозван';
  }

  @override
  String get reqWithdrewBody => 'Монеты разблокированы. Ничего не оплачено.';

  @override
  String reqTwoSame(String name, int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name: $count счёта на $amount EPIC за 10 минут. Оплатить все?',
      many: '$name: $count счетов на $amount EPIC за 10 минут. Оплатить все?',
      few: '$name: $count счёта на $amount EPIC за 10 минут. Оплатить все?',
      one: '$name: $count счёт на $amount EPIC за 10 минут. Оплатить?',
    );
    return '$_temp0';
  }

  @override
  String get reqNewTitle => 'Новый счёт';

  @override
  String get reqNewLead =>
      'Запросите оплату у сопряжённого контакта или создайте счёт для любого плательщика.';

  @override
  String get reqNewLeadContacts => 'Запросите оплату у сопряжённого контакта.';

  @override
  String get reqNewTo => 'Кому';

  @override
  String get reqNewToHintContacts =>
      'Сопряжённые контакты, чей кошелёк оплачивает счета.';

  @override
  String get reqNoPayersContacts =>
      'Пока ни один сопряжённый контакт не оплачивает счета. Сначала выполните сопряжение с контактом и проверьте его.';

  @override
  String get reqNewToHint =>
      'Сопряжённые контакты, чей кошелёк оплачивает счета. Для остальных: файл или QR-код.';

  @override
  String get reqNewSend => 'Отправить счёт';

  @override
  String get sendRoutePaired => 'Сопряжённый адрес';

  @override
  String get sendRoutePublic => 'Публичный адрес';

  @override
  String get sendRoutePairedInline => 'сопряжённый адрес';

  @override
  String sendRoutePairedLine(String relay) {
    return 'Создан при сопряжении. Доставка через $relay.';
  }

  @override
  String sendRoutePairedMovedLine(String relay, String date) {
    return 'Создан при сопряжении. Доставка через $relay, переход сюда: $date.';
  }

  @override
  String sendRoutePublicLine(String name) {
    return 'Публичный адрес Epicbox контакта $name.';
  }

  @override
  String sendRouteReasonNotHeard(String name, String date) {
    return 'Выбран, потому что кошелёк контакта $name не выходил на связь с $date.';
  }

  @override
  String sendRouteReasonUnanswered(String name, String route, String date) {
    return 'Выбран, потому что кошелёк контакта $name не отвечает через $route с $date.';
  }

  @override
  String sendRouteReasonNotAnswering(String name, String route) {
    return 'Выбран, потому что кошелёк контакта $name не отвечает через $route.';
  }

  @override
  String sendRouteReasonRelayDown(String relay, String route) {
    return 'Выбран, потому что $relay, сервер Epicbox, обслуживающий $route, не отвечает.';
  }

  @override
  String sendRouteServerDown(String relay) {
    return '$relay не отвечает. Оба адреса используют этот сервер Epicbox.';
  }

  @override
  String get sendPublicFallback => 'Отправить на публичный адрес Epicbox';

  @override
  String sendSealedTitle(String name) {
    return 'Запечатано для: $name';
  }

  @override
  String sendSealedBody(String name) {
    return 'Открыть этот файл может только кошелёк контакта $name. Отправьте его любым способом, затем откройте файл ответа, который придёт обратно.';
  }

  @override
  String get sendSealOrPlainTitle => 'Запечатать этот файл?';

  @override
  String sendSealOrPlainBody(String name) {
    return 'Последний файл для контакта $name ушёл открытым. По умолчанию снова выбран «Запечатанный».';
  }

  @override
  String get sendSealedOption => 'Запечатанный';

  @override
  String sendSealedOptionHint(String name) {
    return 'Прочитать может только кошелёк контакта $name';
  }

  @override
  String get sendPlainOption => 'Открытый';

  @override
  String get sendPlainOptionHint => 'Прочитать может любой, у кого есть файл';

  @override
  String sendNotHeardTitle(String name) {
    return 'Кошелёк контакта $name молчит уже 90 дней';
  }

  @override
  String sendNotHeardBody(String name) {
    return 'Чтобы открыть этот файл, контакту $name понадобится BT Wallet.';
  }

  @override
  String get sendPlainShort => 'Отправить открытым';

  @override
  String get openSealedOtherTitle =>
      'Это запечатано для другого кошелька или установки';

  @override
  String get openSealedOtherBody =>
      'Здесь это открыть нельзя. Попросите отправителя прислать снова.';

  @override
  String get openArrivedUnsealed => 'Это пришло незапечатанным.';

  @override
  String openArrivedUnsealedBody(String name) {
    return '$name: файл отправлен открытым.';
  }

  @override
  String noticePairingReplied(String name) {
    return '$name: есть ответ. Проверьте слова вместе.';
  }

  @override
  String noticePairingConfirmed(String name) {
    return 'Сопряжено: $name. Проверьте слова вместе.';
  }

  @override
  String noticeRequest(String name, String amount) {
    return '$name запрашивает $amount EPIC.';
  }

  @override
  String noticeKeysChanged(String name) {
    return 'Ключи контакта $name изменились. Проверьте снова.';
  }

  @override
  String noticeRelayDown(String name) {
    return 'Нет связи с сервером Epicbox контакта $name.';
  }

  @override
  String noticeWithdrew(String name) {
    return '$name: счёт отозван. Монеты разблокированы.';
  }

  @override
  String get restoreUseContactsTitle =>
      'Использовать эти контакты на этом устройстве?';

  @override
  String restoreUseContactsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count сопряжения из этого файла использовались на другом устройстве. Другое устройство должно перестать их использовать.',
      many:
          '$count сопряжений из этого файла использовались на другом устройстве. Другое устройство должно перестать их использовать.',
      few:
          '$count сопряжения из этого файла использовались на другом устройстве. Другое устройство должно перестать их использовать.',
      one:
          '$count сопряжение из этого файла использовалось на другом устройстве. Другое устройство должно перестать его использовать.',
    );
    return '$_temp0';
  }

  @override
  String get restoreUseHere => 'Использовать здесь';

  @override
  String get pairInvalidLink => 'Не приглашение к сопряжению.';

  @override
  String get pairInvalidBody =>
      'Проверьте, что приглашение скопировано целиком, или попросите новое.';

  @override
  String get pairWrongNetworkBody => 'Это приглашение для другой сети.';

  @override
  String get pairOwnCode => 'Собственное приглашение этого кошелька';

  @override
  String get pairOwnCodeBody => 'Отсканируйте QR-код на другом устройстве.';

  @override
  String get pairSeenAsTooLong => 'Используйте имя покороче.';

  @override
  String get pairSeenAsEdit => 'Изменить имя, которое видят контакты';

  @override
  String get pairCodeLabel => 'QR-код приглашения';

  @override
  String pairWordSlot(int n) {
    return 'Слово $n, не введено';
  }

  @override
  String get pairPaste => 'Вставить';

  @override
  String get pairWaitingTitleShort => 'Сопряжение';

  @override
  String get pairClosed => 'Закрыть';

  @override
  String get sasWordsLabel => 'Четыре слова';

  @override
  String sasDialogTitle(String name) {
    return 'Проверьте слова с контактом $name';
  }

  @override
  String get contactMore => 'Ещё';

  @override
  String get contactEdit => 'Изменить';

  @override
  String get contactDelete => 'Удалить контакт';

  @override
  String contactCopyAddress(String type) {
    return 'Копировать адрес ($type)';
  }

  @override
  String contactDeletePaired(String name) {
    return 'Вместе с контактом $name удаляется и сопряжение. Запечатанные платежи и счета от контакта $name прекратятся.';
  }

  @override
  String get contactNoAddresses => 'Адреса не сохранены.';

  @override
  String addrRemove(String type) {
    return 'Удалить адрес ($type)';
  }

  @override
  String get sendVia => 'Отправить через';

  @override
  String get invSetLeadDesktop =>
      'Сопряжённый контакт, которому вы разрешите, может присылать счета этому кошельку. Каждый счёт ждёт в «Счетах» ввода пароля кошелька.';

  @override
  String get invSetRowAllowed => 'Проверено · разрешено';

  @override
  String get invSetRowOff => 'Проверено · выключено';

  @override
  String get invSetRowCheckFirst =>
      'Сопряжено, не проверено · сначала проверьте';

  @override
  String invSetAllowFor(String name) {
    return 'Разрешить счета от контакта $name';
  }

  @override
  String get reqNoPayers =>
      'Пока ни один сопряжённый контакт не оплачивает счета. Выполните сопряжение с контактом и проверьте его или создайте счёт для любого плательщика.';

  @override
  String get reqPickContact => 'Выберите контакт';

  @override
  String reqSent(String name) {
    return 'Счёт отправлен: $name';
  }

  @override
  String get reqFileTitle => 'Счёт';

  @override
  String noticeTooMany(String name) {
    return '$name: слишком много счетов.';
  }

  @override
  String get noticeOpen => 'Открыть';

  @override
  String get noticeCheckWords => 'Проверить';

  @override
  String get noticeView => 'Показать';

  @override
  String noticeDigestInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count счёта',
      many: '$count счетов',
      few: '$count счёта',
      one: '$count счёт',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestPaid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count счёта оплачено',
      many: '$count счетов оплачено',
      few: '$count счёта оплачено',
      one: '$count счёт оплачен',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestWithdrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count счёта отозвано',
      many: '$count счетов отозвано',
      few: '$count счёта отозвано',
      one: '$count счёт отозван',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestExpired(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count счёта истекло',
      many: '$count счетов истекло',
      few: '$count счёта истекли',
      one: '$count счёт истёк',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count нового обновления',
      many: '$count новых обновлений',
      few: '$count новых обновления',
      one: '$count новое обновление',
    );
    return '$_temp0';
  }

  @override
  String pairSaveContactTitle(String name) {
    return 'Сохранить контакт $name?';
  }

  @override
  String get pairSaveNewContact => 'Сохранить как новый контакт';

  @override
  String pairOtherAddressTitle(String name) {
    return 'Не добавлено к контакту $name';
  }

  @override
  String pairOtherAddressBody(String name) {
    return 'У контакта $name есть адрес Epicbox, который это сопряжение не может подтвердить.';
  }

  @override
  String get pairOtherAddress =>
      'У этого контакта есть адрес Epicbox, который это сопряжение не может подтвердить.';

  @override
  String pairAddToNamed(String name) {
    return 'Добавить к контакту $name';
  }

  @override
  String get pairAddToAContact => 'Добавить к контакту';

  @override
  String pairSavedAs(String name) {
    return 'Сохранено как $name.';
  }

  @override
  String pairDurDays(int days, int hours) {
    return '$days дн. $hours ч';
  }

  @override
  String pairDurHours(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String pairDurMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get pairDurUnderMinute => 'меньше минуты';

  @override
  String get pairBack => 'Назад';

  @override
  String get pairNotInContacts => 'Нет в контактах';

  @override
  String get helpPairingSection => 'Сопряжение';

  @override
  String get helpPairingLede =>
      'Сопряжение выполняется один раз; платежи, файлы платежей и счета с этим контактом запечатываются.';

  @override
  String get helpPairWhatTitle => 'Что такое сопряжение';

  @override
  String get helpPairWhatShort =>
      'Выполните сопряжение один раз; после этого платежи, файлы платежей и счета между двумя кошельками запечатываются.';

  @override
  String get helpPairWhatP1 =>
      'Сопряжение связывает два кошелька один раз: запросом контакту, которому вы платили через Epicbox, или приглашением, отсканированным как QR-код или открытым как ссылка. Каждый кошелёк хранит ключ, созданный только для этого контакта; больше никому ничего не передаётся.';

  @override
  String get helpPairWhatP2 =>
      'После сопряжения платежи, файлы платежей и счета между двумя кошельками **запечатываются**: прочитать их может только другой кошелёк, а личность контакта проверяется. Платежи сопряжённому контакту запечатываются по умолчанию; см. «Платежи после сопряжения».';

  @override
  String get helpPairWhatStep1 =>
      'Откройте [[Контакты|Contacts]] и выберите **Сопрячь**.';

  @override
  String get helpPairWhatStep2 =>
      'Выполните сопряжение с контактом или покажите приглашение, чтобы другой кошелёк его отсканировал.';

  @override
  String get helpPairWhatStep3 =>
      'Сравните проверочные слова с контактом (после запроса не нужно), затем нажмите **Совпадают**.';

  @override
  String get helpPairWhatP3 =>
      'Для сопряжения нужен BT Wallet с обеих сторон. Несопряжённый контакт по-прежнему получает обычные файлы платежей и платежи на публичный адрес Epicbox.';

  @override
  String get helpPairInvTitle => 'Счета от сопряжённых контактов';

  @override
  String get helpPairInvShortDesktop =>
      'Просить вас об оплате может только проверенный контакт, которому вы разрешили. Каждый счёт ждёт пароля кошелька.';

  @override
  String get helpPairInvShort =>
      'Присылать счета может только проверенный контакт, которому это разрешено. Каждый счёт ждёт одобрения.';

  @override
  String get helpPairInvP1 =>
      'Сопряжённый магазин, биржа или человек может присылать счета, когда это разрешено: **Разрешить счета** на странице контакта или в разделе [[Настройки › Счета|Settings › Invoices]]. Переключатель работает только для проверенного контакта.';

  @override
  String get helpPairInvP2Desktop =>
      'Счёт появляется в разделе [[Счета › Оплатить|Invoices › Pay]] с именем контакта, суммой и номером. Ничего не оплачивается без одобрения с паролем кошелька. Счёт никогда не добавляет монеты в этот кошелёк.';

  @override
  String get helpPairInvP2 =>
      'Счёт появляется в разделе [[Счета › Оплатить|Invoices › Pay]] с именем контакта, суммой и номером. Ничего не оплачивается без одобрения с PIN-кодом. Счёт никогда не добавляет монеты в этот кошелёк.';

  @override
  String get helpPairInvP3 =>
      'Выключение действует сразу: новые счета от этого контакта отбрасываются, а открытые отклоняются.';

  @override
  String get helpPairRestoreTitle => 'Что даёт восстановление';

  @override
  String get helpPairRestoreShort =>
      'Восстановление по фразе восстановления с файлом данных кошелька возвращает все сопряжения; без него повторное сопряжение находит те же ключи.';

  @override
  String get helpPairRestoreP1 =>
      'С файлом данных кошелька восстановление возвращает все сопряжения без изменений: те же ключи, те же отметки «Проверено», те же настройки. Контакты ничего не заметят.';

  @override
  String get helpPairRestoreP2 =>
      'Без файла сопряжения пропадают из этого кошелька, но ключи — нет: они получаются из фразы восстановления. Повторите сопряжение с контактом, у которого оно сохранилось, и кошелёк контакта найдёт те же ключи, покажет, что они вернулись, и сохранит отметку «Проверено». В этом кошельке «Запечатывать файлы платежей» и «Разрешить счета» возвращаются к значениям по умолчанию.';

  @override
  String get helpPairRestoreP3 =>
      'Контакт видит **Ключи изменились**, только если фраза другая. Это может значить новый кошелёк или то, что кто-то другой использует это имя. Выполните проверку снова, прежде чем доверять.';

  @override
  String get helpPairRestoreP4 =>
      'Используйте сопряжение только на одном устройстве за раз. Данные кошелька, импортированные на втором устройстве, спросят, прежде чем использовать там контакты.';

  @override
  String get deskConPickForPairing =>
      'Сопряжение будет добавлено к выбранному контакту.';

  @override
  String txDetailsCancelHold(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other:
          'Отмена станет возможна через $minutes минуты, если отправитель к тому времени не опубликует платёж.',
      many:
          'Отмена станет возможна через $minutes минут, если отправитель к тому времени не опубликует платёж.',
      few:
          'Отмена станет возможна через $minutes минуты, если отправитель к тому времени не опубликует платёж.',
      one:
          'Отмена станет возможна через $minutes минуту, если отправитель к тому времени не опубликует платёж.',
    );
    return '$_temp0';
  }

  @override
  String get txDetailsCancelRefusedOnNetwork =>
      'Не отменено: платёж уже есть в сети. Он будет завершён после подтверждения.';

  @override
  String get contactStar => 'В избранное';

  @override
  String get contactUnstar => 'Из избранного';

  @override
  String get contactStarred => 'В избранном';

  @override
  String get contactsImport => 'Импортировать контакты';

  @override
  String get contactsExport => 'Экспортировать контакты';

  @override
  String contactsExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Экспортировано $count контакта',
      many: 'Экспортировано $count контактов',
      few: 'Экспортировано $count контакта',
      one: 'Экспортирован $count контакт',
    );
    return '$_temp0';
  }

  @override
  String get contactsExportHolds =>
      'Файл содержит имена, заметки и адреса. Без ключей и сопряжений.';

  @override
  String get contactsImportTitle => 'Импортировать контакты?';

  @override
  String contactsImportNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count нового контакта',
      many: '$count новых контактов',
      few: '$count новых контакта',
      one: '$count новый контакт',
    );
    return '$_temp0';
  }

  @override
  String contactsImportMerged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count контакта обновлены',
      many: '$count контактов обновлены',
      few: '$count контакта обновлены',
      one: '$count контакт обновлён',
    );
    return '$_temp0';
  }

  @override
  String contactsImportSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count уже сохранены',
      many: '$count уже сохранены',
      few: '$count уже сохранены',
      one: '$count уже сохранён',
    );
    return '$_temp0';
  }

  @override
  String contactsImportLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Пропущено $count: нет адреса, на который этот кошелёк может отправить',
      many:
          'Пропущено $count: нет адреса, на который этот кошелёк может отправить',
      few:
          'Пропущено $count: нет адреса, на который этот кошелёк может отправить',
      one:
          'Пропущен $count: нет адреса, на который этот кошелёк может отправить',
    );
    return '$_temp0';
  }

  @override
  String contactsImportOtherNet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пропущено $count: адреса другой сети',
      many: 'Пропущено $count: адреса другой сети',
      few: 'Пропущено $count: адреса другой сети',
      one: 'Пропущен $count: адрес другой сети',
    );
    return '$_temp0';
  }

  @override
  String get contactsImportKeeps => 'Существующие данные сохраняются.';

  @override
  String get contactsImportDo => 'Импортировать';

  @override
  String get contactsImportNothing => 'Импортировать нечего.';

  @override
  String contactsImported(int added, int same) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'Добавлено $added контакта',
      many: 'Добавлено $added контактов',
      few: 'Добавлено $added контакта',
      one: 'Добавлен $added контакт',
    );
    String _temp1 = intl.Intl.pluralLogic(
      same,
      locale: localeName,
      other: '$same уже сохранены',
      many: '$same уже сохранены',
      few: '$same уже сохранены',
      one: '$same уже сохранён',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String contactsImportedAdded(int added) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'Добавлено $added контакта',
      many: 'Добавлено $added контактов',
      few: 'Добавлено $added контакта',
      one: 'Добавлен $added контакт',
    );
    return '$_temp0';
  }

  @override
  String get contactsImportNotFile => 'Этот файл не является файлом контактов.';

  @override
  String get contactsImportDamaged =>
      'Не удалось прочитать файл. Возможно, он повреждён.';

  @override
  String get contactsImportNewer =>
      'Этот файл создан более новой версией BT Wallet. Обновите приложение, чтобы импортировать его.';

  @override
  String get contactsImportEmpty => 'В файле нет контактов.';

  @override
  String get contactsImportAllOtherNet =>
      'Эти контакты относятся к другой сети. Ни один нельзя использовать здесь.';

  @override
  String get expPairing => 'Сопряжение';

  @override
  String get contactNoAddressPaired => 'Нет публичного адреса';

  @override
  String get contactSendKeysChanged => 'Перед отправкой проверьте контакт.';

  @override
  String contactSendNoSealed(String name) {
    return 'Кошелёк контакта $name не может открывать запечатанные сообщения. Попросите адрес.';
  }

  @override
  String sendRecipientPairing(String name, String route) {
    return '$name: $route';
  }

  @override
  String get sendClearRecipient => 'Очистить получателя';

  @override
  String txStatusWaitingFor(String name) {
    return 'Ждёт ответа: $name';
  }

  @override
  String txStepSentMailbox(String name) {
    return 'Отправлено через почтовый ящик контакта $name';
  }

  @override
  String txStepAnswerFrom(String name) {
    return 'Ответ от контакта $name';
  }

  @override
  String txStepCollecting(String name) {
    return 'Проверка почтового ящика контакта $name';
  }

  @override
  String deskTxStatusWaitingFor(String name) {
    return 'Ждёт подписи: $name';
  }

  @override
  String get reqToFile => 'Любой, файлом или QR-кодом';

  @override
  String get reqSaveFile => 'Сохранить файлом';

  @override
  String get reqCreate => 'Создать счёт';

  @override
  String get reqCreatedTitle => 'Счёт создан';

  @override
  String get reqCreatedLead =>
      'Передайте его плательщику файлом или QR-кодом. Ничего не будет оплачено, пока кошелёк плательщика не ответит.';

  @override
  String get reqHandFile => 'Файл';

  @override
  String get reqHandFileText =>
      'Отправьте файл плательщику. Откройте здесь файл ответа, чтобы завершить.';

  @override
  String get reqHandQr => 'QR-код';

  @override
  String get reqHandQrText =>
      'Покажите код плательщику. Отсканируйте здесь ответ, чтобы завершить.';

  @override
  String get reqFileLead =>
      'Отправьте этот файл плательщику. Кошелёк плательщика ответит файлом ответа; откройте его здесь, чтобы завершить.';

  @override
  String get reqByFile => 'Файлом';

  @override
  String get reqToAnyone => 'Любой, у кого есть файл';

  @override
  String get reqToAnyoneQr => 'Любой, у кого есть код или файл';

  @override
  String get reqToAnyoneCode => 'Любой, у кого есть код';

  @override
  String get reqFileWaitingCard =>
      'Ожидание файла ответа. Откройте его из раздела «Получить» или нажмите на сам файл.';

  @override
  String get reqAnyoneWaitingCard =>
      'Ожидание ответа. Отсканируйте код ответа или откройте файл ответа.';

  @override
  String get reqCodeWaitingCard => 'Ожидание ответа. Отсканируйте код ответа.';

  @override
  String get reqFromFileTitle => 'Счёт из файла';

  @override
  String get reqFromFileWarn =>
      'В файле не указано, кто создал этот счёт. Оплачивайте его, только если ждали его от знакомого.';

  @override
  String get reqApproveSaveAnswer => 'Одобрить и сохранить ответ';

  @override
  String get reqNotNow => 'Не сейчас';

  @override
  String get reqAnswerTitle => 'Ответ сохранён';

  @override
  String get reqAnswerLead =>
      'Отправьте этот файл ответа обратно получателю. Кошелёк получателя завершит и опубликует платёж.';

  @override
  String get reqFileAlreadyPaid => 'Этот счёт уже оплачен.';

  @override
  String get reqFileEnded => 'Этот счёт больше не действует.';

  @override
  String slateIncomingRequestAnswer(String amount) {
    return 'Ответ на счёт на сумму $amount.';
  }

  @override
  String get reqAnswerUnknown =>
      'Это ответ на счёт, которого в этом кошельке больше нет.';

  @override
  String get deskInvIssuerAnother => 'Ещё один счёт';

  @override
  String get deskImpOpenAnother => 'Открыть другой файл';

  @override
  String get deskInvIssuerToAnyone => 'Счёт для любого, у кого есть файл';

  @override
  String deskOnbImportRelayTitle(String name) {
    return 'Сервер Epicbox для кошелька $name';
  }

  @override
  String deskOnbImportRelayLead(String old) {
    return 'Старое приложение принимало платежи через $old.';
  }

  @override
  String deskOnbImportRelayKeep(String old) {
    return 'Оставить $old';
  }

  @override
  String get deskOnbImportRelayKeepHint =>
      'Адрес тот же; сервер добавляется в список Epicbox.';

  @override
  String deskOnbImportRelayApp(String current) {
    return 'Использовать $current';
  }

  @override
  String get deskOnbImportRelayAppHint => 'Кошелёк получит новый адрес.';

  @override
  String get deskOnbImportUnlockOld => 'Разблокировка старым паролем.';

  @override
  String get deskOnbImportUnlockNew =>
      'Разблокировка новым паролем, выбранным здесь.';

  @override
  String get deskOnbWelcomeOtherApps =>
      'Из Stack Wallet или Epic Pay: восстановите кошелёк по фразе восстановления.';

  @override
  String get deskOnbImportCloseFirstWindows =>
      'Закройте старый Epic Wallet перед импортом. В Windows нельзя проверить, запущен ли он ещё.';

  @override
  String get deskSetRecvEpicboxOwnHint =>
      'У этого кошелька собственный сервер Epicbox, перенесённый из старого приложения. Изменение здесь действует только для этого кошелька.';

  @override
  String get deskErrRestoreScanRequired =>
      'Восстановление не завершено. Получение и отправка станут доступны, когда закончится сканирование блокчейна.';

  @override
  String get deskSetupSkip => 'Пропустить настройку';

  @override
  String get deskOvRestoreTitle => 'Восстановление не завершено';

  @override
  String get deskOvRestoreRunning =>
      'Поиск монет этого кошелька в блокчейне. Полученные EPIC появляются, как только находятся; получение и отправка откроются, когда сканирование завершится.';

  @override
  String deskOvRestoreAfterHeight(String height) {
    return 'Монеты после блока $height уже найдены. Более ранние блоки ещё проверяются; отправка и получение откроются, когда проверка завершится.';
  }

  @override
  String get deskOvRestoreWaiting => 'Сканирование ждёт сети.';

  @override
  String get deskOvRestoreFailed =>
      'Сканирование остановилось, не дойдя до конца. Получение и отправка закрыты, пока оно не завершится.';

  @override
  String get deskOvRestoreProgress => 'Ход сканирования при восстановлении';

  @override
  String get deskSetRescanRestoreRunning =>
      'Идёт сканирование при восстановлении. Сверка баланса станет доступна, когда оно завершится.';

  @override
  String get deskSetRescanStartHeading => 'Откуда начать';

  @override
  String get deskOnbForgotLink => 'Забыли пароль?';

  @override
  String get deskOnbForgotTitle => 'Новый пароль';

  @override
  String deskOnbForgotLead(String name) {
    return 'Фраза восстановления кошелька $name заменяет его пароль. История, заметки и метки сохраняются; сканирование не нужно.';
  }

  @override
  String get deskOnbForgotPasswordLead =>
      'Фраза верна. Выберите новый пароль, который разблокирует этот кошелёк на этом компьютере.';

  @override
  String get deskOnbForgotSet => 'Установить пароль';

  @override
  String deskOnbForgotOtherWallet(String name) {
    return 'Эта фраза принадлежит другому кошельку, а не кошельку $name. Ничего не изменено.';
  }

  @override
  String get deskOnbSameNewPassword => 'Новый пароль';

  @override
  String get deskOvRestoredImportTitle => 'Кошелёк восстановлен';

  @override
  String get deskOvRestoredImportBody =>
      'Баланс восстановлен. Файл данных этого кошелька вернёт его историю, контакты, счета и настройки.';

  @override
  String get deskOvRestoredImportButton => 'Импортировать данные кошелька';

  @override
  String get deskOvRestoredImportLater =>
      'Позже: «Настройки › Кошелёк › Резервная копия».';

  @override
  String get deskOnbForgotNoCheck =>
      'Ничто в файлах этого кошелька не может подтвердить фразу, поэтому пароль остаётся прежним.';

  @override
  String deskOnbForgotRestoreHint(String name) {
    return 'Вместо этого восстановите его по фразе: кошелёк $name будет убран из списка, а его файлы останутся на этом компьютере.';
  }

  @override
  String get deskOnbForgotRestoreInstead => 'Восстановить по фразе';

  @override
  String get qrShowTitleRequest => 'Счёт';

  @override
  String get qrHiddenBodyRequest =>
      'Тот, кто его отсканирует, сможет оплатить этот счёт. Показывайте его только тому, кто платит.';

  @override
  String get qrStatusRequestHidden => 'Покажите это тому, кто платит.';

  @override
  String get qrStatusRequestShowing =>
      'Ожидание, пока плательщик отсканирует и одобрит. Затем отсканируйте ответ.';

  @override
  String qrSemanticsRequest(String state) {
    return 'QR-код счёта, $state';
  }

  @override
  String get qrHiddenBodyPaid =>
      'Покажите его устройству, которое запросило платёж. Использовать его сможет только тот кошелёк.';

  @override
  String get qrStatusPaidHidden => 'Покажите это тому, кто запросил.';

  @override
  String get qrStatusPaidShowing =>
      'Ожидание, пока получатель отсканирует и опубликует платёж.';

  @override
  String get qrStatusPaid => 'Оплачено.';

  @override
  String get receiveQrRequest => 'Запросить сумму';

  @override
  String get reqQrPaidTitle => 'Оплачено';

  @override
  String reqQrPaidHeadline(String amount) {
    return '$amount оплачено и опубликовано в сети.';
  }

  @override
  String get reqQrNew => 'Новый счёт';

  @override
  String get reqQrAlreadyPaid =>
      'Этот счёт уже оплачен. С этого кошелька ничего не списано: второй платёж остаётся заблокированным, пока плательщик не отменит его в «Активности» или пока через день не истечёт его срок.';

  @override
  String get reqFromQrTitle => 'Счёт из QR-кода';

  @override
  String get reqFromQrWarn =>
      'Не от сопряжённого контакта. В коде не указано, кто его создал: платите только человеку или магазину, который перед вами, и проверьте сумму.';

  @override
  String get reqApproveShowAnswer => 'Одобрить и показать ответ';

  @override
  String get reqQrAnswerTitle => 'Одобрено';

  @override
  String get reqQrAnswerLead =>
      'Получатель сканирует ответ и публикует платёж. До тех пор платёж ждёт в «Активности» со статусом «Ждёт получателя».';

  @override
  String get reqExpired =>
      'Срок этого счёта истёк. Попросите новый. Ничего не оплачено.';

  @override
  String get reqOtherChain =>
      'Этот счёт выставлен для другой сети Epic, или его срок не подходит для этой. Ничего не оплачено.';

  @override
  String get reqQrWrongReply =>
      'Этот ответ относится к другому счёту. Отсканируйте ответ на этот.';

  @override
  String get reqAnswerWaitingHelp =>
      'Если сканирование не удалось, покажите ответ ещё раз: ничего не оплачивается дважды. Если платёж так и не будет опубликован, верните монеты.';

  @override
  String get backupFileHolds =>
      'Содержит историю платежей, контакты, счета и настройки этого кошелька на текущий момент.';

  @override
  String get backupFileRestoreOrder =>
      'Чтобы восстановить: сначала введите фразу восстановления, затем импортируйте этот файл.';

  @override
  String backupRestoredSummary(String items) {
    return 'Импортировано: $items.';
  }

  @override
  String get backupListSeparator => ', ';

  @override
  String get backupListLastSeparator => ' и ';

  @override
  String backupRestoredPayments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n платежа',
      many: '$n платежей',
      few: '$n платежа',
      one: '$n платёж',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredNotes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n заметки',
      many: '$n заметок',
      few: '$n заметки',
      one: '$n заметка',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredLabels(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n метки',
      many: '$n меток',
      few: '$n метки',
      one: '$n метка',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredContacts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n контакта',
      many: '$n контактов',
      few: '$n контакта',
      one: '$n контакт',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredStars(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n избранных контакта',
      many: '$n избранных контактов',
      few: '$n избранных контакта',
      one: '$n избранный контакт',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredPairings(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n сопряжения',
      many: '$n сопряжений',
      few: '$n сопряжения',
      one: '$n сопряжение',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredInvoices(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n счёта',
      many: '$n счетов',
      few: '$n счёта',
      one: '$n счёт',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoredSettings => 'настройки';

  @override
  String get backupRestoredWalletName => 'название кошелька';

  @override
  String backupRestoredAlreadyHere(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n записи уже были здесь.',
      many: '$n записей уже были здесь.',
      few: '$n записи уже были здесь.',
      one: '$n запись уже была здесь.',
    );
    return '$_temp0';
  }

  @override
  String get backupSettingsTitle => 'Использовать настройки из этого файла?';

  @override
  String backupSettingsBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n настройки здесь отличаются от файла.',
      many: '$n настроек здесь отличаются от файла.',
      few: '$n настройки здесь отличаются от файла.',
      one: '$n настройка здесь отличается от файла.',
    );
    return '$_temp0 Остальное из файла уже импортировано.';
  }

  @override
  String get backupSettingsUseBackup => 'Из файла';

  @override
  String get backupSettingsKeepMine => 'Оставить текущие';

  @override
  String get deskEpicboxBlockedWord => 'Заблокирован';

  @override
  String get deskSlotHelp => 'Справка';

  @override
  String get deskSlotScanning => 'Сканирование блокчейна';

  @override
  String get deskSlotScanWaits => 'Сканирование ждёт сети';

  @override
  String get deskSlotScanStopped => 'Сканирование остановлено';

  @override
  String get deskSlotTryAgain => 'Повторить';

  @override
  String get deskSlotSending => 'Отправка платежа';

  @override
  String get deskSlotPaymentOut => 'Платёж в пути';

  @override
  String get deskSlotPaymentIn => 'Платёж поступает';

  @override
  String get deskSlotPaymentsOut => 'Платежи в пути';

  @override
  String get deskSlotPaymentsMoving => 'Платежи подтверждаются';

  @override
  String deskSlotOf(String done, String needed) {
    return '$done из $needed';
  }

  @override
  String get deskSlotWaitingBlock => 'ждёт блока';

  @override
  String get deskSlotNodeStarting => 'Запуск локального узла';

  @override
  String get deskSlotNodeSyncing => 'Синхронизация локального узла';

  @override
  String get deskSlotOpenRecheck => 'Открыть «Сверку баланса»';

  @override
  String get deskSlotOpenSend => 'Открыть «Отправить»';

  @override
  String get deskSlotOpenActivity => 'Открыть в «Активности»';

  @override
  String deskBarMenu(String app) {
    return 'Меню $app';
  }

  @override
  String get deskBarLock => 'Заблокировать кошелёк';

  @override
  String get deskBarShortcuts => 'Сочетания клавиш';

  @override
  String deskBarAbout(String app) {
    return 'О приложении $app';
  }

  @override
  String get deskBarQuit => 'Выйти';

  @override
  String get deskBarWalletsHere => 'Кошельки на этом компьютере';

  @override
  String get deskBarAddWallet => 'Добавить кошелёк';

  @override
  String get deskBarWalletSettings => 'Настройки кошелька';

  @override
  String get deskBarStatus => 'Состояние подключений';

  @override
  String get deskBarMinimise => 'Свернуть';

  @override
  String get deskBarMaximise => 'Развернуть';

  @override
  String get deskBarRestore => 'Восстановить';

  @override
  String get deskBarClose => 'Закрыть';

  @override
  String get deskBarSendRunningTitle => 'Идёт отправка платежа';

  @override
  String get deskBarSendRunningBody =>
      'Если закрыть сейчас, исход платежа останется неизвестным. Кошелёк может закрыться сам, когда платёж будет отправлен.';

  @override
  String get deskBarKeepOpen => 'Не закрывать';

  @override
  String get deskBarCloseAfterSend => 'Закрыть после отправки';

  @override
  String get deskBarClosesAfterSend => 'Закроется после отправки';

  @override
  String get deskBarClosing => 'Закрытие';

  @override
  String get deskBarKeyBack => 'Назад';

  @override
  String get deskBarKeyForward => 'Вперёд';

  @override
  String get deskBarKeyClose => 'Закрыть меню или окно';

  @override
  String get deskBarKeySubmit => 'Выполнить основное действие формы';

  @override
  String get deskBarKeyList => 'Этот список';

  @override
  String get deskBarCopyBuild => 'Скопировать сведения о сборке';

  @override
  String get deskBarKeyMenu => 'Открыть меню приложения';

  @override
  String get txDetailsCancelNotPostedBody =>
      'Этот платёж ещё может пройти позже.';

  @override
  String get cancelMoreInHelp => 'Как работает отмена';

  @override
  String deskTxCancelNotPostedBody(String amount, String who) {
    return '$amount EPIC, получатель: $who. Этот платёж ещё может пройти позже.';
  }

  @override
  String get deskOnbWalletNameEdit => 'Изменить название кошелька';

  @override
  String get deskOnbWalletNameField => 'Название кошелька';

  @override
  String deskOnbWalletNameIs(String name) {
    return 'Название кошелька: $name';
  }

  @override
  String sendTurnOnMethod(String method) {
    return 'Включить $method';
  }

  @override
  String get reqPickContactOrMethod => 'Выберите контакт или способ';

  @override
  String deskOnbUnlockOpened(String when) {
    return 'Открыт $when';
  }

  @override
  String get deskOwnYourNode => 'Свой узел';

  @override
  String deskOwnLabel(String where) {
    return 'Свой узел · $where';
  }

  @override
  String get deskOwnClassThisComputer => 'этот компьютер';

  @override
  String get deskOwnClassHome => 'домашняя сеть';

  @override
  String get deskOwnClassVpn => 'VPN';

  @override
  String get deskOwnFactMempool => 'Мемпул';

  @override
  String get deskOwnPoolEmpty => 'пусто';

  @override
  String deskOwnPoolWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ждут',
      many: '$count ждут',
      few: '$count ждут',
      one: '$count ждёт',
    );
    return '$_temp0';
  }

  @override
  String deskOwnSourceSite(String site) {
    return 'Опрашивается напрямую каждые 15 с · высота сети по данным $site';
  }

  @override
  String deskOwnSourceNodes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Опрашивается напрямую каждые 15 с · высота сети по данным $count публичного узла',
      many:
          'Опрашивается напрямую каждые 15 с · высота сети по данным $count публичных узлов',
      few:
          'Опрашивается напрямую каждые 15 с · высота сети по данным $count публичных узлов',
      one:
          'Опрашивается напрямую каждые 15 с · высота сети по данным $count публичного узла',
    );
    return '$_temp0';
  }

  @override
  String get deskOwnSourceNone =>
      'Опрашивается напрямую каждые 15 с · нет данных о высоте сети для сравнения';

  @override
  String get deskOwnSyncingLine =>
      'Пока он не синхронизирован, кошелёк не может через него отправлять и получать';

  @override
  String get deskOwnAccess => 'Доступ владельца';

  @override
  String get deskOwnAccessHint =>
      'С секретом владельца узла эта страница показывает этап синхронизации и пиров и позволяет заблокировать пира. Секрет хранится в связке ключей этого компьютера и никогда не попадает в настройки или файл данных кошелька.';

  @override
  String get deskOwnAccessNotSet => 'Не настроен';

  @override
  String get deskOwnAccessOn => 'Добавлен';

  @override
  String deskOwnAccessRefused(String time) {
    return 'Не принимается с $time';
  }

  @override
  String get deskOwnAccessRefusedBadge => 'Не принят';

  @override
  String get deskOwnAccessTor => 'Не используется, пока включён Tor';

  @override
  String get deskOwnAccessNote =>
      'Пиры и сведения о синхронизации берутся из API владельца узла.';

  @override
  String get deskOwnAdd => 'Добавить…';

  @override
  String get deskOwnUpdate => 'Обновить…';

  @override
  String get deskOwnRemove => 'Удалить';

  @override
  String get deskOwnAdded => 'Доступ владельца добавлен';

  @override
  String get deskOwnRemoved => 'Доступ владельца удалён';

  @override
  String deskOwnDlgTitle(String host) {
    return 'Доступ владельца к $host';
  }

  @override
  String get deskOwnDlgWhere =>
      'Секрет — первая строка файла .api_secret в папке данных узла (~/.epic/main на компьютере узла).';

  @override
  String get deskOwnDlgPaste => 'Вставьте секрет';

  @override
  String get deskOwnDlgPick => 'Выбрать файл…';

  @override
  String deskOwnDlgFileRead(String file) {
    return 'Прочитано из $file';
  }

  @override
  String get deskOwnDlgFileEmpty => 'В этом файле нет секрета';

  @override
  String get deskOwnDlgPlainTitle =>
      'Секрет передаётся по домашней сети без шифрования';

  @override
  String get deskOwnDlgPlainText =>
      'В общей сети подключайтесь к узлу через VPN или https либо запустите кошелёк на компьютере узла.';

  @override
  String get deskOwnDlgPlainAgain => 'Больше не показывать для этого узла';

  @override
  String get deskOwnDlgRefused => 'Узел не принял этот секрет';

  @override
  String get deskOwnDlgNoAnswer => 'Узел не ответил; секрет сохранён';

  @override
  String get deskOwnDlgAdd => 'Добавить';

  @override
  String get deskOwnDownTitle => 'Свой узел не отвечает';

  @override
  String deskOwnDownText(String host) {
    return 'Тем временем кошелёк использует $host и вернётся, когда этот узел ответит дважды подряд.';
  }

  @override
  String deskOwnUsingMeanwhile(String host) {
    return 'временно используется $host';
  }

  @override
  String deskOwnUsingUntilSynced(String host) {
    return 'используется $host до синхронизации';
  }

  @override
  String get deskOwnTryNow => 'Проверить сейчас';

  @override
  String deskOwnUseForGood(String host) {
    return 'Оставить $host';
  }

  @override
  String get deskOwnSyncTitle =>
      'Использовать публичный узел, пока этот узел синхронизируется?';

  @override
  String deskOwnSyncText(String host) {
    return '$host может заменить его, пока этот узел не синхронизируется.';
  }

  @override
  String get deskOwnWaitForMine => 'Ждать этот узел';

  @override
  String deskOwnSyncUsingTitle(String host) {
    return 'Используется $host до синхронизации этого узла';
  }

  @override
  String get deskOwnSyncUsingText =>
      'Кошелёк вернётся, когда этот узел начнёт принимать транзакции.';

  @override
  String get deskOwnMine => 'Свой узел';

  @override
  String deskOwnMineHint(String site) {
    return 'Опрашивает сам узел вместо $site и предлагает доступ владельца. Для узла, который вы держите сами.';
  }

  @override
  String get deskOwnSlotSyncing => 'Свой узел синхронизируется';

  @override
  String ownNodeLabel(String where) {
    return 'Свой узел · $where';
  }

  @override
  String get ownNodeThisPhone => 'это устройство';

  @override
  String get ownNodeHome => 'домашняя сеть';

  @override
  String get ownNodeVpn => 'VPN';

  @override
  String get ownNodeSynced => 'Синхронизирован';

  @override
  String get ownNodeSyncing => 'Синхронизация…';

  @override
  String get ownNodeBehind => 'Отстаёт';

  @override
  String get ownNodeFactBehind => 'Отставание';

  @override
  String get ownNodeFactLatency => 'Задержка';

  @override
  String get ownNodeFactAccepts => 'Принимает транзакции';

  @override
  String get ownNodeFactMempool => 'Мемпул';

  @override
  String get ownNodeYes => 'Да';

  @override
  String get ownNodeNotYet => 'Пока нет';

  @override
  String get ownNodeUnknown => 'Неизвестно';

  @override
  String get ownNodePoolEmpty => 'пусто';

  @override
  String ownNodePoolWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ждут',
      many: '$count ждут',
      few: '$count ждут',
      one: '$count ждёт',
    );
    return '$_temp0';
  }

  @override
  String get ownNodeAskedDirectly =>
      'Опрашивается напрямую с этого устройства каждые 15 с';

  @override
  String get deskConExportDo => 'Экспортировать';

  @override
  String get deskSetAboutDownloadPage => 'Страница загрузки';

  @override
  String get deskUpdManual =>
      'Эта копия не может сама устанавливать обновления.';

  @override
  String get deskUpdDownloadInstall => 'Скачать и установить';

  @override
  String get deskUpdReadyTitle => 'Перезапустите для обновления';

  @override
  String get deskUpdReadyBody =>
      'Кошелёк заблокируется, а приложение откроется снова.';

  @override
  String get deskUpdRestartNow => 'Перезапустить';

  @override
  String get deskUpdLater => 'Позже';

  @override
  String get sendTorNotInVersion =>
      'Эта версия не может отправлять на адреса Tor.';

  @override
  String get methodSendDirectLineNoTor =>
      'Кошелёк получателя должен быть открыт.';

  @override
  String get contactsAddressInvalidAnyNoTor =>
      'Недействительный адрес. Используйте адрес Epicbox (es5x…@сервер), адрес «Ссылка» (https://…) или ссылку epic1 (epic:epic1…).';

  @override
  String get handshakeLink1NoTor =>
      'Этот кошелёк отправляет платёж прямо кошельку получателя, через интернет. Монеты блокируются.';

  @override
  String get tourPhoneWalletTextNoTor =>
      'Баланс, «Отправить» и «Получить». Статус справа вверху показывает подключение: нажмите на него, чтобы увидеть узел и почтовые ящики. Ниже — последние платежи.';

  @override
  String deskNoTorSetTxDirectHint(String port) {
    return 'Платежи от кошелька к кошельку по веб-адресу (http://host:$port), без сервера посередине. Оба кошелька должны быть открыты. Добавляет способ «Ссылка · HTTP» на страницу «Отправить», а его адрес — на страницу «Получить». Все кошельки.';
  }

  @override
  String get deskNoTorTxDetailsFromBad => 'Укажите адрес Epicbox или http(s).';

  @override
  String get errorInputsSpentElsewhere =>
      'Узел показывает эти монеты уже потраченными, а это устройство их не тратило. Скорее всего, это сделало другое устройство с этим кошельком.';

  @override
  String get errorInputsReorged =>
      'Недавний блок в сети был заменён. Ваш платёж пройдёт, когда его снова подтвердят, обычно в течение нескольких минут.';

  @override
  String get errorSlateTooLarge =>
      'Слишком много выходов для одной транзакции. Объедините их кнопкой «Объединить» на экране «Выходы», затем отправьте снова.';

  @override
  String get errorRecoveryOpen => 'Возврат монет этого платежа уже идёт.';

  @override
  String get errorNotRecoverable =>
      'Монеты этого платежа больше нельзя вернуть. Возможно, платёж уже в сети.';

  @override
  String get recoverNotNowRequest =>
      'Сейчас монеты нельзя вернуть. Если платёж не завершится, они вернутся на баланс, когда истечёт его срок.';

  @override
  String get errorResendRecovered =>
      'Возврат монет этого платежа уже был начат, поэтому он не будет отправлен снова.';

  @override
  String get errorOnChain =>
      'Платёж уже есть в блоке. После следующего обновления он будет показан как подтверждённый.';

  @override
  String get errorInPool =>
      'Платёж всё ещё есть в сети. Он может подтвердиться; попробуйте снова через несколько минут.';

  @override
  String get errorNeedsSpendBack =>
      'Другая сторона ещё может завершить этот платёж. Отменить его можно только возвратом его монет в этот кошелёк, за это взимается комиссия.';

  @override
  String get errorPoolUnread => 'Узел не ответил. Ничего не изменено.';

  @override
  String get errorNotPosted =>
      'Платёж сохранён, но узел его не принял. Кошелёк опубликует его снова при следующем обновлении.';

  @override
  String get cancelAlreadyCancelled => 'Этот платёж уже отменён.';

  @override
  String get cancelSpentElsewhere =>
      'Платёж отменён. Его монеты уже потрачены на другом устройстве с этой фразой восстановления.';

  @override
  String scanOnNetwork(String amount) {
    return 'Баланс в сети: $amount';
  }

  @override
  String get scanUndecided =>
      'Не удалось спросить узел о каждом платеже. Запустите сканирование снова.';

  @override
  String get scanOpenTitle => 'Неподтверждённые платежи';

  @override
  String scanCountsChange(String amount) {
    return 'учитывает сдачу $amount';
  }

  @override
  String scanLocks(String amount) {
    return 'блокирует $amount';
  }

  @override
  String get scanStatusOpen => 'Открыт';

  @override
  String get scanStatusCancelled => 'Отменён';

  @override
  String get scanStatusConfirmed => 'Подтверждён';

  @override
  String get scanStatusSpendingBack => 'Монеты возвращаются';

  @override
  String scanStatusKept(String reason) {
    return 'Остаётся открытым: $reason';
  }

  @override
  String get scanKeptInPool => 'он ещё есть в сети';

  @override
  String get scanKeptPoolUnread => 'узел не ответил';

  @override
  String get scanKeptNodeUnread => 'не удалось спросить узел';

  @override
  String get scanKeptRecoveryOpen => 'монеты уже возвращаются';

  @override
  String get scanKeptSpendBackRefused => 'узел отклонил возврат монет';

  @override
  String get scanKeptSpendBackFailed => 'не удалось вернуть монеты';

  @override
  String get scanKeptChanged => 'он изменился во время сканирования';

  @override
  String scanPaymentFallback(String id) {
    return 'Платёж $id';
  }

  @override
  String get deskErrInputsSpentElsewhere =>
      'Узел показывает эти монеты уже потраченными, а этот кошелёк их не тратил. Скорее всего, это сделал другой кошелёк с той же фразой восстановления.';

  @override
  String get slAddedByYou => 'Добавлен вами';

  @override
  String slCount(int n, int limit) {
    return '$n из $limit';
  }

  @override
  String get slKeepOne => 'Оставьте хотя бы один.';

  @override
  String get slResetDefaults => 'Вернуть выбор по умолчанию';

  @override
  String get slReset => 'Возвращён выбор по умолчанию.';

  @override
  String get txSentFromOtherWallet => 'Оплачено с другого устройства';

  @override
  String txSpokenSentFromOtherWallet(String amount) {
    return 'Оплачено с другого устройства, $amount';
  }

  @override
  String get txDetailsOtherWallet =>
      'Оплачено с другого устройства с этой фразой восстановления. Сумма включает комиссию.';

  @override
  String get txSentFromOtherWalletUnverified =>
      'Оплачено с другого устройства · не проверено';

  @override
  String get txDetailsUnverified =>
      'Не проверено: пока об этом сообщает только узел. Чтобы подтвердить, выполните сверку баланса.';

  @override
  String get txDetailsFeeInAmount => 'Включена в сумму';

  @override
  String get txReceivedByOtherWallet => 'Получено на другом устройстве';

  @override
  String txSpokenReceivedByOtherWallet(String amount) {
    return 'Получено на другом устройстве, $amount';
  }

  @override
  String get txDetailsOtherWalletIn =>
      'Получено на другом устройстве с этой фразой восстановления.';

  @override
  String get expLinkedDevices => 'Связанные устройства';

  @override
  String get expLinkedDevicesHint =>
      'Этот кошелёк на двух устройствах: каждое показывает платежи другого. Экспериментально.';

  @override
  String get devicesThisPhone => 'Мобильное';

  @override
  String get devicesThisComputer => 'Компьютер';

  @override
  String get devicesSeenNow => 'связь: только что';

  @override
  String devicesSeenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'связь: $count мин назад',
      many: 'связь: $count мин назад',
      few: 'связь: $count мин назад',
      one: 'связь: $count мин назад',
    );
    return '$_temp0';
  }

  @override
  String devicesSeenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'связь: $count ч назад',
      many: 'связь: $count ч назад',
      few: 'связь: $count ч назад',
      one: 'связь: $count ч назад',
    );
    return '$_temp0';
  }

  @override
  String devicesSeenDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'связь: $count дн. назад',
      many: 'связь: $count дн. назад',
      few: 'связь: $count дн. назад',
      one: 'связь: $count дн. назад',
    );
    return '$_temp0';
  }

  @override
  String get devicesNotSeen => 'связи ещё не было';

  @override
  String get devicesThisDevice => 'Это устройство';

  @override
  String get devicesOthers => 'Связанное устройство';

  @override
  String get devicesEmpty =>
      'Настройте этот кошелёк на другом устройстве с той же фразой восстановления, затем свяжите их здесь.';

  @override
  String get devicesEmptyLine =>
      'Чтобы пользоваться этим кошельком на втором устройстве, настройте его там с той же фразой восстановления, затем свяжите их здесь. После этого оба показывают все платежи.';

  @override
  String get devicesLink => 'Связать устройство';

  @override
  String get devicesServers => 'Серверы';

  @override
  String get devicesPause => 'Пауза обмена';

  @override
  String get devicesPauseHint =>
      'На паузе новые платежи с одного устройства не появляются на другом. «Только узел» и «Аварийное отключение» тоже ставят на паузу.';

  @override
  String get devicesPauseInfo =>
      'Платежи, сделанные во время паузы, появятся на другом устройстве, когда обмен снова включится, если это произойдёт в течение 7 дней.';

  @override
  String get devicesHeld => 'Отложено';

  @override
  String devicesHeldBy(String name) {
    return 'Для платежа на устройстве $name';
  }

  @override
  String get devicesRelease => 'Освободить';

  @override
  String get txDeviceRelease => 'Освободить';

  @override
  String get devicesReleaseTitle => 'Освободить эту сумму?';

  @override
  String devicesReleaseBody(String name) {
    return 'Устройство $name, возможно, ещё завершит этот платёж. Тогда платёж, сделанный здесь этими деньгами, не пройдёт; ничего не потеряется. Это касается только этого устройства.';
  }

  @override
  String get devicesReleased => 'Освобождено на этом устройстве.';

  @override
  String get devicesRename => 'Переименовать';

  @override
  String get devicesNameLabel => 'Имя';

  @override
  String get devicesRemove => 'Удалить';

  @override
  String devicesRemoveTitle(String name) {
    return 'Удалить устройство $name?';
  }

  @override
  String devicesRemoveBody(String name) {
    return 'Это устройство и устройство $name перестанут обмениваться платежами. На устройстве $name кошелёк остаётся, и с него можно платить. Если устройство потеряно или в чужих руках, переведите деньги в новый кошелёк.';
  }

  @override
  String devicesRemoved(String name) {
    return 'Устройство $name удалено.';
  }

  @override
  String devicesRemovedBy(String name) {
    return 'Устройство $name удалило связь с этим устройством.';
  }

  @override
  String get devicesRemoving =>
      'Удаление… Другое устройство узнает об этом, когда это устройство выйдет в сеть.';

  @override
  String get devicesMoneyNote =>
      'Связь не ограничивает кошелёк этими двумя устройствами: любое устройство с фразой восстановления может платить из него.';

  @override
  String get devicesLinkedLine =>
      'Платежи, созданные на одном устройстве, видны на другом.';

  @override
  String get devicesUnsupported =>
      'Эта версия пока не умеет связывать устройства.';

  @override
  String get linkLead =>
      'На другом устройстве откройте «Настройки › Связанные устройства» и выберите «Связать устройство».';

  @override
  String get linkShowLead =>
      'На другом устройстве откройте «Настройки › Связанные устройства», выберите «Связать устройство» и отсканируйте этот QR-код.';

  @override
  String get linkShow => 'Показать QR-код';

  @override
  String get linkScan => 'Сканировать QR-код';

  @override
  String get linkPaste => 'Вставить приглашение';

  @override
  String get linkCopy => 'Копировать приглашение';

  @override
  String linkExpires(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Приглашение действует ещё $count мин.',
      many: 'Приглашение действует ещё $count мин.',
      few: 'Приглашение действует ещё $count мин.',
      one: 'Приглашение действует ещё $count мин.',
    );
    return '$_temp0';
  }

  @override
  String get linkWaiting => 'Ожидание другого устройства…';

  @override
  String linkWaitingFor(String name) {
    return 'Ожидание устройства $name…';
  }

  @override
  String get linkPasteLabel => 'Приглашение';

  @override
  String get linkGo => 'Связать';

  @override
  String get linkPicturesLabel => 'Четыре картинки';

  @override
  String linkDone(String name) {
    return 'Связано с устройством $name.';
  }

  @override
  String get linkFailedTitle => 'Не связано';

  @override
  String get linkFailInvalid => 'Это не приглашение устройства.';

  @override
  String get linkFailExpired => 'Срок приглашения истёк. Создайте новое.';

  @override
  String get linkFailNotFound => 'Это приглашение уже использовано.';

  @override
  String get linkFailOwn =>
      'Это приглашение с этого устройства. Отсканируйте его на другом.';

  @override
  String get linkFailOtherWallet =>
      'На двух устройствах открыты разные кошельки. На обоих нужен один и тот же кошелёк с той же фразой восстановления.';

  @override
  String get linkFailOtherWalletCode =>
      'Это приглашение от другого кошелька. На обоих устройствах нужен один и тот же кошелёк с той же фразой восстановления.';

  @override
  String get linkFailTooMany =>
      'Одно устройство уже связано. Сначала удалите его.';

  @override
  String get linkFailUnreachable =>
      'Не удалось связаться с другим устройством.';

  @override
  String txSentFromDevice(String device) {
    return 'Отправлено с устройства $device';
  }

  @override
  String sendHeldByDevice(String amount, String name) {
    return '$amount EPIC удерживается, пока устройство $name выполняет платёж.';
  }

  @override
  String get offerLinkRestore =>
      'Этот кошелёк есть и на другом устройстве? Свяжите их, чтобы оба показывали все платежи.';

  @override
  String get offerLinkOtherWallet =>
      'Платёж создан на вашем другом устройстве? Свяжите оба, чтобы оба показывали все платежи с подробностями.';

  @override
  String devicesReleasedRow(String name) {
    return 'Освобождено здесь · устройство $name ещё может отправить платёж';
  }

  @override
  String get deskDevPausedOffline => 'Приостановлено, пока включён «Офлайн».';

  @override
  String deskDevHeldAmount(String amount) {
    return '$amount EPIC';
  }

  @override
  String get deskDevRenameThis => 'Переименовать этот компьютер';

  @override
  String deskDevRenameDevice(String name) {
    return 'Переименовать: $name';
  }

  @override
  String get deskDevPasteLead =>
      'Вставьте приглашение, которое показывает другое устройство.';

  @override
  String get deskDevMakingCode => 'Создание приглашения…';

  @override
  String get deskDevConnecting => 'Подключение…';

  @override
  String get deskDevTheOther => 'Другое устройство';

  @override
  String get deskDevOfferReceived =>
      'Платёж получен на вашем другом устройстве? Свяжите оба, чтобы оба показывали все платежи с подробностями.';

  @override
  String devicesEndCancelled(String name) {
    return 'Отменён на устройстве $name';
  }

  @override
  String devicesEndFailed(String name) {
    return 'Сбой на устройстве $name';
  }

  @override
  String devicesEndExpired(String name) {
    return 'Истёк на устройстве $name';
  }

  @override
  String devicesEndLineCancelled(String name) {
    return 'Устройство $name отменило этот платёж. Ничего не оплачено; сумму снова можно тратить.';
  }

  @override
  String devicesEndLineExpired(String name) {
    return 'Устройство $name не завершило этот платёж вовремя. Сумму снова можно тратить.';
  }

  @override
  String devicesWhyNotDelivered(String name) {
    return 'Устройство $name не смогло доставить платёж получателю. Сумму снова можно тратить.';
  }

  @override
  String get devicesWhyRefused =>
      'Он не дошёл до получателя. Сумму снова можно тратить.';

  @override
  String get devicesWhyInputsSpent =>
      'Деньги, которые он использовал, раньше были потрачены в другом платеже.';

  @override
  String devicesWhyOther(String name) {
    return 'Устройство $name не смогло завершить платёж. Сумму снова можно тратить.';
  }

  @override
  String devicesStatusInfo(String name) {
    return 'Этот статус сообщило устройство $name. Окончательно то, что подтверждает сеть.';
  }

  @override
  String get syncHelpOtherDevice => 'Другое устройство';

  @override
  String get syncHelpServer => 'Интернет';

  @override
  String get syncHelpChain => 'Сеть';

  @override
  String get syncHelpStep1 => 'На этом устройстве делается платёж.';

  @override
  String get syncHelpStep2 =>
      'Он уходит на другое устройство в зашифрованном виде. Прочитать его могут только эти два устройства.';

  @override
  String get syncHelpStep3 => 'Другое устройство показывает его.';

  @override
  String get syncHelpStep4 =>
      'Сеть подтверждает его. Оба устройства показывают его как подтверждённый.';

  @override
  String get syncHelpDiagram =>
      'Как работают связанные устройства: платёж, сделанный на этом устройстве, уходит на другое устройство в зашифрованном виде; другое устройство показывает его; сеть подтверждает его.';

  @override
  String get syncHelpStatus => 'Текущее состояние';

  @override
  String get syncHelpPaused => 'Обмен на паузе';

  @override
  String get deskSetAdvConfirmations => 'Подтверждения';

  @override
  String deskSetAdvConfirmationsHint(int byDefault, int min, int max) {
    return 'Сколько блоков полученный платёж ждёт, прежде чем его выходы можно будет тратить. По умолчанию $byDefault; можно задать от $min до $max.';
  }

  @override
  String get deskSetAdvConfirmationsDefault => 'По умолчанию';

  @override
  String deskSetAdvConfirmationsReset(int count) {
    return 'Сбросить до $count';
  }

  @override
  String get deskSetAdvConfirmationsFewer => 'Меньше подтверждений';

  @override
  String get deskSetAdvConfirmationsMore => 'Больше подтверждений';

  @override
  String get deskSetAdvConfirmationsLowNote =>
      'Меньше подтверждений — быстрее, но менее надёжно.';

  @override
  String get deskSetAdvConfirmationsNotSaved => 'Подтверждения не изменены';

  @override
  String get deskSetPeersFirstSeenHint =>
      'Когда это приложение впервые увидело пира подключённым в этом сеансе.';

  @override
  String deskAppFirstScanProgress(int percent) {
    return 'Сканирование блокчейна · $percent %';
  }

  @override
  String deskAppFirstScanFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $countString выхода',
      many: 'Найдено $countString выходов',
      few: 'Найдено $countString выхода',
      one: 'Найден $countString выход',
    );
    return '$_temp0';
  }

  @override
  String get deskAppFirstScanShowLog => 'Показать журнал';

  @override
  String get deskAppFirstScanHideLog => 'Скрыть журнал';

  @override
  String deskNodeDurationDh(int days, int hours) {
    return '$days дн. $hours ч';
  }

  @override
  String deskNodeDurationH(int hours) {
    return '$hours ч';
  }

  @override
  String deskInvPayerAgoHoursOnly(int hours) {
    return '$hours ч';
  }

  @override
  String get slPlainHttpTitle => 'Использовать этот узел без шифрования?';

  @override
  String slPlainHttpBody(String host) {
    return '$host относится к общему диапазону адресов: это частная сеть tailnet (Tailscale) или сеть интернет-провайдера. По незашифрованному http любой в этой сети может прочитать, что кошелёк запрашивает у этого узла. Добавляйте его, только если адрес находится в tailnet под вашим управлением.';
  }

  @override
  String get slPlainHttpUse => 'Использовать узел';

  @override
  String get deskOwnAccessOnPlain =>
      'Добавлен · передаётся узлу без шифрования (http), виден в этой сети';

  @override
  String get slSwitchFirst => 'Сначала переключитесь';

  @override
  String get contactPaymentsNone => 'Платежей с этим контактом пока нет.';

  @override
  String get contactPaymentsAll => 'Все платежи';

  @override
  String restoreWordsAllOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Все $count слова верные.',
      many: 'Все $count слов верные.',
      few: 'Все $count слова верные.',
      one: '$count слово верное.',
    );
    return '$_temp0';
  }

  @override
  String restoreWordsUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count слова нет в списке.',
      many: '$count слов нет в списке.',
      few: '$count слов нет в списке.',
      one: '$count слова нет в списке.',
    );
    return '$_temp0';
  }

  @override
  String restoreWordNumber(int position) {
    return 'Слово $position';
  }

  @override
  String get deskActNoneUnderFilter => 'По этому фильтру ничего нет';

  @override
  String get deskOvSendWaitsNode =>
      'Отправка станет доступна, когда узел ответит.';

  @override
  String get deskSetRescanRecheck => 'Сверить';

  @override
  String get deskSetRescanRecheckAgain => 'Сверить снова';

  @override
  String contactsImportAddsAddress(String name, String method, String address) {
    return '$name получает адрес ($method): $address';
  }

  @override
  String get netStatusTurnOnHint =>
      'Выключено. Включается в разделе «Настройки › Платежи».';

  @override
  String get netStatusTurnOnHintNet =>
      'Выключено. Включается в разделе «Настройки › Сеть и приватность».';

  @override
  String get deskErrMacKeychain =>
      'macOS не разрешила приложению прочитать его сохранённые данные в связке ключей. Закройте BT Wallet и откройте снова; если macOS спросит, введите пароль входа в Mac и выберите «Всегда разрешать».';

  @override
  String get deskUpdOpenDmg => 'Открыть образ диска';

  @override
  String get deskUpdDmgHint =>
      'Приложение закроется и откроется образ диска: перетащите BT Wallet в «Программы» и замените старую версию. Epic Cash Desktop, если он там есть, переместите в Корзину.';

  @override
  String get balanceSheetTitle => 'Балансы';

  @override
  String pendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count в ожидании',
      many: '$count в ожидании',
      few: '$count в ожидании',
      one: '$count в ожидании',
    );
    return '$_temp0';
  }

  @override
  String get connectionsSheetTitle => 'Подключения';

  @override
  String settingsFileSyntaxError(String file, int line) {
    return '$file, строка $line: строку не удаётся прочитать. Действуют последние верные настройки.';
  }

  @override
  String settingsFileNotText(String file, int line) {
    return '$file, строка $line: это не текст в кавычках. Действует последнее верное значение.';
  }

  @override
  String settingsFileNotNumber(String file, int line) {
    return '$file, строка $line: это не целое число. Действует последнее верное значение.';
  }

  @override
  String settingsFileNotSwitch(String file, int line) {
    return '$file, строка $line: это не true и не false. Действует последнее верное значение.';
  }

  @override
  String settingsFileNotList(String file, int line) {
    return '$file, строка $line: это не список. Действует последнее верное значение.';
  }

  @override
  String settingsFileNotNodeAddress(String file, int line) {
    return '$file, строка $line: это не адрес узла. Действует последнее верное значение.';
  }

  @override
  String settingsFileNotEpicboxServer(String file, int line) {
    return '$file, строка $line: это не сервер Epicbox. Действует последнее верное значение.';
  }

  @override
  String settingsFileNotHostName(String file, int line) {
    return '$file, строка $line: это не имя хоста. Действует последнее верное значение.';
  }

  @override
  String settingsFileNotWebAddress(String file, int line) {
    return '$file, строка $line: это не веб-адрес. Действует последнее верное значение.';
  }

  @override
  String settingsFileNotOnion(String file, int line) {
    return '$file, строка $line: это не onion-адрес. Действует последнее верное значение.';
  }

  @override
  String settingsFileNotPort(String file, int line) {
    return '$file, строка $line: это не номер порта. Действует последнее верное значение.';
  }

  @override
  String settingsFileNotEpicboxAddress(String file, int line) {
    return '$file, строка $line: это не адрес Epicbox. Действует последнее верное значение.';
  }

  @override
  String settingsFileUnknownKey(String file, int line, String key) {
    return '$file, строка $line: неизвестный ключ $key, пропущен.';
  }

  @override
  String settingsFileConflict(String file, String key) {
    return 'Файл $file был изменён в то же время; оставлено его значение $key.';
  }

  @override
  String settingsFileRecreated(String file) {
    return 'Файл $file отсутствовал и записан заново.';
  }

  @override
  String settingsFileWriteFailed(String file) {
    return 'Не удалось записать $file. Изменение действует до закрытия приложения.';
  }

  @override
  String settingsFileReadFailed(String file) {
    return 'Не удалось прочитать $file. Действуют встроенные настройки.';
  }

  @override
  String get deskSetBackupServersTitle =>
      'Использовать серверы из этого файла?';

  @override
  String get deskSetBackupServersBody =>
      'Его списки узлов и серверов Epicbox отличаются от списков этого компьютера. Все кошельки здесь используют одни и те же списки.';

  @override
  String get deskSetBackupServersKeep => 'Этого компьютера';

  @override
  String get deskSetBackupServersUse => 'Из файла';

  @override
  String get deskSlNoNodeTitle => 'Узел не задан';

  @override
  String get deskSlNoNodeText =>
      'Список узлов пуст. Добавьте узел, чтобы проверять баланс и отправлять.';

  @override
  String get deskSlNoEpicboxTitle => 'Сервер Epicbox не задан';

  @override
  String get deskSlNoEpicboxText =>
      'Список серверов Epicbox пуст. Добавьте сервер, чтобы получить адрес Epicbox.';

  @override
  String get devicesOneOnly =>
      'Связать можно только одно устройство. Чтобы связать другое, удалите связанное.';

  @override
  String txReceivedOnDevice(String device) {
    return 'Получено на устройстве $device';
  }

  @override
  String txMovedToDevice(String device) {
    return 'Перемещено на устройство $device';
  }

  @override
  String txMovedFromDevice(String device) {
    return 'Перемещено с устройства $device';
  }

  @override
  String txMovedWithinDevice(String device) {
    return 'Перемещено внутри устройства $device';
  }

  @override
  String get txMovedAmount => 'Перемещено';

  @override
  String txSpokenReceivedOnDevice(String device, String amount) {
    return 'Получено на устройстве $device, $amount';
  }

  @override
  String txDetailsDeviceIn(String device) {
    return 'Этот платёж получило устройство $device.';
  }

  @override
  String txReceivingOnDevice(String device) {
    return 'Поступает на устройство $device';
  }

  @override
  String txDetailsDeviceReports(String device) {
    return 'Устройство $device получает этот платёж. Он войдёт в баланс, когда сеть его подтвердит.';
  }

  @override
  String get deskOnbNodeAdvanced => 'Дополнительно';

  @override
  String deskOnbNodePortsSub(String api, String p2p) {
    return 'API $api · P2P $p2p';
  }

  @override
  String get deskOnbNodeApiPort => 'Порт API';

  @override
  String get deskOnbNodeP2pPort => 'Порт P2P';

  @override
  String get deskOnbNodePortsWhy =>
      'Нужно, только если другой узел на этом компьютере или в сети использует эти порты.';

  @override
  String deskOnbNodePortRange(String min, String max) {
    return 'Число от $min до $max.';
  }

  @override
  String get deskOnbNodePortsSame => 'Порты должны различаться.';

  @override
  String deskOnbNodePortTaken(String port, String next) {
    return 'Порт $port занят другой программой. Порт $next свободен.';
  }

  @override
  String deskOnbNodePortUse(String port) {
    return 'Выбрать $port';
  }

  @override
  String get deskSetLnodePorts => 'Порты';

  @override
  String get deskSetLnodePortsTitle => 'Порты узла';

  @override
  String get deskSetLnodePortsDesc =>
      'Порты, которые слушает узел на этом компьютере. Меняйте порт, только если его уже занимает другая программа.';

  @override
  String get deskSetLnodePortsRestart =>
      'Узел перезапустится с новыми портами.';

  @override
  String get deskSetLnodePortsSaved => 'Порты сохранены';

  @override
  String get deskSetLnodePortsRestarting => 'Узел перезапускается.';

  @override
  String get deskSetLnodePortsNotSaved => 'Порты не сохранены';

  @override
  String get deskKitInfoLabel => 'Подробнее';

  @override
  String get advModeNodeOnly => 'Только узел';

  @override
  String get advModeKillSwitch => 'Аварийное отключение';

  @override
  String get advModeStandardHintHere =>
      'Подключается напрямую. Выберите «Только Tor», чтобы подключаться через Tor.';

  @override
  String get advModeStandardHintNoTor =>
      'Подключается напрямую к узлу и сервисам, которыми вы пользуетесь.';

  @override
  String get advModeTorOnlyHint =>
      'Всё идёт через Tor. Ничего не подключается, пока Tor не готов.';

  @override
  String get advModeNodeOnlyHint =>
      'Подключается только используемый узел. «Напрямую · QR» и «Напрямую · Файл» работают.';

  @override
  String get advModeKillSwitchHint =>
      'Ничего не подключается. Кошелёк работает офлайн с последним известным балансом, а платежи передаются файлом или QR-кодом.';

  @override
  String advModeConfirmTitle(String mode) {
    return 'Переключить на «$mode»?';
  }

  @override
  String advModeConfirmBody(int count, String mode) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count платежа ждут получателя через Epicbox или «Ссылку». Они приостановятся и продолжатся, когда вы выйдете из режима «$mode». Ничего не отменяется.',
      many:
          '$count платежей ждут получателя через Epicbox или «Ссылку». Они приостановятся и продолжатся, когда вы выйдете из режима «$mode». Ничего не отменяется.',
      few:
          '$count платежа ждут получателя через Epicbox или «Ссылку». Они приостановятся и продолжатся, когда вы выйдете из режима «$mode». Ничего не отменяется.',
      one:
          '$count платёж ждёт получателя через Epicbox или «Ссылку». Он приостановится и продолжится, когда вы выйдете из режима «$mode». Ничего не отменяется.',
    );
    return '$_temp0';
  }

  @override
  String get advModeConfirmSwitch => 'Переключить';

  @override
  String netMarkSemanticsDesk(String mode) {
    return 'Режим соединения: $mode. Показывает, что он делает.';
  }

  @override
  String get netMarkLineTorOnly => 'Каждое соединение идёт через Tor.';

  @override
  String get netMarkLineTorWaiting =>
      'Ожидание Tor. Пока он не готов, ничего не подключается.';

  @override
  String get netMarkLineNodeOnly =>
      'Только используемый узел. Почтовые ящики, Epicbox, «Ссылка», обновления и курс выключены.';

  @override
  String get netMarkLineKillSwitch =>
      'Ничего не подключается. Баланс и история — последние известные.';

  @override
  String get netMarkChange => 'Изменить';

  @override
  String statusOffByMode(String mode) {
    return 'Выключено ($mode)';
  }

  @override
  String get statusOffByModeDetailNet =>
      'Выключено режимом соединения. Изменить его можно в разделе «Настройки › Сеть и приватность».';

  @override
  String get netBlockEpicboxNodeOnly =>
      'Включён режим «Только узел»: Epicbox выключен. «Напрямую · Оплата по QR» и «Напрямую · Передача файла» работают.';

  @override
  String get netBlockLinkNodeOnly =>
      'Включён режим «Только узел»: «Ссылка» выключена. «Напрямую · Оплата по QR» и «Напрямую · Передача файла» работают.';

  @override
  String get netBlockSendKillSwitch =>
      'Включено «Аварийное отключение»: ничего не подключается. «Напрямую · Оплата по QR» и «Напрямую · Передача файла» работают.';

  @override
  String get netBlockNodeOnly => 'Выключено в режиме «Только узел».';

  @override
  String get netBlockKillSwitch =>
      'Выключено при «Аварийном отключении»: ничего не подключается.';

  @override
  String get netBlockWaitingForTorLong =>
      'Ожидание Tor. Пока он не готов, ничего не подключается.';

  @override
  String receiveEpicboxOffMode(String mode) {
    return 'Почтовые ящики и Epicbox выключены в режиме «$mode».';
  }

  @override
  String receiveEpicboxOffModeBody(String mode) {
    return 'Платежи на этот адрес ждут на сервере и поступят, когда вы выйдете из режима «$mode».';
  }

  @override
  String receiveLinkOffMode(String mode) {
    return 'Приём по «Ссылке» выключен в режиме «$mode».';
  }

  @override
  String updatesOffMode(String mode) {
    return 'Проверка обновлений выключена в режиме «$mode».';
  }

  @override
  String reportOffMode(String mode) {
    return 'Выключено в режиме «$mode». Сохраните отчёт в файл.';
  }

  @override
  String get recheckOffKill =>
      'Для сверки баланса нужен узел. Выключено при «Аварийном отключении».';

  @override
  String get postFinishedOffKill =>
      'Выключено при «Аварийном отключении»: здесь ничего не подключается.';

  @override
  String get postFinishedOffTor => 'Ожидание Tor. Для публикации нужен узел.';

  @override
  String get browserOffTorOnly => 'Откроется вне Tor. Лучше скопируйте ссылку.';

  @override
  String browserOffMode(String mode) {
    return 'Выключено в режиме «$mode». Лучше скопируйте ссылку.';
  }

  @override
  String get netChangeLink => 'Изменить';

  @override
  String get lastKnownCaption => 'Последние данные';

  @override
  String get lastKnownList => 'Последние данные · Аварийное отключение';

  @override
  String lastKnownConfirming(String text) {
    return '$text · последние данные';
  }

  @override
  String get coldNeedsOnlineCheck =>
      'Сначала нужна одна проверка баланса в сети.';

  @override
  String get finalizeNotPostedTitle => 'Готов, не опубликован';

  @override
  String finalizeNotPostedBody(String amount) {
    return '$amount: платёж готов. Включено «Аварийное отключение», поэтому это устройство не может его опубликовать: сохраните его или покажите как QR-код для устройства, которое в сети.';
  }

  @override
  String get finishedSaveFile => 'Сохранить файл';

  @override
  String get finishedShowQr => 'Показать QR-код';

  @override
  String finishedSaved(String name) {
    return 'Сохранено: $name';
  }

  @override
  String get finishedQrTitle => 'Готовый платёж';

  @override
  String get finishedUnavailable =>
      'Эта версия пока не умеет сохранять готовый платёж.';

  @override
  String get finishedFailed => 'Не удалось прочитать готовый платёж.';

  @override
  String get txPostElsewhere => 'Опубликовать с другого устройства';

  @override
  String get txPostElsewhereKill =>
      'Завершён при «Аварийном отключении». Сохраните его или покажите QR-код, затем опубликуйте с устройства, которое в сети.';

  @override
  String get txPostElsewhereAfter =>
      'Завершён при «Аварийном отключении», в блокчейне его пока нет. Опубликуйте его отсюда или дождитесь устройства, которое его опубликовало.';

  @override
  String get txPostNow => 'Опубликовать сейчас';

  @override
  String get txModeFinishedKill => 'Завершён при «Аварийном отключении»';

  @override
  String get txModeRow => 'Режим';

  @override
  String get postFinishedTitle => 'Опубликовать готовый платёж';

  @override
  String get postFinishedIntroOffline =>
      'Опубликуйте платёж, который другое устройство завершило без подключения.';

  @override
  String get postFinishedOpenFile => 'Открыть файл';

  @override
  String get postFinishedScanQr => 'Сканировать код';

  @override
  String get postFinishedPaste => 'Вставить';

  @override
  String get postFinishedChooseFile => 'Выбрать файл';

  @override
  String get postFinishedSummary => 'Готовый платёж';

  @override
  String get postFinishedAmount => 'Сумма';

  @override
  String get postFinishedFee => 'Комиссия';

  @override
  String get postFinishedKernel => 'Ядро';

  @override
  String get postFinishedNote =>
      'Публикация отправляет платёж в сеть. Кошелёк, который его создал, покажет, что платёж подтверждается, когда увидит его в блокчейне.';

  @override
  String get postFinishedPost => 'Опубликовать';

  @override
  String get postFinishedPosting => 'Публикация…';

  @override
  String get postFinishedDone => 'Опубликовано';

  @override
  String get postFinishedDoneBody =>
      'Узел его принял. Кошелёк, который его создал, покажет, что платёж подтверждается, когда увидит его в блокчейне.';

  @override
  String get postFinishedNotFinished =>
      'Это не готовый платёж. Откройте файл, сохранённый у платежа со статусом «Опубликовать с другого устройства», или отсканируйте его QR-код.';

  @override
  String get postFinishedFailed => 'Узел его не принял. Попробуйте ещё раз.';

  @override
  String get postFinishedUnreachable => 'Узел не отвечает.';

  @override
  String deskFinNotPostedKillBody(String amount) {
    return '$amount: платёж готов, но включено «Аварийное отключение», поэтому этот компьютер не может его опубликовать. Сохраните или скопируйте его, затем опубликуйте с устройства в сети: «Получить › Файлы платежей › Открыть».';
  }

  @override
  String netMarkRowLabel(String mode) {
    return 'Режим соединения: $mode';
  }

  @override
  String get qrStatusFinishedHidden => 'Скрыт';

  @override
  String get qrStatusFinishedShowing =>
      'Ожидание, пока устройство в сети отсканирует код.';

  @override
  String qrSemanticsFinished(String state) {
    return 'QR-код готового платежа, $state';
  }

  @override
  String get qrHiddenBodyFinished =>
      'Покажите его устройству, которое в сети. Оно опубликует платёж; ключ не нужен.';

  @override
  String get qrScanFinished => 'Сканировать готовый платёж';

  @override
  String get qrScanNotFinished => 'Этот код — не готовый платёж.';

  @override
  String get qrScanAimFinished =>
      'Наведите камеру на код на другом устройстве.';

  @override
  String get cancelStoppedWaitingText =>
      'Монеты снова можно тратить. Платёж ещё может пройти; если пройдёт, он будет показан как оплаченный.';

  @override
  String get errorPaymentCancelledCoinsMoved =>
      'Этот платёж был отменён, а его монеты уже переведены. Он больше не может пройти.';

  @override
  String get errorPinKeyLost =>
      'Теперь этот кошелёк открывается фразой восстановления. Нажмите «Забыли PIN-код?» и восстановите его, с паролем, если он был задан.';

  @override
  String get errorKeystoreRefused =>
      'Устройство не выдало ключ кошелька. Разблокируйте устройство его собственным PIN-кодом или отпечатком пальца и повторите попытку.';

  @override
  String get errorBiometricsChanged =>
      'Отпечатки пальцев или лицо на этом устройстве изменились. Биометрическая разблокировка выключена; её можно снова включить в настройках.';

  @override
  String get unlockTryAgain => 'Повторить';

  @override
  String get settingsChangePassphrase => 'Сменить пароль';

  @override
  String get passphraseLabel => 'Пароль';

  @override
  String passphraseChoose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Придумайте пароль не короче $count символа, не только из цифр',
      many: 'Придумайте пароль не короче $count символов, не только из цифр',
      few: 'Придумайте пароль не короче $count символов, не только из цифр',
      one: 'Придумайте пароль не короче $count символа, не только из цифр',
    );
    return '$_temp0';
  }

  @override
  String get passphraseRepeat => 'Повторите пароль';

  @override
  String get passphraseMismatch => 'Пароли не совпадают';

  @override
  String get passphraseSet => 'Пароль задан';

  @override
  String get passphraseSetBiometricsOff =>
      'Пароль задан. Снова включите биометрическую разблокировку ниже.';

  @override
  String get passphraseForgot => 'Забыли пароль?';

  @override
  String get passphrasePromptTitle => 'Введите пароль';

  @override
  String get passphraseEnterCurrent => 'Введите текущий пароль';

  @override
  String get passphraseCurrentLabel => 'Текущий пароль';

  @override
  String get passphraseChooseTitle => 'Придумайте пароль';

  @override
  String passphraseRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не короче $count символа и не только из цифр.',
      many: 'Не короче $count символов и не только из цифр.',
      few: 'Не короче $count символов и не только из цифр.',
      one: 'Не короче $count символа и не только из цифр.',
    );
    return '$_temp0';
  }

  @override
  String passwordCharacterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count символа',
      many: '$count символов',
      few: '$count символа',
      one: '$count символ',
    );
    return '$_temp0';
  }

  @override
  String get passwordCrackUnderMinute => 'взлом меньше чем за минуту';

  @override
  String passwordCrackMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'взлом примерно за $count минуты',
      many: 'взлом примерно за $count минут',
      few: 'взлом примерно за $count минуты',
      one: 'взлом примерно за $count минуту',
    );
    return '$_temp0';
  }

  @override
  String passwordCrackHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'взлом примерно за $count часа',
      many: 'взлом примерно за $count часов',
      few: 'взлом примерно за $count часа',
      one: 'взлом примерно за $count час',
    );
    return '$_temp0';
  }

  @override
  String passwordCrackDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'взлом примерно за $count дня',
      many: 'взлом примерно за $count дней',
      few: 'взлом примерно за $count дня',
      one: 'взлом примерно за $count день',
    );
    return '$_temp0';
  }

  @override
  String passwordCrackMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'взлом примерно за $count месяца',
      many: 'взлом примерно за $count месяцев',
      few: 'взлом примерно за $count месяца',
      one: 'взлом примерно за $count месяц',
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
      other: 'взлом примерно за $countString года',
      many: 'взлом примерно за $countString лет',
      few: 'взлом примерно за $countString года',
      one: 'взлом примерно за $countString год',
    );
    return '$_temp0';
  }

  @override
  String get passwordCrackOverThousandYears => 'взлом дольше 1000 лет';

  @override
  String get passphraseUsePinInstead => 'Ввести PIN-код';

  @override
  String get passphraseUsePassphraseInstead => 'Ввести пароль';

  @override
  String get restoreReplacePassphraseReason =>
      'Введите пароль, чтобы заменить этот кошелёк. Восстановленный кошелёк сохранит тот же пароль.';

  @override
  String get backupPassphraseReason =>
      'Введите пароль, чтобы показать фразу восстановления.';

  @override
  String sendQrPassphraseReason(String amount) {
    return 'Введите пароль, чтобы создать код платежа на $amount.';
  }

  @override
  String get settingsBiometricsPassphraseReason =>
      'Введите пароль, чтобы включить биометрическую разблокировку.';

  @override
  String get settingsDeletePassphraseReason =>
      'Введите пароль, чтобы удалить этот кошелёк.';

  @override
  String sendFilePassphraseReason(String amount) {
    return 'Введите пароль, чтобы создать файл платежа на $amount.';
  }

  @override
  String get passphraseSetTitle => 'Задать пароль';

  @override
  String get deskSetReportFullDetails => 'Приложить все подробности';

  @override
  String get deskSetReportPartFullDetails => 'Все подробности';

  @override
  String get deskSetReportFullDetailsInfo =>
      'Отправляет полный журнал приложения вместо более короткого. Адреса остаются сокращёнными, суммы указываются диапазонами; фразы восстановления, ключи и пароли удаляются. Проверьте предпросмотр перед отправкой.';

  @override
  String get deskOutNoteWaitingRecipient => 'ждёт получателя';

  @override
  String get deskSlotNotPosted => 'Платёж не опубликован';

  @override
  String get txOtherWalletMore => 'Не ваше устройство?';

  @override
  String get finalizeNotPostedHelp => 'Оплата при «Аварийном отключении»';

  @override
  String get deskActSearchHintFull => 'Заметка, контакт, адрес или сумма';

  @override
  String deskSendHintNeedsMethod(String method) {
    return 'Для проверки нужно: $method';
  }

  @override
  String get deskSetAboutVersionLabel => 'Версия';

  @override
  String get deskSetAboutNodeLabel => 'Узел';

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
      other: 'Подтверждено, $confirmationsString подтверждения · блок $block.',
      many: 'Подтверждено, $confirmationsString подтверждений · блок $block.',
      few: 'Подтверждено, $confirmationsString подтверждения · блок $block.',
      one: 'Подтверждено, $confirmationsString подтверждение · блок $block.',
    );
    return '$_temp0';
  }

  @override
  String deskKitNoAnswerSince(String time) {
    return 'Нет ответа с $time';
  }

  @override
  String get deskKitMoreInHelp => 'Подробнее в справке';

  @override
  String txDeviceStatusMadeOn(String device) {
    return 'Создан на устройстве $device.';
  }

  @override
  String txDeviceStatusHeld(String device) {
    return 'Устройство $device выполняет этот платёж. Сумма отложена здесь, пока он не пройдёт.';
  }

  @override
  String get undercoverTitle => 'Только Tor';

  @override
  String get undercoverHelp =>
      'Только Tor, с первого подключения. Каждое соединение идёт через Tor; запуск занимает больше времени.\n\nПока ничего не подключалось. То же, что «Режим соединения › Только Tor»; позже это можно выключить в разделе «Настройки › Сеть и приватность».';

  @override
  String get torWaitTitle => 'Подключение через Tor';

  @override
  String get torWaitLead => 'Первое подключение через Tor может занять минуту.';

  @override
  String get torWaitBusy => 'Строится цепочка…';

  @override
  String get torWaitBlocked =>
      'Если Tor у вас заблокирован, кошелёк не подключится, пока режим «Только Tor» не будет выключен.';

  @override
  String get torWaitOff => 'Выключить «Только Tor»';

  @override
  String get torWaitOffDone =>
      'Режим «Только Tor» выключен. Подключение напрямую.';

  @override
  String get payArriving => 'Поступает';

  @override
  String payConfirming(int count, int target) {
    return 'Подтверждение $count из $target';
  }

  @override
  String payConfirmingOf(int count, int target) {
    return 'Подтверждение $count из $target';
  }

  @override
  String paySigned(String name) {
    return 'Подписано: $name';
  }

  @override
  String payArrivalFrom(String amount, String name) {
    return '$amount от: $name';
  }

  @override
  String get payOpen => 'Открыть';

  @override
  String get payStarted => 'Начат';

  @override
  String get payCopyDetails => 'Копировать сведения';

  @override
  String statusTip(String name, String state) {
    return '$name · $state';
  }

  @override
  String get statusStateBehind => 'Отстаёт';

  @override
  String get statusOpensDetails => 'Показывает подробности';

  @override
  String get statusNotChecked => 'Ещё не проверен';

  @override
  String get statusBoxListening => 'Подключено · ждёт платежей';

  @override
  String get statusBoxNotReachable => 'Недоступен · продолжает попытки';

  @override
  String statusSwitchedNotice(String name) {
    return 'Теперь на сервере $name. Новый адрес готов.';
  }

  @override
  String get statusShowNewAddress => 'Показать новый адрес';

  @override
  String statusPairNotice(String name) {
    return 'Контакт $name запрашивает сопряжение с этим кошельком.';
  }

  @override
  String statusQuietArriving(String amount) {
    return '+$amount поступает';
  }

  @override
  String get payPosted => 'Опубликован';

  @override
  String get deskUndercoverAbout => 'О режиме «Только Tor»';

  @override
  String get deskSendNothingLeaves =>
      'Ничего не уходит, пока вы не нажмёте «Отправить». После этого вернуть нельзя.';

  @override
  String deskPayOnItsWayTo(String name) {
    return 'Идёт к контакту $name';
  }

  @override
  String deskPayArrivingFrom(String name) {
    return 'Поступает от контакта $name';
  }

  @override
  String deskPayStartedAt(String amount, String time) {
    return '$amount EPIC · начат $time';
  }

  @override
  String get deskPayTileConfirming => 'Ещё подтверждается';

  @override
  String get deskPayTileMining => 'Свежие с майнинга';

  @override
  String get deskPayTileAwaiting => 'Ждёт ответа';

  @override
  String get deskPayTileLocked => 'Отложено для отправок';

  @override
  String get deskPayMaturing => 'Свежие с майнинга, пока недоступны';

  @override
  String get deskStatusFailover => 'Автопереключение узла';

  @override
  String get deskStatusOn => 'Вкл.';

  @override
  String get deskStatusHeight => 'Высота';

  @override
  String get deskStatusVersion => 'Версия';

  @override
  String get deskStatusRecheckHint =>
      'Если сумма выглядит неверно, кошелёк заново читает блокчейн.';

  @override
  String get deskLastSessionFroze =>
      'В прошлый раз приложение перестало отвечать. Отправить журнал?';

  @override
  String get deskLastSessionClosed =>
      'В прошлый раз приложение неожиданно закрылось. Отправить журнал?';

  @override
  String get deskLastSessionSend => 'Отправить';

  @override
  String get deskLastSessionNotNow => 'Не сейчас';

  @override
  String get deskLastSessionReportFroze => 'Приложение перестало отвечать.';

  @override
  String get deskLastSessionReportClosed => 'Приложение неожиданно закрылось.';

  @override
  String get deskLastSessionAttached => 'С журналом последнего сеанса.';

  @override
  String get deskNodeEtaCalculating => 'Расчёт оставшегося времени…';

  @override
  String deskNodeEtaLeft(String time) {
    return 'осталось около $time';
  }

  @override
  String get deskNodeEtaMinute => 'минуты';

  @override
  String deskNodeEtaMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String deskNodeEtaHours(int hours) {
    return '$hours ч';
  }

  @override
  String deskNodeEtaHoursMinutes(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String deskNodeSwitchConnecting(String host) {
    return 'Подключение к $host…';
  }

  @override
  String get deskNodeSwitchStarting => 'Запуск локального узла…';

  @override
  String get deskNodeSwitchStopping => 'Остановка локального узла…';

  @override
  String get deskNodeSwitchStoppingWord => 'Остановка';

  @override
  String get deskOnbFailedTitle => 'Не завершено';

  @override
  String deskOnbRestoreBadWords(String positions) {
    return 'Слова $positions не входят в список слов.';
  }

  @override
  String get deskPayOnEpicbox => 'На Epicbox';

  @override
  String get deskRailReceivingInternet => 'Принимает · интернет';

  @override
  String get deskRailReceivingLocal => 'Принимает · локально';

  @override
  String get deskOnbImportFoundLead =>
      'Далее — выбор кошельков для добавления.';

  @override
  String get deskOnbForgotFailedTitle => 'Пароль не изменён';

  @override
  String get deskOnbForgotFailedLead =>
      'Текущий пароль по-прежнему открывает кошелёк.';

  @override
  String get deskSetHelpSupportHead => 'Поддержка';

  @override
  String deskKitPasswordRule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count символа или больше',
      many: '$count символов или больше',
      few: '$count символа или больше',
      one: '$count символ или больше',
    );
    return '$_temp0';
  }

  @override
  String trustLineNotHeard(Object name, Object date) {
    return 'Кошелёк контакта $name не выходил на связь с $date.';
  }

  @override
  String get mailboxNotAnswered => 'Пока без ответа';

  @override
  String get mailboxNotPickedUp => 'Не забран';

  @override
  String mailboxNeverPickedUp(Object name) {
    return 'Кошелёк контакта $name так и не забрал этот платёж.';
  }

  @override
  String get mailboxResendTitle =>
      'Отменить и отправить на публичный адрес Epicbox';

  @override
  String get mailboxResendTitleShort =>
      'Отменить и отправить на публичный адрес';

  @override
  String mailboxResendBody(Object name) {
    return 'Ожидающий платёж отменяется, и та же сумма уходит на публичный адрес Epicbox контакта $name обычным платежом. В разделе «Активность» остаются две строки.';
  }

  @override
  String get mailboxResendAction => 'Отменить и отправить';

  @override
  String get mailboxKeepWaiting => 'Подождать ещё';

  @override
  String get mailboxResent =>
      'Отменено и отправлено на публичный адрес Epicbox.';

  @override
  String get torRelayCaption =>
      'Когда Tor включён, подключение к серверу Epicbox идёт через Tor.';

  @override
  String get inviteLinkUnreadable => 'Эту ссылку нельзя открыть.';

  @override
  String inviteLinkNoHandler(String feature) {
    return 'Функция «$feature» выключена или недоступна в этом кошельке.';
  }

  @override
  String get linkShowMine => 'Показать QR-код';

  @override
  String get linkPasteAnother => 'Вставить другое приглашение';

  @override
  String linkLinkingWith(String name) {
    return 'Связывание с устройством $name…';
  }

  @override
  String linkLinkingSame(String name) {
    return 'Устройство $name показывает те же четыре картинки. Нажимать ничего не нужно.';
  }

  @override
  String linkFailFull(String name) {
    return 'Устройство $name уже связано с другим устройством. Сначала удалите ту связь на устройстве $name.';
  }

  @override
  String get linkFailUpdate =>
      'На другом устройстве более новая версия приложения. Обновите это и попробуйте снова.';

  @override
  String linkFailUpdateOther(String name) {
    return 'На устройстве $name более старая версия приложения. Обновите её и попробуйте снова.';
  }

  @override
  String linkReplaceTitle(String name) {
    return 'Заменить устройство $name?';
  }

  @override
  String linkReplaceBody(String name) {
    return 'Новое устройство просит связать его. Связано может быть только одно, поэтому устройство $name будет удалено.';
  }

  @override
  String get linkReplace => 'Заменить';

  @override
  String linkKeep(String name) {
    return 'Оставить $name';
  }

  @override
  String devicesUpdateOther(String name) {
    return 'Обновите приложение на устройстве $name, чтобы оба устройства по-прежнему показывали все платежи.';
  }

  @override
  String devicesOffline(String name) {
    return 'Включён режим «Только узел» или «Аварийное отключение»: устройство $name не видит платежи этого устройства.';
  }

  @override
  String get devicesAbout => 'О связанном устройстве';

  @override
  String offerLinkThird(String name) {
    return 'На устройстве $name нет записи об этом платеже. Этот кошелёк есть на третьем устройстве. Связать можно только два.';
  }

  @override
  String devicesForwardedInvoice(String name) {
    return 'Устройство $name получило запрос на оплату. Оплатите его там.';
  }

  @override
  String get linkConfirmInvite =>
      'Связать это устройство с тем, что прислало приглашение?';

  @override
  String get pairYourCode => 'Приглашение этого кошелька';

  @override
  String get pairCodeCaption =>
      'Пусть другой кошелёк отсканирует QR-код, или отправьте приглашение.';

  @override
  String pairCodeCaptionFor(String name) {
    return 'Пусть контакт $name отсканирует QR-код, или отправьте приглашение.';
  }

  @override
  String pairSeenAsLine(String name) {
    return 'Отображается как $name';
  }

  @override
  String get pairChange => 'Изменить';

  @override
  String get pairSeenAsField => 'Имя для контактов';

  @override
  String get pairCopyLink => 'Копировать приглашение';

  @override
  String get pairHaveTheirCode => 'Есть приглашение?';

  @override
  String pairHaveNamesCode(String name) {
    return 'Есть приглашение от контакта $name?';
  }

  @override
  String get pairScan => 'Сканировать QR-код';

  @override
  String get pairPasteField => 'Вставьте приглашение';

  @override
  String get pairNotACode => 'Не приглашение к сопряжению.';

  @override
  String get pairWaitingAnswer => 'Ожидание ответа…';

  @override
  String pairAnsweredFinishing(String name) {
    return 'Контакт $name ответил на приглашение. Кошелёк контакта $name ещё не завершил сопряжение.';
  }

  @override
  String get pairFinishCodeTitle => 'Подтверждение';

  @override
  String pairFinishCodeBody(String name) {
    return 'Отправьте это контакту $name. Проверка слов откроется, когда тот кошелёк это прочитает.';
  }

  @override
  String get pairYourAnswerBody =>
      'Отправьте его тем же путём, которым пришло приглашение. Затем вставьте то, что вернётся.';

  @override
  String get pairPasteFinishField => 'Вставьте подтверждение';

  @override
  String pairPairingWith(String name) {
    return 'Сопряжение с контактом $name…';
  }

  @override
  String pairWaitingFor(String name) {
    return 'Ожидание кошелька контакта $name';
  }

  @override
  String get pairAnsweredNotHeard =>
      'Ответ на приглашение отправлен · связи пока нет';

  @override
  String pairNotChecked(String name) {
    return 'Контакт $name ещё не сравнил слова';
  }

  @override
  String get pairIsService => 'Автоматический сервис.';

  @override
  String pairConfirmedToo(String name) {
    return 'Контакт $name тоже подтвердил.';
  }

  @override
  String get pairEndedShort => 'Сопряжение прекращено';

  @override
  String get pairEndedMismatch => 'Вы сообщили, что слова не совпадают.';

  @override
  String pairEndedPeerMismatch(String name) {
    return 'Контакт $name сообщил, что слова не совпадают.';
  }

  @override
  String pairEndedNeverFinished(String name) {
    return 'Кошелёк контакта $name так и не завершил сопряжение.';
  }

  @override
  String get pairEndedRowPeerMismatch => 'Сообщено, что слова не совпадают.';

  @override
  String get pairEndedRowNeverFinished =>
      'Кошелёк так и не завершил сопряжение.';

  @override
  String get pairEndedRowUnpaired => 'Контакт удалил сопряжение.';

  @override
  String pairNoAnswerFrom(String name) {
    return 'Нет ответа от кошелька контакта $name';
  }

  @override
  String get pairAgain => 'Сопрячь снова';

  @override
  String get pairAddressNotConfirmed => 'Адрес не подтверждён сопряжением.';

  @override
  String get pairHeldSend => 'Ждёт получателя';

  @override
  String pairProvesOther(String name) {
    return 'Кошелёк контакта $name подтверждает другой адрес';
  }

  @override
  String get pairUpdateAddress => 'Обновить адрес контакта';

  @override
  String get pairDetach => 'Отвязать';

  @override
  String get pairCheckWords => 'Проверить слова';

  @override
  String pairPairedWith(String name) {
    return 'Сопряжение с контактом $name выполнено.';
  }

  @override
  String get pairEndedNotice =>
      'Сопряжение прекращено. Повторите сопряжение с новым приглашением.';

  @override
  String get pairOtherWalletTitle => 'Этот ответ пришёл из другого кошелька.';

  @override
  String get pairOtherWalletBody => 'Ничего не сохранено.';

  @override
  String get pairKindDiffersTitle => 'Этот ответ не подходит к приглашению.';

  @override
  String get pairKindDiffersBody =>
      'В нём указан другой тип контакта, чем в приглашении. Ничего не сохранено. Выполните сопряжение заново.';

  @override
  String pairInProgressTitle(String name) {
    return 'Сопряжение с контактом $name уже идёт.';
  }

  @override
  String pairCrossedTitle(String name) {
    return 'Кошелёк контакта $name тоже начал сопряжение. Ожидание его ответа.';
  }

  @override
  String get pairEndedBody =>
      'Ничего нового через него не пройдёт. Удалите его или повторите сопряжение с новым приглашением.';

  @override
  String get pairWaitingSendBody => 'Отправьте через Epicbox.';

  @override
  String get pairNotFoundTitle => 'Подходящего сопряжения нет.';

  @override
  String get trustWaiting => 'Ожидание';

  @override
  String get trustEnded => 'Прекращено';

  @override
  String get trustNotAnswering => 'Не отвечает';

  @override
  String get contactNotAnsweringBody =>
      'Счета и платежи могут не дойти до этого контакта.';

  @override
  String get pairCancelPairingTitle => 'Отменить это сопряжение?';

  @override
  String pairCancelPairingBody(String name) {
    return 'Кошелёк контакта $name узнает об этом, если ответит позже. Ничего не сохраняется.';
  }

  @override
  String get pairCancelPairing => 'Отменить сопряжение';

  @override
  String get helpPairRouteTitle => 'Платежи после сопряжения';

  @override
  String helpPairRouteShort(String paired) {
    return 'Сопряжённому контакту можно платить через вариант $paired или на публичный адрес Epicbox.';
  }

  @override
  String helpPairRouteP1(String paired) {
    return 'После сопряжения у контакта в [[Отправить|Send]] два варианта: **$paired** и **Публичный адрес**. Сначала выбран **$paired**, и платёж запечатан: прочитать его может только этот контакт.';
  }

  @override
  String get helpPairRouteP2 =>
      'Платежи по сопряжению идут через почтовые ящики. При сопряжении предлагается сервер; кошелёк принимает его, только если он уже есть в списке серверов, иначе спрашивает. Для сервера такой платёж — зашифрованное сообщение, как любое другое.';

  @override
  String helpPairRouteP3(String paired) {
    return 'Вариант **$paired** использует отдельные ключи, и его адрес не показывается. Прислать вам счёт может только сопряжённый контакт.';
  }

  @override
  String helpPairRouteP4(String paired) {
    return 'Вместо него выбран **Публичный адрес**, если: контакт в последний раз отвечал из другого приложения кошелька; контакт давно не выходил на связь; платёж через вариант **$paired** остался без ответа; или сервер контакта недоступен. Платёж, оставшийся без ответа, показывает **Отменить и отправить на публичный адрес Epicbox**. Кошелёк сначала спросит.';
  }

  @override
  String get helpPairRouteP5 =>
      '**Запечатывать файлы платежей** на странице контакта шифрует файлы, отправляемые этому контакту. Переключатель касается только файлов; адрес он не меняет. У контакта, сопряжённого по приглашению или QR-коду, нет публичного адреса Epicbox, если не добавить его в [[Контакты|Contacts]].';

  @override
  String get helpPairTwoWaysTitle => 'Два способа сопряжения';

  @override
  String get helpPairTwoWaysShort => 'Запрос контакту или приглашение.';

  @override
  String get helpPairTwoWaysP1 =>
      '**Сопряжение с контактом.** У контакта, которому вы платили или который платил вам через Epicbox, «Сопрячь» отправляет запрос на этот адрес. Кошелёк контакта покажет запрос, когда будет открыт; для ответа хватит одного нажатия. Оба кошелька получают статус «Проверено» без сравнения проверочных слов: запрос и ответ подтверждают адрес, который уже есть в «Контактах» другого кошелька.';

  @override
  String get helpPairTwoWaysP2 =>
      '**Сопряжение по приглашению.** «Контакты › Сопрячь» показывает приглашение этого кошелька, действующее 7 дней. Другой кошелёк сканирует его или открывает ссылку; оба кошелька завершают сопряжение через почтовый ящик и затем сравнивают четыре проверочных слова. Если на одной из сторон включён режим «Только узел», ответ и подтверждение передаются вручную на том же экране: «Поделиться» и «Вставить».';

  @override
  String get helpPairTwoWaysP3 =>
      'Запрос уходит только кошельку, который показал, что работает на BT Wallet: отмеченный платёж между двумя адресами за последние 30 дней. Для всех остальных «Сопрячь» показывает приглашение этого кошелька.';

  @override
  String get helpPairWhyTitle2 => 'Зачем проверять слова';

  @override
  String get helpPairWhyShort2 => 'Сравните их лично, голосом или по видео.';

  @override
  String get helpPairWhyP1b =>
      'После сопряжения по приглашению оба кошелька показывают одни и те же четыре картинки с названиями. Сравните их лично, голосом или по видеосвязи, но не в том чате, через который пришло приглашение: кто мог подменить приглашение, мог подменить и этот чат.';

  @override
  String get helpPairWhyP2b =>
      '**Совпадают** отмечает контакт как «Проверено»; другой кошелёк узнаёт об этом и показывает «тоже подтвердил». **Не совпадают** прекращает сопряжение с обеих сторон, и ничто из отправленного через него не будет завершено. Выбор по ошибке тоже его прекращает: повторите сопряжение с новым приглашением.';

  @override
  String get helpPairWhyP3b =>
      '«Проверено» означает, что контакт — это кошелёк за адресом в «Контактах». После запроса между двумя контактами этот статус ставится без проверочных слов, потому что запрос и ответ подтвердили этот адрес.';

  @override
  String get helpPairWhyP4b =>
      '«Подтверждённый» означает, что за последние 30 дней между двумя адресами Epicbox прошёл платёж, отмеченный обоими кошельками. Контакт, которому с тех пор ответило другое приложение кошелька, не считается подтверждённым до следующего отмеченного платежа.';

  @override
  String get pairStandingFootnote =>
      'Действует 7 дней. Новое приглашение появится, когда это будет использовано.';

  @override
  String get storeEncrypting => 'Шифрование данных кошелька…';

  @override
  String get storeRecordsPlain =>
      'Данные кошелька пока остаются незашифрованными. Следующая попытка — при следующем запуске.';

  @override
  String get errorStoreWrongKey =>
      'Данные этого кошелька не удалось открыть этой фразой. Ничего не изменено.';

  @override
  String get contactsClosedTitle => 'Адресная книга закрыта';

  @override
  String get contactsClosedText =>
      'Она откроется, когда будет разблокирован кошелёк, который её использует.';

  @override
  String get pairSeenAsHint => 'Необязательно';

  @override
  String devicesNameWithCode(String name, String code) {
    return '$name $code';
  }

  @override
  String get deskSetDlgRemoveUnlockHintSecurity =>
      'Чтобы удалить и его файлы, разблокируйте этот кошелёк и выберите «Удалить кошелёк» в разделе «Настройки › Кошелёк».';

  @override
  String get deskRecvHttpTorHintNet =>
      'Чтобы получить адрес Tor, включите «Ссылка · Tor» в разделе «Настройки › Транзакции».';

  @override
  String get deskRecvTorIntroNet =>
      'Напрямую из другого кошелька через Tor, пока этот открыт. «Ссылка · Tor» настраивается в разделе «Настройки › Транзакции».';

  @override
  String get deskRailOpenNetworkPrivacy => 'Открыть «Сеть и приватность»';

  @override
  String get deskSetSearchHint => 'Поиск по настройкам';

  @override
  String get deskSetSearchKeyHint => 'Ctrl K';

  @override
  String get deskSetSearchClear => 'Очистить поиск';

  @override
  String deskSetSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count результата',
      many: '$count результатов',
      few: '$count результата',
      one: '$count результат',
    );
    return '$_temp0';
  }

  @override
  String deskSetSearchFor(String query) {
    return 'по запросу «$query»';
  }

  @override
  String get deskSetSearchKeysMove => 'выбор';

  @override
  String get deskSetSearchKeysGo => 'к настройке';

  @override
  String get deskSetSearchKeysClear => 'очистить';

  @override
  String deskSetSearchMatches(String word) {
    return 'Совпадает с «$word»';
  }

  @override
  String get deskSetSearchHelpTopics => 'Темы справки';

  @override
  String get deskSetSearchHidden => 'Скрыто здесь';

  @override
  String get deskSetSearchHiddenLine =>
      'Их показывает другой вид или переключатель в разделе «Дополнительно»';

  @override
  String get deskSetSearchTurnOn => 'Включить';

  @override
  String get deskSetSearchOpen => 'Открыть';

  @override
  String get deskSetSearchRead => 'Читать';

  @override
  String deskSetSearchNone(String query) {
    return 'Нет настроек по запросу «$query».';
  }

  @override
  String get deskSetSearchTry => 'Попробуйте';

  @override
  String get deskSetSearchTryWords =>
      'пароль,tor,сид,резервная,комиссия,узел,блокировка';

  @override
  String get deskSetSearchNoResults => 'Нет результатов';

  @override
  String get deskSetSearchResults => 'Результаты поиска';

  @override
  String deskSetSearchFeatGate(String feature) {
    return 'Дополнительно › $feature';
  }

  @override
  String deskSetSearchGateJoin(String first, String last) {
    return '$first и $last';
  }

  @override
  String deskSetSearchMore(int count, String gates) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count параметра · показывает $gates',
      many: 'Ещё $count параметров · показывает $gates',
      few: 'Ещё $count параметра · показывает $gates',
      one: 'Ещё $count параметр · показывает $gates',
    );
    return '$_temp0';
  }

  @override
  String deskSetSearchLess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Скрыть $count дополнительного параметра',
      many: 'Скрыть $count дополнительных параметров',
      few: 'Скрыть $count дополнительных параметра',
      one: 'Скрыть $count дополнительный параметр',
    );
    return '$_temp0';
  }

  @override
  String deskSetSearchFeatApplied(String feature) {
    return 'Дополнительно › $feature: вкл.';
  }

  @override
  String deskSetSearchFallbackFeat(String page, String feature) {
    return 'Страница «$page» появляется, если включено «Дополнительно › $feature».';
  }

  @override
  String get deskSetSecWallet => 'Кошелёк';

  @override
  String get deskSetSecDevices => 'Связанные устройства';

  @override
  String get deskSetSecWallets => 'Кошельки';

  @override
  String get deskSetSecFiles => 'Файлы и журналы';

  @override
  String get deskSetNavApp => 'Приложение';

  @override
  String get deskSetNavComputer => 'Этот компьютер';

  @override
  String get deskSetGrpBackup => 'Резервная копия';

  @override
  String get deskSetGrpBalance => 'Баланс';

  @override
  String get deskSetGrpRemove => 'Удаление';

  @override
  String get deskSetGrpMethods => 'Способы';

  @override
  String get deskSetGrpSending => 'Отправка';

  @override
  String get deskSetGrpReceiving => 'Получение';

  @override
  String get deskSetGrpThisDevice => 'Это устройство';

  @override
  String get deskSetGrpLinkedDevice => 'Связанное устройство';

  @override
  String get deskSetGrpSync => 'Обмен';

  @override
  String get deskSetGrpConnection => 'Подключение';

  @override
  String get deskSetGrpLocalNode => 'Узел на этом компьютере';

  @override
  String get deskSetGrpConnections => 'Подключения';

  @override
  String get deskSetGrpServerStatus => 'Состояние серверов';

  @override
  String get deskSetGrpShowsMore => 'Показывает больше';

  @override
  String get deskSetGrpOnComputer => 'На этом компьютере';

  @override
  String get deskSetGrpAddWallet => 'Добавить кошелёк';

  @override
  String get deskSetGrpFolders => 'Папки';

  @override
  String get deskSetGrpLogs => 'Журналы';

  @override
  String get deskSetGrpSupport => 'Поддержка';

  @override
  String get deskSetGrpStartAgain => 'Начать заново';

  @override
  String get deskSetGrpLinks => 'Ссылки';

  @override
  String get deskSetRowNameHint => 'Видно только в этом приложении.';

  @override
  String get deskSetSynName => 'переименовать, имя кошелька, метка, название';

  @override
  String get deskSetRowExportDataHint =>
      'История, контакты, счета и настройки в одном зашифрованном файле.';

  @override
  String get deskSetRowExportDataInfo =>
      'Открыть файл может только кошелёк с этой фразой восстановления. Сами монеты восстанавливаются по фразе восстановления.';

  @override
  String get deskSetSynExportData =>
      'резервная копия, бэкап, сохранить, история, контакты, файл';

  @override
  String get deskSetRowImportDataHint =>
      'Возвращает историю, контакты, счета и настройки из экспорта.';

  @override
  String get deskSetSynImportData =>
      'восстановить, резервная копия, бэкап, история, загрузить';

  @override
  String get deskSetRowExportCsvHint =>
      'Простая таблица для табличных редакторов. Без шифрования.';

  @override
  String get deskSetSynExportCsv =>
      'csv, excel, таблица, налог, история, отчёт';

  @override
  String get deskSetRowRecheckGoHint =>
      'Заново читает блокчейн в поисках монет этого кошелька.';

  @override
  String get deskSetSynRecheckGo =>
      'пересканировать, скан, неверный баланс, пропали, ресинхронизация, обновить, исправить';

  @override
  String get deskSetRowDeleteWalletHint =>
      'Удаляет его ключи и базу данных с этого компьютера.';

  @override
  String get deskSetSynDeleteWallet => 'удалить, стереть, очистить';

  @override
  String get deskSetSynRecheckFrom => 'начало, дата, высота, блок';

  @override
  String get deskSetRowRecheckDropHint =>
      'Также отменяет неподтверждённые платежи. Платёж в пути может после этого не пройти.';

  @override
  String get deskSetSynRecheckDrop =>
      'неподтверждённые, завис, застрял, отменить, разблокировать';

  @override
  String get deskSetRowPhraseGoHint =>
      '24 слова, которые восстанавливают этот кошелёк.';

  @override
  String get deskSetSynPhraseGo =>
      'сид, seed, мнемоника, слова, резервная копия, секрет, восстановить, 24 слова, приватный ключ';

  @override
  String get deskSetRowPasswordHint => 'Разблокирует этот кошелёк.';

  @override
  String get deskSetSynPassword =>
      'пароль, сменить пароль, разблокировать, пин';

  @override
  String get deskSetRowRememberedHint =>
      'Открывается при запуске без пароля. При отправке он всё равно нужен.';

  @override
  String get deskSetSynRemembered =>
      'запомнить, пароль, разблокировать, автоматическая разблокировка, забыть';

  @override
  String get deskSetRowAutolockHint =>
      'Блокирует, когда нет нажатий клавиш и движения мыши. Все кошельки.';

  @override
  String get deskSetSynAutolock =>
      'блокировка, тайм-аут, бездействие, неактивность, блокировка экрана';

  @override
  String get deskSetRowEpicboxHint =>
      'Платежи со старыми адресами Epicbox, через сервер Epicbox.';

  @override
  String get deskSetSynEpicbox =>
      'релей, сервер, адрес, получить, отправить, способ';

  @override
  String get deskSetSynEpicboxRecv => 'прослушивание, входящие, получение';

  @override
  String get deskSetRowEpicboxServerHint => 'Часть адреса этого кошелька.';

  @override
  String get deskSetSynEpicboxServer => 'релей, сервер, хост, адрес';

  @override
  String get deskSetSynEpicboxStart => 'автозапуск, при запуске';

  @override
  String get deskSetRowHttpHint =>
      'Кошелёк к кошельку по веб-адресу, пока оба открыты. Все кошельки.';

  @override
  String get deskSetSynHttp => 'http, ip, порт, напрямую, слушатель, способ';

  @override
  String get deskSetSynHttpReach =>
      'интернет, роутер, проброс порта, публичный';

  @override
  String get deskSetSynHttpPort => 'порт, tcp';

  @override
  String get deskSetRowTorPayHint =>
      'Кошелёк к кошельку по адресу Tor этого кошелька, пока оба открыты. Все кошельки.';

  @override
  String get deskSetRowTorPayInfo =>
      'Tor работает только для отправки и получения платежей по адресу Tor. Узел, цены и обновления следуют настройке в разделе «Сеть и приватность».';

  @override
  String get deskSetSynTorPay =>
      'tor, onion, скрытый сервис, приватность, способ';

  @override
  String get deskSetRowFileHint =>
      'Передачей файла платежа. Сеть не нужна. Все кошельки.';

  @override
  String get deskSetSynFile =>
      'файл, офлайн, slate, слейт, файл платежа, файл транзакции, usb, способ, вручную';

  @override
  String get deskSetRowDefaultMethodHint =>
      'Какой способ выбран при открытии «Отправить». Все кошельки.';

  @override
  String get deskSetSynDefaultMethod => 'отправить, способ, по умолчанию';

  @override
  String get deskSetRowStrategy => 'Какие выходы тратит платёж';

  @override
  String get deskSetRowStrategyHint =>
      '«Наименьшие» покрывают сумму; «Все» тратит каждый выход.';

  @override
  String get deskSetRowStrategyInfo =>
      'Чем больше потрачено выходов, тем выше комиссия.';

  @override
  String get deskSetSynStrategy =>
      'комиссия, комиссии, стратегия, выбор монет, входы, utxo, выходы';

  @override
  String get deskSetRowSplitChangeHint =>
      'Сдача возвращается несколькими выходами (до 4), когда их осталось мало.';

  @override
  String get deskSetRowSplitChangeInfo =>
      'Только если после платежа осталось бы меньше 3 доступных выходов, а сдача не меньше 1 EPIC. Каждый дополнительный выход стоит 0,004 EPIC.';

  @override
  String get deskSetSynSplitChange =>
      'комиссия, сдача, выходы, utxo, разделить';

  @override
  String get deskSetRowConfirmationsHint =>
      'Сколько блоков полученный платёж ждёт, прежде чем его можно потратить.';

  @override
  String get deskSetSynConfirmations =>
      'подтверждения, блоки, доступно, заблокировано, в ожидании, ждать';

  @override
  String get deskSetRowPairShopHint =>
      'Сопряжённый контакт, которому вы разрешите, может присылать этому кошельку счета.';

  @override
  String get deskSetSynPairShop =>
      'сопряжение, сопрячь, счёт, магазин, биржа, продавец';

  @override
  String get deskSetRowTimeToPayHint => 'Сколько времени счёт можно оплатить.';

  @override
  String get deskSetSynTimeToPay => 'счёт, срок, истекает, дедлайн';

  @override
  String get deskSetSynDeviceName => 'имя устройства, переименовать';

  @override
  String get deskSetRowLinkDeviceHint =>
      'Пользуйтесь этим кошельком на двух устройствах. Платите с любого; оба показывают все платежи.';

  @override
  String get deskSetRowLinkDeviceInfo =>
      'На обоих устройствах нужен один и тот же кошелёк, настроенный по той же фразе восстановления. Связать можно одно другое устройство.';

  @override
  String get deskSetSynLinkDevice =>
      'связать устройство, телефон, второе устройство, синхронизация, мобильный, несколько устройств';

  @override
  String get deskSetRowPauseSyncHint =>
      'Новые платежи пока не появляются на другом устройстве.';

  @override
  String get deskSetSynPauseSync => 'синхронизация, пауза, связанные, обмен';

  @override
  String get deskSetSynTheme =>
      'тёмная тема, светлая тема, цвет, ночь, dark mode';

  @override
  String get deskSetSynLanguage => 'язык, перевод, русский, english, polski';

  @override
  String get deskSetRowScaleHint =>
      'Текст и элементы управления, крупнее или мельче.';

  @override
  String get deskSetSynScale =>
      'масштаб, зум, размер, размер шрифта, крупнее, мельче, dpi';

  @override
  String get deskSetRowHideAmountsHint => 'Точки вместо балансов и сумм.';

  @override
  String get deskSetSynHideAmounts =>
      'приватность, скрыть баланс, маска, демонстрация экрана, стрим';

  @override
  String get deskSetRowNodeServerHint =>
      'Читает блокчейн и отправляет транзакции этого кошелька.';

  @override
  String get deskSetSynNodeServer => 'узел, нода, сервер, хост, rpc, api, url';

  @override
  String get deskSetRowFailover => 'Автопереключение узла';

  @override
  String get deskSetRowFailoverHint =>
      'Когда узел перестаёт отвечать, взять следующий рабочий.';

  @override
  String get deskSetSynFailover =>
      'автопереключение, резервный, автоматически, failover';

  @override
  String get deskSetRowMyNodeHint =>
      'Спрашивает сам узел о его состоянии и даёт доступ владельца.';

  @override
  String get deskSetSynMyNode =>
      'свой узел, мой узел, своя нода, владелец, api secret';

  @override
  String get deskSetRowLocalNode => 'Узел на этом компьютере';

  @override
  String get deskSetRowLocalNodeHint =>
      'Запускает здесь собственный узел. Несколько гигабайт на диске.';

  @override
  String get deskSetSynLocalNode =>
      'локальный узел, встроенный узел, полный узел, запустить узел, синхронизация блокчейна';

  @override
  String get deskSetRowLocalStartHint =>
      'Узел синхронизируется, пока приложение открыто.';

  @override
  String get deskSetSynLocalStart => 'автозапуск, локальный узел';

  @override
  String get deskSetRowNetMode => 'Режим соединения';

  @override
  String get deskSetSynNetMode =>
      'только tor, undercover, офлайн, kill switch, только узел, vpn, ip, приватность, авиарежим';

  @override
  String get deskSetRowStatusSiteHint =>
      'Показывает, какие узлы и серверы Epicbox в сети.';

  @override
  String get deskSetSynStatusSite =>
      'статус, состояние, доступность, мониторинг';

  @override
  String get deskSetRowAdvOutputsHint =>
      'Страница «Выходы»: монеты, из которых состоит баланс.';

  @override
  String get deskSetSynAdvOutputs =>
      'utxo, монеты, выходы, разделить, объединить';

  @override
  String get deskSetRowAdvTechHint =>
      'Ядро, ID слейта и коммитменты у каждой транзакции.';

  @override
  String get deskSetSynAdvTech =>
      'ядро, слейт, kernel, slate, коммитмент, id транзакции, сведения';

  @override
  String get deskSetRowAdvSendoptsHint =>
      'Выбор выходов и сдачи при отправке и в разделе «Транзакции».';

  @override
  String get deskSetSynAdvSendopts => 'комиссия, контроль монет, выходы, сдача';

  @override
  String get deskSetRowAdvServersHint =>
      'Хосты, задержка, версия и высота в списках серверов.';

  @override
  String get deskSetSynAdvServers => 'задержка, пинг, высота, версия, хост';

  @override
  String get deskSetRowAdvHeightHint =>
      '«Откуда начать» и «Удалить неподтверждённые» при сверке баланса.';

  @override
  String get deskSetSynAdvHeight => 'сверка, пересканировать, высота, блок';

  @override
  String get deskSetRowAdvLocalHint =>
      'Запуск узла на этом компьютере, в разделе «Узел».';

  @override
  String get deskSetSynAdvLocal => 'полный узел, локальный узел';

  @override
  String get deskSetRowAdvLogsHint =>
      'Уровень и файлы журнала в разделе «Файлы и журналы».';

  @override
  String get deskSetSynAdvLogs => 'журнал, лог, отладка, диагностика';

  @override
  String get deskSetRowWalletRows => 'Список кошельков';

  @override
  String get deskSetRowWalletRowsHint =>
      'Кошельки на этом компьютере; любой можно открыть или убрать.';

  @override
  String get deskSetSynWalletRows =>
      'кошельки, сменить кошелёк, другой кошелёк, список';

  @override
  String get deskSetRowCreateWalletHint =>
      'Новый кошелёк с новой фразой восстановления.';

  @override
  String get deskSetSynCreateWallet => 'новый кошелёк, добавить кошелёк';

  @override
  String get deskSetRowImportWalletsHint =>
      'Из старого Epic Wallet или из папки.';

  @override
  String get deskSetSynImportWallets =>
      'миграция, старый кошелёк, electron, gui-кошелёк, папка';

  @override
  String get deskSetRowRestoreWalletHint =>
      'По фразе восстановления из 24 слов.';

  @override
  String get deskSetSynRestoreWallet => 'сид, seed, восстановить, мнемоника';

  @override
  String get deskSetRowWalletFolderHint =>
      'Ключи и база данных этого кошелька.';

  @override
  String get deskSetSynWalletFolder =>
      'папка данных, каталог, путь, файлы, расположение';

  @override
  String get deskSetRowAppFilesHint => 'settings.toml и журнал.';

  @override
  String get deskSetSynAppFiles =>
      'файл настроек, settings.toml, конфиг, toml, каталог';

  @override
  String get deskSetRowLogLevelHint =>
      '«Подробный» хранит больше строк; в отчётах нет адресов.';

  @override
  String get deskSetSynLogLevel => 'журнал, лог, отладка, подробно';

  @override
  String get deskSetRowLogFilesHint =>
      'Очистить файлы журнала или открыть папку.';

  @override
  String get deskSetSynLogFiles =>
      'журнал, лог, очистить журналы, удалить журналы';

  @override
  String get deskSetRowReportHint =>
      'Опишите, что пошло не так; можно приложить очищенный журнал приложения.';

  @override
  String get deskSetSynReport =>
      'ошибка, баг, проблема, поддержка, сбой, отчёт об ошибке';

  @override
  String get deskSetSynTour => 'тур, обучение, введение, знакомство';

  @override
  String get deskSetRowSetup => 'Повторить настройку';

  @override
  String get deskSetRowSetupHint => 'Узел и получение, шаг за шагом.';

  @override
  String get deskSetSynSetup => 'настройка, мастер, помощник, перенастроить';

  @override
  String get deskSetRowUpdatesHint => 'Проверяет, есть ли новая версия.';

  @override
  String get deskSetSynUpdates => 'обновление, новая версия, скачать, релиз';

  @override
  String get deskSetRowWebsite => 'Сайт';

  @override
  String get deskSetSynWebsite => 'сайт, веб, интернет, epic cash';

  @override
  String get deskSetSynSource =>
      'github, код, исходный код, open source, репозиторий';

  @override
  String get deskSetSynPrivacyPolicy => 'приватность, политика, gdpr, данные';

  @override
  String get deskSetAcctBackup => 'Резервная копия';

  @override
  String get deskSetAcctBalance => 'Баланс';

  @override
  String get deskSetAcctRemove => 'Удаление';

  @override
  String get deskSetFrameBack => 'Кошелёк';

  @override
  String get deskSetFrameBackTip => 'Назад к кошельку (Esc)';

  @override
  String deskSetFrameBackTo(String page) {
    return 'Назад: $page';
  }

  @override
  String get deskSetFrameEscKey => 'Esc';

  @override
  String get deskSetFrameEscHint => 'назад к кошельку';

  @override
  String get deskSetFrameExperiment => 'Эксперимент';

  @override
  String get deskSetHelpReportButton => 'Сообщить…';

  @override
  String get deskSetHelpSetupAgain => 'Повторить настройку';

  @override
  String get deskSetHelpSetupHint => 'Узел и получение, шаг за шагом.';

  @override
  String get deskSetHelpStartAgain => 'Начать заново';

  @override
  String get deskSetHelpTourStart => 'Начать тур';

  @override
  String get deskSetFilesFolders => 'Папки';

  @override
  String get deskSetNodeConnection => 'Подключение';

  @override
  String get deskSetNodeFailover => 'Автопереключение узла';

  @override
  String get deskSetNodeStatus => 'Состояние';

  @override
  String get deskSetPrivTorAll => 'Tor для всех соединений';

  @override
  String get deskSetPrivServerStatus => 'Состояние серверов';

  @override
  String get deskSetPrivMode => 'Режим соединения';

  @override
  String get deskSetTxSending => 'Отправка';

  @override
  String get deskSetTxTorPayHint =>
      'Tor работает только для отправки и получения платежей по адресу Tor. Узел, цены и обновления следуют настройке в разделе «Сеть и приватность». Все кошельки.';

  @override
  String get deskSetWalletsOnComputer => 'На этом компьютере';

  @override
  String get deskSetSearchKeyEnter => 'Enter';

  @override
  String get deskSetSearchKeyEsc => 'Esc';

  @override
  String get deskTorPayOff => 'Выкл.';

  @override
  String get deskTorPayStarting => 'Запуск Tor · только для платежей';

  @override
  String get deskTorPayReady => 'Принимает';

  @override
  String deskTorPayBlockedNodeOnly(String mode) {
    return 'Выкл. в режиме «$mode»: подключается только узел.';
  }

  @override
  String deskTorPayBlockedKill(String mode) {
    return 'Выкл. в режиме «$mode»: ничего не подключается.';
  }

  @override
  String get deskTorPayFailed => 'Tor не подключился.';

  @override
  String deskTorPayFailedWhy(String problem) {
    return 'Tor не подключился: $problem.';
  }

  @override
  String get deskTorPayRestOn =>
      'Tor для всех соединений: вкл. («Сеть и приватность»).';

  @override
  String get deskTorPayRestOff =>
      'Tor для всех соединений: выкл. («Сеть и приватность»).';

  @override
  String get deskRailTorForPayments => 'Для платежей';

  @override
  String get deskBarKeySearch => 'Поле на главной; в настройках — поиск';

  @override
  String get deskBarKeySearchHere => 'Поиск, когда открыты «Настройки»';

  @override
  String get deskHttpLocalTitle => 'Локальная сеть';

  @override
  String get deskHttpLocalSwitch => 'Получать в локальной сети';

  @override
  String get deskHttpPublicTitle => 'Интернет';

  @override
  String deskHttpPublicNote(String port) {
    return 'Для кошельков в интернете. Роутер должен перенаправлять порт $port на этот компьютер.';
  }

  @override
  String deskKitMethodHttpNotReachable(String port) {
    return 'только в локальной сети. Чтобы получать платежи из интернета, роутер должен перенаправлять порт $port на этот компьютер.';
  }

  @override
  String get sendRouteLinkHttps => 'Ссылка · HTTPS';

  @override
  String get sendRouteThisPhone => 'Это устройство';

  @override
  String get sendRouteThisComputer => 'Этот компьютер';

  @override
  String get sendRouteYourNetwork => 'Локальная сеть';

  @override
  String get sendRouteOverTor => 'Через Tor';

  @override
  String get sendRouteTorStarts => 'Tor запустится при отправке.';

  @override
  String get sendRouteChange => 'Изменить';

  @override
  String sendRouteAddressesOf(String name) {
    return 'Адреса контакта $name';
  }

  @override
  String sendRouteSemantics(String method, String host) {
    return 'Отправка способом «$method» на $host';
  }

  @override
  String get sendHeldKillSwitch =>
      'Включено «Аварийное отключение». Ничего не подключается.';

  @override
  String get sendHeldNodeOnly =>
      'Включён режим «Только узел». Подключается только узел.';

  @override
  String get sendHeldTorOnly =>
      'Включён режим «Только Tor». Обычный http:// не может идти через Tor.';

  @override
  String get sendHeldTorOn =>
      'Tor включён. Обычный http:// не может идти через Tor.';

  @override
  String get sendHeldFixKillSwitch => 'Выключить «Аварийное отключение»';

  @override
  String get sendHeldFixNodeOnly => 'Выключить «Только узел»';

  @override
  String get sendHeldFixTorOnly => 'Выключить «Только Tor»';

  @override
  String get sendHeldByKillSwitch =>
      'Выключено, пока включено «Аварийное отключение»';

  @override
  String get sendHeldByNodeOnly =>
      'Выключено, пока включён режим «Только узел»';

  @override
  String get sendHeldByTorOnly => 'Выключено, пока включён режим «Только Tor»';

  @override
  String get sendHeldWhileTorOn => 'Выключено, пока включён Tor';

  @override
  String get sendHeldModeNormal => 'Режим соединения: «Все подключения».';

  @override
  String get sendHeldTorIsOff => 'Tor выключен.';

  @override
  String get sendNoAddress => 'Нет адреса?';

  @override
  String get sendWithoutConnection => 'Без подключения:';

  @override
  String get sendPayInPerson => 'Оплатить лично';

  @override
  String get sendPayByFile => 'Оплатить файлом';

  @override
  String get sendIsSlateText => 'Это текст платежа, а не адрес.';

  @override
  String get sendOpenSlateText => 'Открыть';

  @override
  String get sendSendsTo => 'Отправка на';

  @override
  String get sendProblemNotAddress =>
      'Это не адрес, и нет контакта с таким именем.';

  @override
  String get sendProblemOtherScheme =>
      'Этот кошелёк не может платить на такой адрес.';

  @override
  String get sendProblemIncomplete => 'Этот адрес выглядит неполным.';

  @override
  String get sendProblemOnion =>
      'Это неполный адрес Tor. Скопируйте его у получателя ещё раз.';

  @override
  String get sendProblemPort => 'Порт должен быть от 1 до 65535.';

  @override
  String get sendProblemCredentials =>
      'Нельзя заплатить на адрес, в котором есть имя пользователя.';

  @override
  String get sendProblemCharacters =>
      'В этом адресе есть символы, которых не может быть в адресе.';

  @override
  String get sendProblemTooLong => 'Этот адрес слишком длинный.';

  @override
  String get sendProblemOwn => 'Это собственный адрес этого кошелька.';

  @override
  String get sendReachChecking => 'Проверка…';

  @override
  String sendReachNone(String host) {
    return 'Кошелёк не отвечает: $host.';
  }

  @override
  String sendReachNotWallet(String host) {
    return 'Ответ получен, но не от кошелька Epic: $host.';
  }

  @override
  String get sendReachTheirOnion => 'адрес Tor получателя';

  @override
  String get sendReachOpenFirst =>
      'Кошелёк получателя должен быть открыт, чтобы принять платёж.';

  @override
  String get sendReachCheckAddress => 'Уточните адрес у получателя.';

  @override
  String get sendReachTryAgain => 'Повторить';

  @override
  String get sendFactVia => 'Через';

  @override
  String get sendFactHost => 'Хост';

  @override
  String get sendFactConnection => 'Подключение';

  @override
  String get sendFactNotEncrypted => 'Без шифрования · http://';

  @override
  String get sendFactTor => 'Tor';

  @override
  String get sendFactTorStarts => 'Запустится при отправке';

  @override
  String get sendFactOffline => 'Кошелёк получателя может быть не в сети.';

  @override
  String get sendFactOnline => 'Кошелёк получателя должен быть открыт.';

  @override
  String get deskTfOpenTitle => 'Открыть файлы платежей';

  @override
  String get deskTfOpenText =>
      'Выберите один файл или несколько. Кошелёк прочитает каждый и подпишет, завершит или опубликует его.';

  @override
  String get deskTfPickTitle => 'Файлы платежей';

  @override
  String get deskTfResults => 'Открытые файлы';

  @override
  String get deskTfWorking => 'Обработка…';

  @override
  String deskTfSigned(String path) {
    return 'Подписано. Файл ответа сохранён: $path';
  }

  @override
  String get deskTfAlreadyPosted => 'Уже опубликовано';

  @override
  String deskTfInvoice(String amount) {
    return 'Счёт на $amount. Проверьте его, чтобы оплатить.';
  }

  @override
  String get deskTfReview => 'Проверить';

  @override
  String get deskTfCreate => 'Создать файл платежа';

  @override
  String get deskTfDropHint => 'Или перетащите файлы сюда.';

  @override
  String get deskSaToAddress => 'Отправить на адрес';

  @override
  String deskSaToContactSem(String name) {
    return 'Кому: $name';
  }

  @override
  String get netModesTitle => 'Режимы соединения';

  @override
  String get netModesAbout => 'О режимах соединения';

  @override
  String get netModesGroup => 'Режим соединения';

  @override
  String get netModesTag => '[NET]';

  @override
  String get netModesTopology => 'Топология';

  @override
  String get netModesDevice => 'Устройство';

  @override
  String get netModesDeviceSub => 'этот кошелёк';

  @override
  String get netModesTorSub => 'встроен';

  @override
  String get netModesEpicboxSub => 'сервер';

  @override
  String get netModesNode => 'Узел';

  @override
  String get netModesNodeSub => 'используемый узел';

  @override
  String get netModesNetwork => 'Сеть';

  @override
  String get netModesNetworkSub => 'пиры';

  @override
  String get netModesPostElsewhere => 'С другого устройства';

  @override
  String get netModesLeaves => 'Покидает устройство';

  @override
  String get netModesDirect => 'Напрямую';

  @override
  String get netModesViaTor => 'Через Tor';

  @override
  String get netModesOptional => 'По выбору';

  @override
  String get netModesAllTraffic => 'Весь трафик';

  @override
  String get netModesOff => 'Выкл.';

  @override
  String get netModesYes => 'Да';

  @override
  String get netModesNo => 'Нет';

  @override
  String get netModesDescStandard =>
      'Подключается напрямую к узлу, почтовым ящикам, Epicbox и сервисам, которыми вы пользуетесь. Если Tor включён, платежи идут через Tor.';

  @override
  String get netModesDescNodeOnly =>
      'Подключается только используемый узел, через Tor, если Tor включён. Почтовые ящики, Epicbox, «Ссылка», связанные устройства, проверка курса и обновлений выключены.';

  @override
  String get netModesDescNodeOnlyNoTor =>
      'Подключается только используемый узел. Почтовые ящики, Epicbox, «Ссылка», связанные устройства, проверка курса и обновлений выключены.';

  @override
  String get netModesDescKillSwitch =>
      'Ничего не подключается, даже узел. Платежи создаются и завершаются офлайн, а затем публикуются с устройства, которое в сети.';

  @override
  String netModesLiveLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count активного соединения',
      many: '$count активных соединений',
      few: '$count активных соединения',
      one: '$count активное соединение',
    );
    return '$_temp0';
  }

  @override
  String netModesDiagramLabel(String mode, String description) {
    return 'Топология сети, режим «$mode»: $description';
  }

  @override
  String get netModesModeTag => '[Режим]';

  @override
  String get deskOldAppTitle => 'Найдено старое приложение';

  @override
  String deskOldAppBody(String app, String folder) {
    return 'Приложение $app всё ещё в папке $folder.';
  }

  @override
  String get deskOldAppTrash => 'Переместить в Корзину';

  @override
  String get deskOldAppKeep => 'Оставить';

  @override
  String deskOldAppTrashed(String app) {
    return 'Приложение $app перемещено в Корзину';
  }

  @override
  String deskOldAppNotTrashed(String app) {
    return 'Не удалось переместить приложение $app в Корзину';
  }

  @override
  String deskOvInflightMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count платежа в пути',
      many: 'Ещё $count платежей в пути',
      few: 'Ещё $count платежа в пути',
      one: 'Ещё $count платёж в пути',
    );
    return '$_temp0';
  }

  @override
  String get deskOvInflightView => 'Показать';

  @override
  String get deskNoTorSetSynNetMode =>
      'офлайн, kill switch, только узел, vpn, ip, приватность, авиарежим';

  @override
  String get deskNoTorSetSearchTryWords =>
      'пароль,приватность,сид,резервная,комиссия,узел,блокировка';

  @override
  String get deskKitReachDismiss => 'Скрыть';

  @override
  String deskErrKeyMissing(String name) {
    return 'Файлы кошелька $name на этом компьютере, но ключа, который их открывает, нет в защищённом хранилище (на Mac — в связке ключей). Введите фразу восстановления кошелька, чтобы открыть его снова; история сохранится.';
  }

  @override
  String get deskOnbUnlockUsePhrase => 'Ввести фразу восстановления';

  @override
  String get pairSeenAsNone => 'Имя не показывается';

  @override
  String get pairSeenAsAdd => 'Добавить имя';

  @override
  String get pairSeenAsOptional => 'Оставьте пустым, чтобы сопрячь без имени.';

  @override
  String get pairUnnamed => 'Кошелёк без имени';

  @override
  String pairDefaultLabel(int n) {
    return 'Контакт $n';
  }

  @override
  String deskSendErrOwnNamed(String wallet) {
    return 'Это «$wallet», открытый сейчас кошелёк. Чтобы отправить на него платёж, сначала откройте другой кошелёк.';
  }

  @override
  String get deskConLabelTitle => 'Метка';

  @override
  String get deskConLabelWallet => 'Просто кошелёк';

  @override
  String get deskConLabelExchange => 'Биржа';

  @override
  String get deskConLabelVendor => 'Продавец';

  @override
  String get deskConLabelService => 'Сервис';

  @override
  String get deskConLabelDefault => 'По умолчанию';

  @override
  String deskConLabelCurrent(String name) {
    return 'Метка: $name';
  }

  @override
  String get deskUpdStripAct => 'Обновить';

  @override
  String sasAllowOffLine(String name) {
    return 'Счета от контакта $name выключены.';
  }

  @override
  String get contactAllowFinishCheck => 'Сначала завершите проверку ключей';

  @override
  String sasAllowInvoicesHintDesktop(String name) {
    return 'Кошелёк контакта $name сможет запрашивать оплату. Без пароля кошелька ничего не оплачивается.';
  }

  @override
  String get deskOvBalance => 'Баланс';

  @override
  String deskOvSpendableNow(String amount) {
    return '$amount доступно сейчас';
  }

  @override
  String get deskNodeFitTitle => 'Запускать ли узел на этом компьютере?';

  @override
  String get deskNodeFitDescription =>
      'Два вопроса. Это можно изменить в любой момент в разделе «Настройки › Узел».';

  @override
  String get deskNodeFitOpenQ => 'Как долго кошелёк обычно открыт?';

  @override
  String get deskNodeFitOpenDay => 'Большую часть дня';

  @override
  String get deskNodeFitOpenHours => 'Час или два';

  @override
  String get deskNodeFitOpenMinutes => 'Несколько минут';

  @override
  String deskNodeFitOpenHint(int hours) {
    return 'Недавно: около $hours ч в день';
  }

  @override
  String get deskNodeFitOpenHintUnder => 'Недавно: меньше часа в день';

  @override
  String get deskNodeFitNetQ => 'Подключение к интернету';

  @override
  String get deskNodeFitNetFree => 'Без лимита трафика';

  @override
  String get deskNodeFitNetMetered => 'С лимитом или мобильное';

  @override
  String get deskNodeFitNetHintFree => 'Windows сообщает: без лимита';

  @override
  String get deskNodeFitNetHintMetered => 'Windows сообщает: с лимитом';

  @override
  String get deskNodeFitDisk => 'Место на диске';

  @override
  String deskNodeFitDiskFree(String free, String chain) {
    return 'свободно $free, блокчейн занимает около $chain';
  }

  @override
  String deskNodeFitDiskUnknown(String chain) {
    return 'Блокчейн занимает около $chain';
  }

  @override
  String deskNodeFitFound(String size) {
    return 'На этом компьютере найдено $size данных блокчейна. Их можно использовать повторно.';
  }

  @override
  String get deskNodeFitGood => 'Хорошо подходит';

  @override
  String get deskNodeFitGoodText =>
      'Пока кошелёк открыт, узел остаётся синхронизированным, сохраняет приватность запросов и помогает сети.';

  @override
  String get deskNodeFitWait => 'Работает, но каждый раз с ожиданием';

  @override
  String get deskNodeFitWaitText =>
      'При каждом открытии кошелька узел сначала догоняет пропущенные блоки.';

  @override
  String get deskNodeFitPublic => 'Лучше подойдёт публичный узел';

  @override
  String get deskNodeFitPublicText =>
      'Короткие сеансы уходят на синхронизацию: кошелёк работает медленнее, а сеть почти ничего не получает.';

  @override
  String get deskNodeFitMetered => 'Учтите первую загрузку';

  @override
  String deskNodeFitMeteredText(String size) {
    return 'Первая синхронизация загружает около $size. Запустите её через подключение без лимита трафика.';
  }

  @override
  String get deskNodeFitNoSpace => 'Недостаточно свободного места';

  @override
  String deskNodeFitNoSpaceText(String chain, String floor) {
    return 'Блокчейн занимает около $chain, и на этом диске должно остаться свободным ещё $floor.';
  }

  @override
  String get deskNodeFitCapDay => 'Почти всегда синхронизирован';

  @override
  String get deskNodeFitCapDaySub => 'И передаёт блоки другим';

  @override
  String get deskNodeFitCapHours => 'Догоняет при каждом запуске';

  @override
  String get deskNodeFitCapHoursSub =>
      'Затем синхронизирован, пока открыт кошелёк';

  @override
  String get deskNodeFitCapMinutes => 'В основном догоняет';

  @override
  String get deskNodeFitCapMinutesSub =>
      'Кошелёк закрывается раньше, чем узел синхронизируется';

  @override
  String get deskNodeFitInSync => 'синхронизирован';

  @override
  String get deskNodeFitCatchingUp => 'догоняет';

  @override
  String get deskNodeFitThisComputer => 'этот компьютер';

  @override
  String get deskNodeFitChipPrivate => 'Приватные запросы';

  @override
  String get deskNodeFitChipNetwork => 'Помогает сети';

  @override
  String get deskNodeFitChipInSync => 'Синхронизирован, пока открыт';

  @override
  String deskNodeFitDownload(String size) {
    return 'Первая загрузка около $size';
  }

  @override
  String get deskNodeFitDontShow => 'Больше не показывать';

  @override
  String get deskNodeFitStart => 'Запустить локальный узел';

  @override
  String get deskNodeFitStartAnyway => 'Всё равно запустить';

  @override
  String get deskNodeFitKeepPublic => 'Оставить публичный узел';

  @override
  String get deskNodeFitNotNow => 'Не сейчас';

  @override
  String get deskNodeFitInUse =>
      'Локальный узел используется. Его настройки — в разделе «Настройки › Узел».';

  @override
  String get deskNodeFitOpenCheck => 'Открыть проверку';

  @override
  String get deskNodeFitStarted => 'Локальный узел запущен';

  @override
  String deskNodeFitStartedText(String host) {
    return 'Кошелёк работает через $host, пока узел не синхронизируется.';
  }

  @override
  String get deskNodeFitStartedAlone =>
      'Баланс и отправка будут доступны, когда узел синхронизируется.';

  @override
  String get deskTrayOpen => 'Открыть кошелёк';

  @override
  String deskTrayNode(String state) {
    return 'Узел: $state';
  }

  @override
  String deskTrayHeight(String height) {
    return 'высота $height';
  }

  @override
  String deskTrayEpicbox(String state) {
    return 'Epicbox: $state';
  }

  @override
  String get deskSetNodeBackgroundNoTray =>
      'В этой среде рабочего стола нет области уведомлений, поэтому при закрытии окна приложение завершает работу.';

  @override
  String get deskE1ErrCannotPay =>
      'В этой ссылке не указан почтовый ящик, доступный этому кошельку.';

  @override
  String get deskE1ErrMessageInvalid =>
      'Сообщение слишком длинное или содержит неподдерживаемые символы.';

  @override
  String get deskE1ErrFinalized => 'Уже завершён.';

  @override
  String get deskE1ErrWrongNetwork => 'Эта ссылка для другой сети.';

  @override
  String get deskE1ErrCodeExpired => 'Срок действия кода истёк.';

  @override
  String get deskE1ErrNotLink => 'Это не ссылка epic1.';

  @override
  String get deskE1ErrRelayInvalid =>
      'Это не адрес почтового ящика. Укажите хост или хост:порт.';

  @override
  String get deskE1ErrSavedTx => 'Это не файл платежа.';

  @override
  String get deskE1ErrWalletTooNew =>
      'Создан более новой версией приложения. Обновите приложение, чтобы открыть этот кошелёк.';

  @override
  String get deskE1PaymentStopped =>
      'Платёж остановлен. Ничего не опубликовано.';

  @override
  String get deskE1SameCodeTwice =>
      'Два устройства ответили одним и тем же кодом.';

  @override
  String get deskE1ShowNewCode => 'Показать новый код';

  @override
  String get deskIpRequestTitle => 'Запросить лично';

  @override
  String get deskIpPayTitle => 'Оплатить лично';

  @override
  String get deskIpReceiveTitle => 'Получить лично';

  @override
  String get deskIpPayRequestTitle => 'Оплатить запрос';

  @override
  String get deskIpMakeCode => 'Показать код';

  @override
  String get deskIpCodeLeadRequest =>
      'Плательщик сканирует этот код или вставляет его текст.';

  @override
  String get deskIpCodeLeadPay =>
      'Другое устройство сканирует этот код или вставляет его текст.';

  @override
  String get deskIpCodeText => 'Код текстом';

  @override
  String get deskIpCodeOf => 'код для личной оплаты';

  @override
  String deskIpExpiresIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Истекает примерно через $count мин.',
      many: 'Истекает примерно через $count мин.',
      few: 'Истекает примерно через $count мин.',
      one: 'Истекает примерно через $count мин.',
    );
    return '$_temp0';
  }

  @override
  String get deskIpWaiting => 'Ожидание ответа…';

  @override
  String deskIpCheckPayer(String code) {
    return 'Устройство плательщика показывает $code?';
  }

  @override
  String deskIpCheckOther(String code) {
    return 'Другое устройство показывает $code?';
  }

  @override
  String get deskIpMatches => 'Совпадает';

  @override
  String get deskIpDifferent => 'Отличается';

  @override
  String get deskIpSent => 'Отправлено';

  @override
  String get deskIpReceived => 'Получено';

  @override
  String get deskIpPasteAnswer => 'Вставить ответ';

  @override
  String get deskIpScanAnswer => 'Сканировать ответ';

  @override
  String get deskIpAnswerLabel => 'Ответ';

  @override
  String get deskIpNotAnswer => 'Это не ответ на этот код.';

  @override
  String get deskIpReceiveButton => 'Получить';

  @override
  String get deskIpPayButton => 'Оплатить';

  @override
  String get deskIpCheckTitle => 'Проверочный код';

  @override
  String get deskIpCheckLead => 'Другое устройство должно показать тот же код.';

  @override
  String get deskIpAnswerLead =>
      'Другое устройство сканирует этот ответ или вставляет его текст.';

  @override
  String get deskIpAnswerOf => 'ответ для личной оплаты';

  @override
  String get deskIpScanTitle => 'Сканировать код';

  @override
  String get deskIpScanAim => 'Наведите камеру на код другого устройства.';

  @override
  String get deskIpPostFailed => 'Ответ не доставлен. Повторите попытку.';

  @override
  String get deskE1PhCopyLink => 'Копировать ссылку';

  @override
  String get deskE1PhAmount => 'Сумма';

  @override
  String get deskE1PhMessage => 'Сообщение (необязательно)';

  @override
  String get deskE1PhMakeLink => 'Создать ссылку';

  @override
  String deskE1PhLinkAsks(String amount) {
    return 'Запрашивает $amount';
  }

  @override
  String get deskE1PhAnyAmount => 'Любая сумма';

  @override
  String get deskE1PhSettings => 'Настройки';

  @override
  String get deskE1PhPayInPerson => 'Оплатить лично';

  @override
  String get deskE1PhReview => 'Проверка';

  @override
  String get deskE1PhTo => 'Кому';

  @override
  String get deskE1PhNote => 'Сообщение';

  @override
  String get deskE1PhSend => 'Отправить';

  @override
  String get deskE1PhWaiting => 'Ожидание получателя';

  @override
  String get deskE1PhCancelUnlock => 'Отменить и разблокировать';

  @override
  String get deskE1PhCancelled => 'Платёж отменён. Монеты снова свободны.';

  @override
  String get deskE1PhSent => 'Отправлено';

  @override
  String get deskE1PhDone => 'Готово';

  @override
  String get deskE1SetSwitch => 'epic1';

  @override
  String get deskE1SetInfo =>
      'Платите и получайте платежи по адресу epic1 этого кошелька и его ссылкам, лично и через файлы epic1. «Получить» сначала показывает адрес epic1. Если выключено, ничего из этого не открывается. Все кошельки.';

  @override
  String get deskE1SetSyn => 'epic1, запечатанные, ссылки, лично, коды';

  @override
  String get deskE1LinkTitle => 'Ссылка epic1';

  @override
  String get deskE1CopyLink => 'Копировать ссылку';

  @override
  String get deskE1MakeLink => 'Создать ссылку';

  @override
  String deskE1LinkAsks(String amount) {
    return 'Запрашивает $amount';
  }

  @override
  String get deskE1AnyAmount => 'Любая сумма';

  @override
  String get deskE1InPerson => 'Лично';

  @override
  String get deskE1InPersonSub =>
      'Код, который плательщик считывает с этого экрана.';

  @override
  String get deskE1RequestInPerson => 'Запросить лично';

  @override
  String get deskE1SendField => 'Ссылка epic1 или контакт';

  @override
  String get deskE1SendFieldHint => 'Вставьте ссылку epic1';

  @override
  String get deskE1SendFieldSem => 'Ссылка epic1';

  @override
  String get deskE1Review => 'Проверить';

  @override
  String get deskE1ReviewTitle => 'Проверка платежа';

  @override
  String get deskE1To => 'Кому';

  @override
  String get deskE1Send => 'Отправить';

  @override
  String get deskE1Waiting => 'Ожидание получателя';

  @override
  String get deskE1CancelUnlock => 'Отменить и разблокировать';

  @override
  String get deskE1Cancelled => 'Платёж отменён';

  @override
  String get deskE1Done => 'Готово';

  @override
  String get deskE1PayInPerson => 'Оплатить лично';

  @override
  String get deskE1Back => 'Назад';

  @override
  String get deskSendFileFor => 'Для';

  @override
  String get deskSendFileForHelp =>
      'Файл для сопряжённого контакта запечатывается: открыть его может только кошелёк этого контакта.';

  @override
  String get deskImpFrom => 'От';

  @override
  String get deskE1Sealed => 'Запечатано epic1';

  @override
  String deskE1SpokenSealed(String row) {
    return '$row, запечатано epic1';
  }

  @override
  String get deskPaySendingInPerson => 'Отправка лично';

  @override
  String get deskInvIssuerWaitingInPerson =>
      'Ожидание ответа другого кошелька. Ничего не будет оплачено без его одобрения.';

  @override
  String deskIpOnlineLine(String host) {
    return 'Ответ придёт онлайн · $host';
  }

  @override
  String get deskIpOnlineSending => 'Отправка ответа онлайн…';

  @override
  String get deskIpOnlineDown =>
      'Сервер Epicbox недоступен · повторная попытка';

  @override
  String get deskIpOnlineTitle => 'Ответ онлайн';

  @override
  String get deskIpOnlineServer => 'Сервер Epicbox';

  @override
  String get deskIpOnlineStatus => 'Статус';

  @override
  String get deskIpOnlineTimeLeft => 'Осталось времени';

  @override
  String deskIpOnlineMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Около $count мин.',
      many: 'Около $count мин.',
      few: 'Около $count мин.',
      one: 'Около $count мин.',
    );
    return '$_temp0';
  }

  @override
  String get deskIpStepPosting => 'Отправка ответа…';

  @override
  String get deskIpStepSent => 'Ответ отправлен';

  @override
  String get deskIpStepReceived => 'Ответ получен';

  @override
  String get deskIpStepDown => 'Недоступен. Повторная попытка.';

  @override
  String get deskIpStepFailed => 'Не доставлен';

  @override
  String get deskIpStepCancelled => 'Отменено';

  @override
  String get deskIpOnlineCancel => 'Отменить ответ онлайн';

  @override
  String get deskIpOnlineCancelCode =>
      'Затем отсканируйте или вставьте ответ другого устройства.';

  @override
  String get deskIpOnlineCancelAnswer =>
      'Затем другое устройство сканирует ответ.';

  @override
  String get deskIpOnlineDetails => 'Подробности';

  @override
  String deskPaySendingVia(String via) {
    return 'Отправка $via';
  }

  @override
  String deskPayArrivingVia(String via) {
    return 'Поступает $via';
  }

  @override
  String txSpokenSendingVia(String amount, String via) {
    return 'Отправка $via: $amount';
  }

  @override
  String txSpokenReceivingVia(String amount, String via) {
    return 'Получение $via: $amount';
  }

  @override
  String txSpokenSentVia(String amount, String via) {
    return 'Отправлено $via: $amount';
  }

  @override
  String txSpokenReceivedVia(String amount, String via) {
    return 'Получено $via: $amount';
  }

  @override
  String txSpokenCancelledSendVia(String amount, String via) {
    return 'Отменённая отправка $via: $amount';
  }

  @override
  String txSpokenCancelledReceiveVia(String amount, String via) {
    return 'Отменённое получение $via: $amount';
  }

  @override
  String txViaPhrase(String via) {
    String _temp0 = intl.Intl.selectLogic(via, {
      'file': 'через файл',
      'link': 'по ссылке epic1',
      'inPerson': 'лично',
      'epicbox': 'через Epicbox',
      'http': 'по HTTP',
      'tor': 'через Tor',
      'qr': 'по QR-коду',
      'other': 'другим способом',
    });
    return '$_temp0';
  }

  @override
  String deskTxCancelOutgoingViaBody(String amount, String via) {
    return '$amount EPIC $via. Пока ничего не оплачено: отмена бесплатна и надёжна.';
  }

  @override
  String deskTxCancelNotPostedViaBody(String amount, String via) {
    return '$amount EPIC $via. Этот платёж ещё может пройти позже.';
  }

  @override
  String get deskOvScan => 'Сканировать';

  @override
  String get deskQrHiddenReply =>
      'Покажите его кошельку отправителя. Использовать его сможет только тот кошелёк.';

  @override
  String get deskQrHiddenPaid =>
      'Покажите его кошельку, который запросил платёж. Использовать его сможет только тот кошелёк.';

  @override
  String get deskQrTimedOutBody =>
      'Покажите его снова, когда другое устройство будет готово.';

  @override
  String get deskQrCannotShow => 'Этот файл нельзя показать как QR-код.';

  @override
  String get deskQrAimPayment =>
      'Наведите камеру на QR-код платежа на другом устройстве.';

  @override
  String get deskQrAimReply =>
      'Наведите камеру на QR-код ответа на другом устройстве.';

  @override
  String get deskQrAimAny =>
      'Наведите камеру на код платежа, ответа, счёта или завершённого платежа.';

  @override
  String get deskQrNotTx => 'Это не QR-код платежа.';

  @override
  String get deskQrScannedName => 'Отсканированный QR-код';

  @override
  String get deskQrPastedName => 'Вставленный текст';

  @override
  String get deskSetTxQrHint =>
      'Платите и получайте платежи, показывая и сканируя транзакцию как анимированный QR-код; сеть не нужна. На этом компьютере это часть способа «Передача файла»: «Показать QR-код» и «Сканировать код» находятся рядом с кнопками файлов.';

  @override
  String get deskQrScanImport => 'Или отсканируйте платёж или счёт как QR-код.';

  @override
  String get deskScanStarting => 'Запуск камеры…';

  @override
  String get deskScanAim => 'Держите код перед камерой.';

  @override
  String get deskScanTryAgain => 'Повторить';

  @override
  String get deskScanDeniedWindows =>
      'Доступ к камере выключен в параметрах Windows: «Конфиденциальность и защита › Камера».';

  @override
  String get deskScanDeniedMac =>
      'Доступ к камере выключен в разделе «Системные настройки › Конфиденциальность и безопасность › Камера».';

  @override
  String get deskScanDeniedLinux =>
      'Этому приложению не разрешено открывать камеру.';

  @override
  String get deskScanUnsupportedLinux =>
      'В системе нет поддержки камеры (GStreamer).';

  @override
  String get deskScanUnsupportedWindows =>
      'Нет компонентов мультимедиа Windows.';

  @override
  String get deskScanUnsupportedOther => 'В системе нет поддержки камеры.';

  @override
  String get deskScanBusy => 'Камеру использует другое приложение.';

  @override
  String get deskScanFailed => 'Камера не запустилась.';

  @override
  String get deskScanNoPicture => 'Камера не передаёт изображение.';

  @override
  String get deskScanDark =>
      'Изображение с камеры чёрное. Возможно, закрыта шторка.';

  @override
  String get deskScanUnplugged => 'Камера отключилась.';

  @override
  String get deskScanReaderFailed => 'Сканер QR-кодов не запустился.';

  @override
  String get deskScanNoCamera => 'Камера не найдена. Вставьте код вручную.';

  @override
  String get phoneKitReady => 'Готов';

  @override
  String get phoneKitReconnecting => 'Переподключение';

  @override
  String get phoneKitAvailable => 'Доступно';

  @override
  String phoneKitLeaves(String amount, String fee) {
    return 'Останется $amount после комиссии $fee';
  }

  @override
  String get phoneKitBack => 'Назад';

  @override
  String get phoneKitDeleteDigit => 'Удалить последнюю цифру';

  @override
  String phoneKitPinDigits(int count, int total) {
    return 'Введено цифр: $count из $total';
  }

  @override
  String get phoneKitSwapCurrency => 'Сменить валюту';

  @override
  String get phoneKitStepDone => 'Готово';

  @override
  String get phoneKitStepNow => 'В процессе';

  @override
  String get phoneKitStepLater => 'Не начато';

  @override
  String get phoneSettingsSearchHint => 'Поиск по настройкам';

  @override
  String get phoneSettingsNoMatch => 'Ничего не найдено';

  @override
  String get phoneSettingsPhraseLine =>
      'Открывает этот кошелёк на любом устройстве';

  @override
  String get phoneSettingsBackedUp => 'Сохранена';

  @override
  String get phoneSettingsPhraseBackedUp => 'Фраза восстановления сохранена';

  @override
  String get phoneSettingsUnlocking => 'Разблокировка';

  @override
  String get phoneSettingsBiometrics => 'Биометрия';

  @override
  String get phoneSettingsBiometricsLine => 'Лицо или отпечаток';

  @override
  String get phoneSettingsPinWord => 'PIN-код';

  @override
  String phoneSettingsLocksAfter(String time) {
    return 'автоблокировка: $time';
  }

  @override
  String phoneSettingsAutoLockFootnote(String time) {
    return 'Время вне приложения, после которого кошелёк блокируется сам: $time.';
  }

  @override
  String get phoneSettingsLockNow => 'Заблокировать';

  @override
  String phoneSettingsMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты',
      many: '$count минут',
      few: '$count минуты',
      one: '$count минута',
    );
    return '$_temp0';
  }

  @override
  String get phoneSettingsOneHour => '1 час';

  @override
  String get phoneSettingsAutoLockSub =>
      'Блокировать кошелёк после такого времени вне приложения.';

  @override
  String get phoneSettingsPickerNote =>
      'Нажатие на вариант сохраняет его и закрывает это окно.';

  @override
  String get phoneSettingsPassphrase => 'Пароль';

  @override
  String get phoneSettingsPassphraseLine =>
      'Более длинный секрет вместо PIN-кода';

  @override
  String get phoneSettingsSecurityHelp1 =>
      'PIN-код или биометрия разблокируют кошелёк на этом устройстве.';

  @override
  String get phoneSettingsSecurityHelp2 =>
      'Фраза восстановления открывает кошелёк на другом устройстве.';

  @override
  String get phoneSettingsSecurityHelp3 =>
      'Пароль меняет кошелёк, который открывает фраза. Без него фраза откроет пустой кошелёк.';

  @override
  String get phoneSettingsNetworkHelp =>
      'Режим соединения определяет, какая часть трафика кошелька скрыта и какие серверы он использует.';

  @override
  String get phoneSettingsWalletHelp1 =>
      'Экспорт сохраняет данные кошелька в файл, который хранится у вас.';

  @override
  String get phoneSettingsWalletHelp2 =>
      'Удаление кошелька убирает его с этого устройства. Вернуть его может только фраза восстановления.';

  @override
  String get phoneSettingsPayments => 'Платежи';

  @override
  String get phoneSettingsPayWays => 'Способы платить и получать';

  @override
  String get phoneSettingsPaymentsHelp1 =>
      'Отключённый способ оплаты не предлагается при отправке и запросе суммы.';

  @override
  String get phoneSettingsPaymentsHelp2 =>
      'Сервер Epicbox хранит платёж, пока кошелёк получателя не появится в сети. «Лично» и «Файлом» работают без сервера.';

  @override
  String get phoneSettingsPaymentsHelp3 =>
      'Выбор монет определяет, какие монеты тратит платёж.';

  @override
  String get phoneSettingsEpicboxLine =>
      'Читает старые адреса Epicbox и отправляет на них. Контакты, связанные устройства, ссылки epic1 и сопряжение используют почтовые ящики и работают, даже когда это выключено.';

  @override
  String get phoneSettingsInPerson => 'Лично';

  @override
  String get phoneSettingsInPersonLine =>
      'Два устройства показывают друг другу код';

  @override
  String get phoneSettingsWithFile => 'Файлом';

  @override
  String get phoneSettingsWithFileLine =>
      'Файл платежа, который передают туда и обратно';

  @override
  String get phoneSettingsTorAddress => 'Адрес Tor';

  @override
  String get phoneSettingsTorAddressLine =>
      'Напрямую на это устройство. Нужен Tor.';

  @override
  String get phoneSettingsSplitLine => 'Делит сдачу на несколько монет';

  @override
  String get phoneSettingsInvoicesLine =>
      'Кто может просить вас об оплате и как долго';

  @override
  String get phoneSettingsFailoverLine =>
      'Если узел перестал отвечать, использовать другой';

  @override
  String get phoneSettingsServerStatus => 'Состояние серверов';

  @override
  String phoneSettingsServerStatusLine(String host) {
    return 'Узнать на $host, какие серверы работают';
  }

  @override
  String get phoneSettingsExport => 'Экспорт данных кошелька';

  @override
  String get phoneSettingsExportLine =>
      'История, контакты и настройки в одном файле';

  @override
  String get phoneSettingsImport => 'Импорт данных кошелька';

  @override
  String get phoneSettingsCsv => 'Экспорт таблицы';

  @override
  String get phoneSettingsCsvLine => 'Платежи в файле CSV';

  @override
  String get phoneSettingsUpkeep => 'Обслуживание';

  @override
  String get phoneSettingsRecheckLine =>
      'Заново найти в блокчейне монеты этого кошелька';

  @override
  String get phoneSettingsOutputsLine => 'Монеты, из которых состоит баланс';

  @override
  String get phoneSettingsRestore => 'Восстановить другой кошелёк';

  @override
  String get phoneSettingsRestoreLine =>
      'Заменит этот после проверки его фразы';

  @override
  String get phoneSettingsAdvancedLine =>
      'Выходы, технические сведения, выбор монет';

  @override
  String get phoneSettingsAdvOutputsLine =>
      'Монеты, из которых состоит баланс; их можно разделить или объединить';

  @override
  String get phoneSettingsAdvTechnicalLine =>
      'Ядро, ID слейта и высота блока в платеже';

  @override
  String get phoneSettingsAdvSendLine =>
      'Выбирать, какие монеты тратит платёж и как он публикуется';

  @override
  String get phoneSettingsAdvServersLine =>
      'Хосты, задержка и высота блока в списках серверов';

  @override
  String get phoneSettingsAdvRecheckLine =>
      'Начинать сверку баланса с блока или даты';

  @override
  String get phoneSettingsAdvFilesLine =>
      'Файлы платежей: сохранить или открыть';

  @override
  String get phoneSettingsShowPricesLine =>
      'Стоимость в выбранной валюте под каждой суммой';

  @override
  String get phoneSettingsHideAmounts => 'Скрыть суммы';

  @override
  String get phoneSettingsHideAmountsLine =>
      'Точки вместо всех цифр, пока не нажмёте';

  @override
  String get phoneSettingsAppearanceHelp1 =>
      'Тема, язык и валюта действуют только на этом устройстве.';

  @override
  String get phoneSettingsAppearanceHelp2 =>
      'Цены — оценка из внешнего источника. На платёж они не влияют.';

  @override
  String get phoneSettingsHubInPerson => 'лично';

  @override
  String get phoneSettingsHubFile => 'файл';

  @override
  String get phoneSettingsHubTor => 'Tor';

  @override
  String get phoneSettingsConnected => 'подключено';

  @override
  String get phoneSettingsNotConnected => 'нет подключения';

  @override
  String get phoneSettingsNoneLinked => 'Нет связанных';

  @override
  String get phoneSettingsOneLinked => 'Связано: 1';

  @override
  String get phoneSettingsHelpLine => 'Руководства, тур, сообщить о проблеме';

  @override
  String get phoneSettingsMadeBy => 'Разработчик';

  @override
  String get phoneSettingsEngine => 'Движок';

  @override
  String get phoneSettingsAboutRow => 'О приложении BT Wallet';

  @override
  String get phoneSettingsHelpHelp1 =>
      'Руководства объясняют, как работает кошелёк. Поиск идёт по всем.';

  @override
  String get phoneSettingsHelpHelp2 =>
      'Руководства можно показывать на другом языке, не на языке приложения. Выберите его флагом под поиском.';

  @override
  String get phoneSettingsDevicesEmpty => 'Нет связанных устройств';

  @override
  String get phoneSettingsLinkDevice => 'Связать устройство';

  @override
  String get phoneProgSent => 'Отправлено';

  @override
  String get phoneProgNetwork => 'В сети, ждёт блока';

  @override
  String get phoneProgPayerPending => 'Ожидание плательщика';

  @override
  String phoneProgPayerPendingNamed(String name) {
    return 'Ожидание оплаты: $name';
  }

  @override
  String get phoneProgSenderPending => 'Ждёт, пока отправитель завершит платёж';

  @override
  String phoneProgSenderPendingNamed(String name) {
    return 'Ждёт, пока $name завершит платёж';
  }

  @override
  String get phoneProgReported => 'Отправитель сообщает, что платёж в сети';

  @override
  String phoneProgReportedNamed(String name) {
    return '$name сообщает, что платёж в сети';
  }

  @override
  String get phoneProgPostElsewhere =>
      'Завершён, но не опубликован. Опубликуйте через другое соединение.';

  @override
  String get phoneProgPosting => 'Публикация в сети';

  @override
  String get phoneProgKillSwitch => 'Задержано, пока все соединения выключены';

  @override
  String get phoneProgNotPosted => 'Ещё не опубликован. Опубликуйте снова.';

  @override
  String get phoneProgNoNewBlock =>
      'Нового блока пока нет. Сеть сейчас медленная.';

  @override
  String get phoneProgNotInBlock =>
      'В сети, но ни один блок его ещё не включил';

  @override
  String get phoneProgInNetwork => 'В сети. Скоро его включит блок.';

  @override
  String get phoneProgAnswersEpicbox =>
      'Кошелёк получателя ответит, когда его откроют в следующий раз.';

  @override
  String phoneProgAnswersEpicboxNamed(String who) {
    return 'Кошелёк $who ответит, когда его откроют в следующий раз.';
  }

  @override
  String get phoneProgAnswersFile =>
      'Платёж продолжится, когда вернётся файл ответа.';

  @override
  String phoneProgAnswersFileNamed(String who) {
    return 'Платёж продолжится, когда $who вернёт файл ответа.';
  }

  @override
  String get phoneProgAnswersLive => 'Кошелёк получателя ещё не ответил.';

  @override
  String phoneProgAnswersLiveNamed(String who) {
    return 'Кошелёк получателя $who ещё не ответил.';
  }

  @override
  String phoneProgSetAside(String amount) {
    return '$amount пока отложено.';
  }

  @override
  String get phoneActSearchHint => 'Имя, заметка или сумма';

  @override
  String get phoneActNeedsYou => 'Ждёт вас';

  @override
  String get phoneActInProgress => 'В процессе';

  @override
  String get phoneActSealed => 'Запечатан';

  @override
  String get phoneActCancelledNothing => 'Отменён · монеты возвращены';

  @override
  String get phoneActReview => 'Проверить';

  @override
  String phoneActInvoiceFor(String amount) {
    return 'Счёт на $amount';
  }

  @override
  String get phoneActEmptyTitle => 'Платежей пока нет';

  @override
  String get phoneActNoneTitle => 'Ничего не найдено';

  @override
  String get phoneActMenu => 'Ещё';

  @override
  String get phoneActHelpTitle => 'Активность';

  @override
  String get phoneActHelp1 =>
      'Здесь перечислены все отправленные и полученные платежи, новые сверху.';

  @override
  String get phoneActHelp2 =>
      'Незавершённые платежи остаются вверху, в разделе «В процессе».';

  @override
  String get phoneActHelp3 =>
      'Нажмите на платёж, чтобы увидеть, на каком он этапе и что с ним можно сделать.';

  @override
  String get phonePayHelpTitle => 'О платеже';

  @override
  String get phonePayHelp1 =>
      'Шаги показывают, на каком этапе платёж и почему.';

  @override
  String get phonePayHelp2 =>
      'Пока платёж ждёт, его монеты отложены. Если он так и не завершится, его можно отменить.';

  @override
  String get phonePayHelp3 => 'В «Подробнее» есть адрес, блок и ID платежа.';

  @override
  String phonePayTo(String name) {
    return 'Кому: $name';
  }

  @override
  String phonePayFrom(String name) {
    return 'От: $name';
  }

  @override
  String get phonePayCompleted => 'Завершён';

  @override
  String phonePayCompletedOn(String date) {
    return 'Завершён $date';
  }

  @override
  String get phonePayNever => 'Что, если он так и не завершится?';

  @override
  String get phonePayNeverSend =>
      'Пока платёж ждёт, его монеты заблокированы и ничего не теряется. Если он так и не завершится, отмените его, и монеты вернутся на баланс.';

  @override
  String get phonePayNeverReceive =>
      'К балансу ничего не добавляется, пока платёж не подтверждён. Если он так и не завершится, отмените его здесь, и он будет удалён.';

  @override
  String get phonePayNote => 'Заметка';

  @override
  String get phonePayAddNote => 'Добавить заметку';

  @override
  String get phonePayLabel => 'Метка';

  @override
  String get phonePayAddLabel => 'Добавить метку';

  @override
  String get phonePayFee => 'Комиссия сети';

  @override
  String get phonePayMore => 'Подробнее';

  @override
  String get phonePaySentThrough => 'Способ отправки';

  @override
  String get phonePayReceivedThrough => 'Способ получения';

  @override
  String get phonePayTotal => 'Всего с комиссией';

  @override
  String get phonePayBlock => 'Блок';

  @override
  String get phonePayId => 'ID платежа';

  @override
  String get phonePayCoins => 'Использовано монет';

  @override
  String get phonePayOutputsOne => '1 выход';

  @override
  String phonePayOutputsMany(String count) {
    return 'Выходов: $count';
  }

  @override
  String phonePayViaSent(String route) {
    return 'Способ отправки: $route';
  }

  @override
  String phonePayViaReceived(String route) {
    return 'Способ получения: $route';
  }

  @override
  String get phonePayRouteEpicbox => 'Epicbox';

  @override
  String get phonePayRouteEpic1 => 'Ссылка epic1';

  @override
  String get phonePayRouteInPerson => 'Лично';

  @override
  String get phonePayRouteFile => 'Файл';

  @override
  String get phonePayRouteTor => 'Ссылка · Tor';

  @override
  String get phonePayRouteHttp => 'Ссылка';

  @override
  String phonePayViaEpicboxOutNamed(String name) {
    return 'Платёж ждал на сервере Epicbox, пока его не забрал кошелёк получателя $name. Этому кошельку не нужно было в это время быть в сети.';
  }

  @override
  String get phonePayViaEpicboxOut =>
      'Платёж ждал на сервере Epicbox, пока его не забрал другой кошелёк. Другому кошельку не нужно было в это время быть в сети.';

  @override
  String get phonePayViaEpicboxIn =>
      'Платёж ждал на сервере Epicbox, пока его не забрал этот кошелёк. Этому кошельку не нужно было в это время быть в сети.';

  @override
  String get phonePayViaEpic1 =>
      'Платёж был запечатан в ссылку, и вы её передали. Получил его тот, кто открыл ссылку в BT Wallet.';

  @override
  String get phonePayViaInPerson =>
      'Два устройства показали друг другу код. Ничего не ждало на сервере.';

  @override
  String get phonePayViaFile =>
      'Платёж передавался туда и обратно в виде файла. Ничего не ждало на сервере.';

  @override
  String get phonePayViaTor =>
      'Платёж ушёл напрямую в другой кошелёк через Tor. Оба кошелька должны были быть в сети.';

  @override
  String get phonePayViaHttp =>
      'Платёж ушёл напрямую в другой кошелёк по прямому соединению. Оба кошелька должны были быть в сети.';

  @override
  String get phonePayViaServer => 'Сервер';

  @override
  String get phonePayViaOther => 'Другие способы передать платёж';

  @override
  String get phonePayRouteSubEpic1 => 'Оплачено по платёжной ссылке';

  @override
  String get phonePayRouteSubInPerson =>
      'Два устройства показывают друг другу код';

  @override
  String get phonePayRouteSubFile =>
      'Файл платежа, который передают туда и обратно';

  @override
  String get phonePayRouteSubTor => 'Напрямую в другой кошелёк, через Tor';

  @override
  String get phonePinChooseHint =>
      'Им разблокируют кошелёк и одобряют платежи.';

  @override
  String get phonePinBiometricsBody =>
      'Лицо или отпечаток пальца, смотря что поддерживает устройство. PIN-код по-прежнему работает.';

  @override
  String get phoneUnlockResetBody =>
      'Удалите этот кошелёк с устройства, затем восстановите его по фразе восстановления.';

  @override
  String get phoneWelcomeTorLine => 'Подключаться через Tor с первой секунды';

  @override
  String get phoneStartPinHelpTitle => 'О PIN-коде';

  @override
  String get phoneStartPinHelpUnlock =>
      'PIN-кодом разблокируют кошелёк на этом устройстве и одобряют каждый платёж. Он никогда не покидает устройство.';

  @override
  String get phoneStartPinHelpLost =>
      'С фразой восстановления можно восстановить кошелёк и выбрать новый PIN-код.';

  @override
  String get phoneRestoreHelpTitle => 'Восстановление кошелька';

  @override
  String get phoneRestoreHelpPhrase =>
      'Фраза восстановления возвращает баланс. Введите её слова, вставьте их или отсканируйте её код.';

  @override
  String get phoneRestoreHelpStart =>
      'Выберите месяц, когда вы создали кошелёк. Не уверены? Более ранний месяц найдёт больше, но займёт больше времени.';

  @override
  String get phoneRestoreScan => 'Сканировать';

  @override
  String get phoneRestoreStartGroup => 'С чего начать поиск';

  @override
  String get phoneRestoreCreated => 'Кошелёк создан';

  @override
  String get phoneRestoreRestoring => 'Восстановление';

  @override
  String get phoneRestoreScanTitle => 'Поиск монет';

  @override
  String get phoneRestoreScanBody =>
      'Не закрывайте приложение, пока поиск не закончится. Экран остаётся включённым.';

  @override
  String get phoneRestoreLookingFrom => 'Поиск с';

  @override
  String get phoneRestoreScanNote =>
      'Отправка и получение откроются, когда поиск закончится. Если его остановить, он продолжится с экрана «Главная».';

  @override
  String get phoneRestoreStoppedTitle => 'Поиск остановлен';

  @override
  String get phoneRestoreDoneBody =>
      'Фраза восстановления вернула баланс. История, контакты и настройки возвращаются из файла данных кошелька, если вы его экспортировали.';

  @override
  String phoneStepOf(int n, int total, String title) {
    return 'Шаг $n из $total: $title';
  }

  @override
  String get phoneStepPayShow => 'Покажите код платежа';

  @override
  String get phoneStepPayScan => 'Отсканируйте ответ';

  @override
  String get phoneStepPayFileSend => 'Отправьте файл';

  @override
  String get phoneStepPayFileReply => 'Откройте файл ответа';

  @override
  String get phoneStepRecvScan => 'Отсканируйте код плательщика';

  @override
  String get phoneStepRecvShow => 'Покажите ответ';

  @override
  String get phoneStepRecvFileOpen => 'Откройте файл платежа';

  @override
  String get phoneStepRecvFileReply => 'Отправьте файл ответа';

  @override
  String get phoneQrTitlePay => 'Оплатить лично';

  @override
  String get phoneQrTitleReceive => 'Получить лично';

  @override
  String phoneQrHidesIn(int seconds) {
    return 'Скроется через $seconds с';
  }

  @override
  String get phoneQrScanAnswer => 'Сканировать код ответа';

  @override
  String get phoneQrHelpTitle => 'Оплата лично';

  @override
  String get phoneQrDoneTitlePaid => 'Оплачено лично';

  @override
  String get phoneQrDoneTitleReceived => 'Получено лично';

  @override
  String phoneQrPaidWhen(String amount) {
    return '$amount будет оплачено, когда ответ будет прочитан.';
  }

  @override
  String get phoneQrShowMine => 'Показать код снова';

  @override
  String get phoneFileTitleReceive => 'Получить файлом';

  @override
  String get phoneFilePayCard => 'Файл платежа';

  @override
  String phoneFileMadeSub(String amount, String time) {
    return 'На $amount · создан $time';
  }

  @override
  String get phoneFileReplyCard => 'Файл ответа';

  @override
  String phoneFileReplySub(String amount, String time) {
    return 'Для платежа на $amount · создан $time';
  }

  @override
  String get phoneFileCopyText => 'Копировать текстом';

  @override
  String get phoneFileShare => 'Поделиться файлом';

  @override
  String get phoneFileShareReply => 'Поделиться ответом';

  @override
  String get phoneFileSendHint =>
      'Отправьте его в любом приложении. Получатель откроет его и пришлёт файл ответа.';

  @override
  String get phoneFileReplyHint =>
      'Отправьте его обратно тем же путём, каким он пришёл. Платёж пройдёт, когда плательщик его откроет.';

  @override
  String get phoneFileWhenReply => 'Когда придёт файл ответа';

  @override
  String get phoneFileOpenReplySub => 'Файл или вставленный текст';

  @override
  String phoneFileHeld(String amount) {
    return '$amount отложено до этого момента. Можно закрыть экран: платёж ждёт в разделе «Активность».';
  }

  @override
  String get phoneFileOpenIntro =>
      'Вам прислали файл платежа. Откройте его здесь, чтобы увидеть платёж и принять его.';

  @override
  String get phoneFileOpenFile => 'Открыть файл';

  @override
  String get phoneFileOpenFileSub => 'Из «Файлов» или другого приложения';

  @override
  String get phoneFilePasteText => 'Вставить текст';

  @override
  String get phoneFilePasteTextSub => 'Если пришёл сообщением';

  @override
  String get phoneFileOpenNote =>
      'Открыть файл — ещё не значит принять платёж. Сначала видно, от кого он и на какую сумму.';

  @override
  String get phoneAcceptTitle => 'Вам платят';

  @override
  String get phoneAcceptNote => 'Заметка';

  @override
  String get phoneAcceptHintQr =>
      'Примите платёж, затем покажите плательщику код ответа. Ничего не поступит, пока плательщик его не отсканирует.';

  @override
  String get phoneAcceptHintFile =>
      'Примите платёж, затем отправьте обратно файл ответа. Ничего не поступит, пока плательщик его не откроет.';

  @override
  String get phoneAcceptAccept => 'Принять';

  @override
  String get phoneAcceptNotNow => 'Не сейчас';

  @override
  String get phoneAboutProtocol => 'Платёжный протокол';

  @override
  String get phoneAboutWhatsNew => 'Что нового';

  @override
  String get phoneAboutHelpTitle => 'О приложении BT Wallet';

  @override
  String get phoneAboutHelp1 =>
      'Разработчик BT Wallet — BT Labs. Приложение работает на собственном движке LEPIC и отправляет платежи по протоколу epic1.';

  @override
  String get phoneAboutHelp2 =>
      'Ссылки на этой странице копируются, поэтому их можно открыть в браузере, которому вы доверяете.';

  @override
  String phoneAboutNotesTitle(String version) {
    return 'Что нового в версии $version';
  }

  @override
  String get phoneLinkScanSub => 'Отсканируйте QR-код на другом устройстве';

  @override
  String get phoneLinkShowSub => 'Другое устройство отсканирует его';

  @override
  String get phoneLinkPasteSub => 'Вставьте полученное приглашение';

  @override
  String get phoneContactsSearchHint => 'Поиск или вставка адреса';

  @override
  String get phoneContactsAtoZ => 'А–Я';

  @override
  String get phoneContactsNoPayments => 'Платежей пока нет';

  @override
  String phoneContactsAsks(String amount) {
    return 'Просит $amount';
  }

  @override
  String get phoneContactsFaces => 'Контакты';

  @override
  String get phoneContactPaired => 'Сопряжён · платежи запечатаны';

  @override
  String get phoneContactRequest => 'Запросить';

  @override
  String get phoneTabHome => 'Главная';

  @override
  String get phoneTabScan => 'Сканировать';

  @override
  String get phoneReview => 'Проверить';

  @override
  String get phoneLater => 'Позже';

  @override
  String get phoneHomeRecent => 'Недавние';

  @override
  String get phoneHomeSeeAll => 'Все';

  @override
  String phoneHomeArriving(String amount) {
    return '+$amount поступает';
  }

  @override
  String phoneHomeInSends(String amount) {
    return '$amount отправляется';
  }

  @override
  String phoneHomeSyncing(String percent) {
    return 'Синхронизация $percent%';
  }

  @override
  String get phoneHomeOffline => 'Не в сети';

  @override
  String phoneHomeInvoiceTitle(String name) {
    return 'Счёт от: $name';
  }

  @override
  String phoneHomeInvoiceBody(String amount) {
    return '$amount. Ничего не оплачивается, пока вы не одобрите.';
  }

  @override
  String get phoneHomeBalanceLastKnown => 'Доступно · последнее известное';

  @override
  String get phoneHomeBalanceSheetHint => 'Подробности баланса';

  @override
  String get phoneRecvTitle => 'Получить';

  @override
  String get phoneRecvHelpTitle => 'Получение';

  @override
  String get phoneRecvHelp1 =>
      'Поделитесь адресом или кодом этого кошелька. Любой, у кого он есть, может заплатить этому кошельку.';

  @override
  String get phoneRecvHelp2 =>
      '«Запросить сумму» создаёт код, который просит заданную сумму.';

  @override
  String get phoneRecvHelp3 =>
      '«Другие способы получить» нужны, когда плательщик не может использовать адрес этого кошелька.';

  @override
  String get phoneRecvListening => 'Ожидание платежей';

  @override
  String get phoneRecvAsk => 'Запросить сумму';

  @override
  String get phoneRecvAskLine => 'Плательщик видит сумму и её назначение';

  @override
  String get phoneRecvAskLineLink => 'Создаёт ссылку с запросом';

  @override
  String get phoneRecvOther => 'Другие способы приёма';

  @override
  String get phoneRecvOtherLine => 'Лично или файлом';

  @override
  String get phoneRecvOtherSheetLine =>
      'На случай, если плательщик не может использовать адрес этого кошелька.';

  @override
  String get phoneRecvInPersonLine =>
      'Отсканируйте код плательщика, затем покажите код ответа';

  @override
  String get phoneRecvFileLine =>
      'Откройте файл платежа или вставьте его текст';

  @override
  String get phoneRecvTorLine => 'Напрямую на это устройство, через Tor';

  @override
  String get phoneRecvOff => 'Выкл.';

  @override
  String get phoneRecvFromAnyone => 'От любого';

  @override
  String phoneRecvFromName(String name) {
    return 'От: $name';
  }

  @override
  String get phoneRecvWho => 'Кто платит?';

  @override
  String get phoneRecvAnyoneCode => 'Любой, по коду';

  @override
  String get phoneRecvAnyoneCodeLine =>
      'Плательщик сканирует код на этом экране';

  @override
  String get phoneRecvAnyoneFile => 'Любой, файлом';

  @override
  String get phoneRecvAnyoneFileLine =>
      'Сохраняет файл, который можно передать';

  @override
  String phoneRecvAskFor(String amount) {
    return 'Запросить $amount';
  }

  @override
  String phoneRecvCodeLead(String amount) {
    return 'Покажите этот код или поделитесь им. Кто его откроет, увидит запрос на $amount.';
  }

  @override
  String get phoneRecvWaitingPaid => 'Ожидает оплаты';

  @override
  String get phoneRecvViewPayment => 'Открыть платёж';

  @override
  String phoneRecvArrivalFrom(String name) {
    return 'от: $name';
  }

  @override
  String get phoneQrHoldHint =>
      'Наведите камеру другого устройства на этот код.';

  @override
  String get phoneQrReplyShowing =>
      'Платёж пройдёт, когда плательщик отсканирует код. Затем он появится в разделе «Активность».';

  @override
  String get phoneQrAimAnswer =>
      'Наведите камеру на код ответа на другом устройстве.';

  @override
  String get phoneSendSearchHint => 'Имя, адрес или ссылка';

  @override
  String get phoneSendNewToYou => 'Новый для вас';

  @override
  String phoneSendNotSavedPaid(Object date) {
    return 'Не сохранён · последний платёж $date';
  }

  @override
  String get phoneSendNoAddressSub => 'Оплатить лично или файлом';

  @override
  String get phoneSendNoAddressTitle => 'Оплата без адреса';

  @override
  String get phoneSendNoAddressBody =>
      'Платёж создаётся здесь, получатель отвечает на него, и всё готово. Его можно отменить, пока не вернулся ответ.';

  @override
  String get phoneSendInPerson => 'Лично';

  @override
  String get phoneSendInPersonSub => 'Покажите код устройству рядом';

  @override
  String get phoneSendWithFile => 'Файлом';

  @override
  String get phoneSendWithFileSub =>
      'Отправьте в любом приложении; получатель пришлёт файл в ответ';

  @override
  String get phoneSendAddContact => 'Сохранить как контакт';

  @override
  String get phoneSendAddressCheck =>
      'Сверьте первые и последние шесть символов с тем, кому платите.';

  @override
  String get phoneSendReviewTitle => 'Проверка';

  @override
  String get phoneSendMoreDetails => 'Подробнее';

  @override
  String phoneSendOver(Object amount) {
    return 'На $amount больше, чем можно отправить. Нажмите «Макс.», чтобы отправить всё.';
  }

  @override
  String phoneSendMaxNote(Object fee) {
    return 'Всё, что у вас есть, за вычетом комиссии $fee';
  }

  @override
  String get phoneSendViewPayment => 'Открыть платёж';

  @override
  String phoneSendOnItsWayTo(Object name) {
    return 'Идёт к получателю $name';
  }

  @override
  String get phoneSendTheirOffline => 'кошелёк получателя может быть не в сети';

  @override
  String get phoneSendTheirOnline => 'кошелёк получателя должен быть открыт';

  @override
  String get phoneTourOffer => 'Показать, как устроен кошелёк?';

  @override
  String get phoneQrDoneScanned => 'Получатель отсканировал этот код';

  @override
  String get phoneQrDoneAnswerRead => 'Ответ прочитан';

  @override
  String get phoneQrDoneCodeRead =>
      'Это устройство отсканировало код плательщика';

  @override
  String get phoneQrDoneAnswerSeen => 'Плательщик отсканировал код ответа';

  @override
  String get phoneQrDoneFinishes => 'Завершится само. Можно убрать устройство.';

  @override
  String get phoneProgWaitingAnswer => 'Ожидание ответа кошелька получателя';

  @override
  String phoneProgWaitingAnswerNamed(String name) {
    return 'Ожидание ответа кошелька получателя $name';
  }

  @override
  String get phoneContactsYouPaid => 'Вы заплатили';

  @override
  String get phoneContactsPaidYou => 'Вам заплатили';

  @override
  String phoneContactsArriving(int count) {
    return 'Платежей в пути: $count';
  }

  @override
  String get phoneContactsNow => 'Сейчас';

  @override
  String phoneContactsWaitingAnswer(String who) {
    return 'Ожидание ответа кошелька получателя $who';
  }

  @override
  String phoneProgAtTime(String time) {
    return 'в $time';
  }

  @override
  String get phoneSettingsFailover => 'Автопереключение узла';

  @override
  String get phoneSettingsModeNormalLine =>
      'Подключается напрямую к узлу, почтовым ящикам, Epicbox и другим сервисам';

  @override
  String get phoneSettingsModeTorLine => 'Всё идёт через Tor. Медленнее.';

  @override
  String get phoneSettingsModeNodeLine =>
      'Подключение только к узлу. Почтовые ящики, Epicbox, ссылки и проверка цен отключены.';

  @override
  String get phoneSettingsModeKillLine =>
      'Ничего не подключается. Платежи завершаются офлайн и публикуются с другого устройства.';

  @override
  String get phoneSettingsAdvIntro =>
      'Каждый переключатель показывает ещё одну часть кошелька на её месте. Сохранённое не меняется.';

  @override
  String get phoneSettingsAdvShows => 'Показать больше';

  @override
  String get phoneSettingsConfirmationsLine =>
      'Число блоков, после которого платёж можно тратить';

  @override
  String get phoneHelpSecStart => 'Начало работы';

  @override
  String get phoneHelpSecHow => 'Как работают платежи';

  @override
  String get phoneHelpSecNetwork => 'Сети и приватность';

  @override
  String get phoneHelpSecSafety => 'Безопасность';

  @override
  String get phoneHelpSecMaintenance => 'Обслуживание';

  @override
  String get phoneHelpSecTrouble => 'Если что-то не так';

  @override
  String get phoneRestoreTitle => 'Восстановить кошелёк';

  @override
  String phoneRestoreWordsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пока $count слова.',
      many: 'Пока $count слов.',
      few: 'Пока $count слова.',
      one: 'Пока $count слово.',
    );
    return '$_temp0 Во фразе восстановления 12, 15, 18, 21 или 24.';
  }

  @override
  String get phoneRestoreStartNote =>
      'Поиск монет начнётся с этого месяца. Если не уверены, выберите более ранний: поздний может пропустить монеты. Чем раньше месяц, тем дольше поиск.';

  @override
  String get phoneSendRouteEpicbox => 'Адрес Epicbox';

  @override
  String get phoneSendNoteLabel => 'Заметка';

  @override
  String phoneSendReviewHintOffline(String name) {
    return 'Кошелёк получателя $name может быть не в сети. Платёж завершится, когда кошелёк снова откроют.';
  }

  @override
  String get phoneSendHelpTitle => 'Как работает отправка';

  @override
  String get phoneSendHelpStep1 => 'Вы выбираете, кому и сколько';

  @override
  String get phoneSendHelpStep1Sub =>
      'Ничто не покидает этот кошелёк до проверки и ввода PIN-кода.';

  @override
  String get phoneSendHelpStep2 => 'Кошелёк получателя отвечает';

  @override
  String get phoneSendHelpStep2Sub =>
      'Для платежа нужны оба кошелька. Через Epicbox кошелёк получателя может ответить позже, когда его снова откроют.';

  @override
  String get phoneSendHelpStep3 => 'Сеть подтверждает его';

  @override
  String get phoneSendHelpStep3Sub =>
      'После нескольких подтверждений получатель сможет его потратить.';

  @override
  String get phoneProgArrived => 'Получено';

  @override
  String get phoneProgFinishesByItself =>
      'Завершится само. Можно закрыть этот экран.';

  @override
  String get phoneProgReadyToSpend => 'Можно тратить';

  @override
  String get phoneKitPickerSaveFailed => 'Не сохранено. Повторите.';

  @override
  String get phoneTxCancelledByUser =>
      'Монеты вернулись на баланс. Ничего не оплачено.';

  @override
  String get phoneTxCancelledIncoming =>
      'Если отправитель опубликует платёж позже, он всё равно поступит.';

  @override
  String get phoneHomeFirstPayment => 'Первый платёж';

  @override
  String get phoneHomeFirstPaymentHint => 'Появится здесь, когда поступит';

  @override
  String get deskOvRequest => 'Запросить';

  @override
  String get deskOvInMotion => 'В процессе';

  @override
  String deskOvSendTo(String name) {
    return 'Отправить: $name';
  }

  @override
  String get deskOvFieldHint => 'Введите имя, сумму, адрес или код платежа';

  @override
  String get deskOnbWelcomeFactAccount => 'Без регистрации';

  @override
  String get deskOnbWelcomeFactAccountText =>
      'Кошелёк работает без аккаунта, электронной почты и номера телефона.';

  @override
  String get deskOnbWelcomeFactLink => 'Оплата одной ссылкой';

  @override
  String get deskOnbWelcomeFactLinkText =>
      'Ссылки epic1 и Epicbox доставляют платежи; между сопряжёнными контактами они запечатаны.';

  @override
  String get deskOnbWelcomeFactNode => 'Свой узел, по желанию';

  @override
  String get deskOnbWelcomeFactNodeText =>
      'Кошелёк может запустить его на этом компьютере. Публичный узел тоже подходит.';

  @override
  String get deskOnbUnlockLead => 'Введите пароль, чтобы открыть этот кошелёк.';

  @override
  String get deskOvLast30 => 'Последние 30 дней';

  @override
  String get deskOvIn => 'поступило';

  @override
  String get deskOvOut => 'ушло';

  @override
  String deskSendSummaryTo(String name) {
    return 'кому: $name';
  }

  @override
  String get deskPairNameTitle => 'Имя, которое видно при сопряжении';

  @override
  String get deskPairNameDesc =>
      'Сопряжённый кошелёк показывает это имя рядом с запечатанными платежами и счетами. Оставьте поле пустым, чтобы выполнить сопряжение без имени.';

  @override
  String get deskPairNameField => 'Показываемое имя';

  @override
  String get deskSendPickSendTitle => 'Отправить контакту';

  @override
  String get deskSendPickSendDesc =>
      'Сопряжённые контакты получают запечатанный платёж. Остальным платёж идёт на сохранённый адрес.';

  @override
  String deskSendPickSendTo(String name) {
    return 'Отправить: $name';
  }

  @override
  String deskSendPickChooseName(String name) {
    return 'Выбрать: $name';
  }

  @override
  String get deskSendPickChoose => 'Выбрать';

  @override
  String get deskLicTitle => 'Тексты лицензий';

  @override
  String get deskLicDesc =>
      'BT Wallet и части, из которых он собран, каждая со своей лицензией. Откройте одну, чтобы прочитать её полностью.';

  @override
  String deskLicSearch(int count) {
    return 'Поиск по пакетам: $count';
  }

  @override
  String get deskLicNone => 'Ни в одном названии пакета этого нет.';

  @override
  String get deskSetLndMoveFrom => 'Откуда';

  @override
  String get deskSetLndMoveTo => 'Куда';

  @override
  String get deskSetLndMoveFree => 'Свободно там';

  @override
  String get deskSetLndMoveFreshNote =>
      '«Начать там заново» вместо этого загрузит блокчейн в новую папку с нуля.';

  @override
  String deskSetRecvEpboxOffSent(String time) {
    return 'Отправлен $time · ждёт ответа';
  }

  @override
  String get deskSetRecvEpboxOffNote =>
      'Платежи на старый адрес Epicbox ждут на сервере, пока он снова не будет включён.';

  @override
  String get deskSetRecvEpboxKeepOn => 'Не выключать';

  @override
  String get deskFinCardTitle => 'Завершить платёж';

  @override
  String get deskFinCardLead =>
      'Откройте файл ответа, который вернул получатель. Кошелёк завершит платёж и опубликует его в сети.';

  @override
  String get deskFinScanLink => 'Сканировать QR-код ответа';

  @override
  String get deskFinPasteLink => 'Вставить как текст';

  @override
  String get deskFinPasteEmpty => 'Нечего вставить: сначала скопируйте ответ';

  @override
  String get deskSetLnodePortsHint =>
      '«Сохранить» станет доступно, когда порт изменится.';

  @override
  String get deskSendPickKeyMove => 'Выбор';

  @override
  String get deskSendPickKeySend => 'Отправить выбранному';

  @override
  String get deskSendPickKeyTake => 'Взять выбранный';

  @override
  String get deskLicEmpty => 'В этой сборке нет текстов лицензий.';

  @override
  String get deskLicKeyOpen => 'Открыть пакет';

  @override
  String get deskOnbKeyNextCreate => 'Следующее поле, затем создать';

  @override
  String get deskOnbKeyNextRestore => 'Следующее поле, затем восстановить';

  @override
  String get deskOnbKeyNextSet => 'Следующее поле, затем задать';

  @override
  String get deskOnbKeyNextImport => 'Следующее поле, затем импорт';

  @override
  String get errorCancelledOnRelay =>
      'Вторая сторона отменила этот платёж, поэтому он отменён и здесь.';

  @override
  String get phoneSendMaxNoteNoFee =>
      'Всё, что у вас есть, за вычетом комиссии';

  @override
  String get phoneSendReviewHintOfflineNoName =>
      'Кошелёк получателя может быть не в сети. Платёж завершится, когда кошелёк снова откроют.';

  @override
  String get phoneRestoreUseHeight => 'Указать высоту блока вместо месяца';

  @override
  String get phoneRestoreUseMonth => 'Выбрать месяц вместо высоты блока';

  @override
  String phonePairUnnamedShort(String code) {
    return 'Кошелёк $code';
  }

  @override
  String phonePairSeenAsEmptyShows(String label) {
    return 'Если оставить пустым, контакт увидит $label.';
  }

  @override
  String get phoneBalanceAvailableNow => 'Доступно сейчас';

  @override
  String get phoneBalanceArriving => 'Поступает';

  @override
  String phoneBalanceChangeNote(int target) {
    return 'Платёж использует монеты целиком. Остаток вернётся на баланс, когда после попадания платежа в блок подтверждений станет $target: примерно через $target мин. Если платёж отменён, вернётся вся сумма.';
  }

  @override
  String get deskRecvAskOpen => 'Запросить сумму';

  @override
  String get deskRecvAskAmount => 'Сумма';

  @override
  String get deskRecvAskNote => 'Заметка';

  @override
  String get deskRecvAskHint =>
      'Теперь код содержит адрес этого кошелька и эту сумму. Тот, кто отсканирует или вставит код, заплатит этому кошельку как обычно, с уже указанной суммой.';

  @override
  String get deskRecvAskCopy => 'Копировать ссылку';

  @override
  String get deskRecvAskClose => 'Назад к адресу';

  @override
  String get phoneRecvAnyoneAddress => 'Любой, по этому адресу';

  @override
  String get phoneRecvAnyoneAddressLine =>
      'Код с адресом этого кошелька и суммой';

  @override
  String phoneRecvLinkLead(String amount) {
    return 'Покажите этот код или поделитесь ссылкой. Тот, кто отсканирует код или вставит ссылку, заплатит этому кошельку как обычно, с уже указанной суммой $amount.';
  }

  @override
  String get phoneRecvLinkQrLabel =>
      'Адрес этого кошелька с суммой в виде QR-кода';

  @override
  String get announcementsTitle => 'Объявления';

  @override
  String get announcementsHint =>
      'Короткие сообщения от BT Labs между выпусками, подписанные BT Labs. Выключено: кошелёк их не запрашивает.';

  @override
  String get announcementDismiss => 'Скрыть';

  @override
  String get announcementOpensInBrowser => 'открывается в браузере';

  @override
  String get deskSetGrpAnnouncements => 'От BT Labs';

  @override
  String get deskSetSynAnnouncements =>
      'объявления, новости, сообщения, уведомления, bt labs';

  @override
  String get deskE1ErrCodeWrongNetwork => 'Этот код для другой сети.';

  @override
  String get deskE1ErrNotInPerson =>
      'Этот кошелёк не может оплатить или проверить этот код.';

  @override
  String get pairRefusesInvoices =>
      'Кошелёк этого контакта не оплачивает счета.';

  @override
  String pairRefusesInvoicesTitle(String name) {
    return 'Кошелёк контакта $name не оплачивает счета.';
  }

  @override
  String get pairRefusesInvoicesBody =>
      'Ничего не отправлено. Попросите вместо этого оплатить на адрес этого кошелька.';

  @override
  String get pairNotVerified => 'Этот контакт ещё не проверен.';

  @override
  String pairNotVerifiedTitle(String name) {
    return 'Контакт $name ещё не проверен.';
  }

  @override
  String get pairNotVerifiedBody =>
      'Ничего не отправлено. Счета отправляются только между проверенными контактами. Сначала проверьте друг друга.';

  @override
  String reqSealedNotVerified(String name) {
    return 'Контакт $name не проверен. Проверьте его, чтобы убедиться, что счёт действительно от контакта $name.';
  }

  @override
  String get deskInvIssuerFailed =>
      'Счёт не отправлен. Ничего не изменилось; попробуйте ещё раз.';

  @override
  String get deskKitQrEnlarge => 'Увеличить QR-код';

  @override
  String get deskKitQrCode => 'QR-код';

  @override
  String get deskConJoinButton => 'Открыть адресную книгу';

  @override
  String get deskConJoinDesc =>
      'Введите пароль другого кошелька, который использует адресную книгу.';

  @override
  String get deskConJoinWallet => 'Кошелёк';

  @override
  String get deskConJoinPassword => 'Пароль';

  @override
  String get deskConJoinDone => 'Адресная книга открыта';

  @override
  String deskHomeSendTo(String amount, String name) {
    return 'Отправить $amount: $name';
  }

  @override
  String deskHomeSendAmount(String amount) {
    return 'Отправить $amount';
  }

  @override
  String get deskHomeSendOnly => 'Отправить';

  @override
  String deskHomeRequestFrom(String amount, String name) {
    return 'Запросить $amount: $name';
  }

  @override
  String deskHomeRequestAmount(String amount) {
    return 'Запросить $amount';
  }

  @override
  String deskHomeRequestName(String name) {
    return 'Запросить: $name';
  }

  @override
  String get deskHomeRequestOnly => 'Запросить';

  @override
  String deskHomeMaxAmount(String amount) {
    return '$amount (макс.)';
  }

  @override
  String get deskHomeMaxWord => 'макс.';

  @override
  String get deskHomeOpenCode => 'Открыть этот код в «Отправить»';

  @override
  String deskHomeNoMatch(String text) {
    return 'Нет контакта или адреса, подходящего под «$text»';
  }

  @override
  String deskHomeOver(String spendable) {
    return 'Больше доступного ($spendable)';
  }

  @override
  String deskHomeFee(String fee, String after) {
    return 'Комиссия $fee · Баланс после: $after';
  }

  @override
  String deskHomeMessage(String text) {
    return 'Сообщение: $text';
  }

  @override
  String get deskHomeRequestsOff => 'Счета выключены.';

  @override
  String deskHomeNotPayer(String name) {
    return 'У контакта $name нет сопряжённого кошелька для запроса. Запрос откроется без плательщика.';
  }

  @override
  String get deskSysNoticeTitle => 'Платёж получен';

  @override
  String get deskSysNoticeOpen => 'Открыть';

  @override
  String get deskSetSystemNotices => 'Системные уведомления';

  @override
  String get deskSetSynSystemNotices =>
      'уведомления, оповещения, баннер, всплывающее, платёж получен, рабочий стол';

  @override
  String get deskE1PhSetLine => 'Ссылки, коды для личной оплаты и файлы';

  @override
  String get deskPaySentTitle => 'Платёж отправлен';

  @override
  String get deskPaySentBody =>
      'Он виден на «Главной» и в «Активности», пока не завершится.';

  @override
  String get deskPaySentWaiting => 'Ожидание кошелька получателя';

  @override
  String get deskPaySentPosted => 'Опубликовано в сети, ждёт блока';

  @override
  String deskPairDomainChecking(String domain) {
    return 'Проверка $domain…';
  }

  @override
  String deskPairDomainVerifiedBody(String name, String domain) {
    return '$domain подтверждает, что это кошелёк контакта $name. Сравнивать слова не нужно.';
  }

  @override
  String deskPairVerifiedByDomain(String domain) {
    return 'Проверено через $domain';
  }

  @override
  String get deskBarPublicNode => 'Публичный узел';

  @override
  String get deskNodeUsingPublic => 'Через публичный узел';

  @override
  String deskNodeTipCatchingUp(String host) {
    return 'Через $host · локальный узел догоняет сеть';
  }

  @override
  String deskNodeTipNotSyncing(String host) {
    return 'Через $host · локальный узел не синхронизируется';
  }

  @override
  String get deskNodeCatchingUp => 'локальный узел догоняет сеть';

  @override
  String deskNodeCatchingUpPct(String percent) {
    return 'локальный узел догоняет сеть: $percent';
  }

  @override
  String get deskNodeCatchingUpNote =>
      'Локальный узел догоняет сеть. Кошелёк сам вернётся к нему после синхронизации.';

  @override
  String deskNodeCatchingUpNotePct(String percent) {
    return 'Локальный узел догоняет сеть: $percent. Кошелёк сам вернётся к нему после синхронизации.';
  }

  @override
  String get deskNodeNotSyncing => 'Локальный узел не синхронизируется';

  @override
  String deskNodeNotSyncingNote(int minutes) {
    return 'Локальный узел не синхронизируется: нет прогресса уже $minutes мин. Перезапуск часто помогает.';
  }

  @override
  String deskSetLnodeNotSyncingText(int minutes) {
    return 'Нет прогресса уже $minutes мин. Перезапуск часто помогает.';
  }

  @override
  String get deskNodeRestart => 'Перезапустить узел';

  @override
  String get deskNodeMarkerNotSyncing => 'не синхронизируется';

  @override
  String deskPairDomainCheckingNote(String domain) {
    return 'Если $domain подтвердит этот кошелёк, сравнивать слова не нужно.';
  }

  @override
  String deskPairDomainRefused(String domain) {
    return '$domain не подтверждает этот кошелёк.';
  }

  @override
  String get deskRecvCopyEpic1 => 'Копировать адрес epic1';

  @override
  String get deskE1FromLink => 'Из ссылки';

  @override
  String deskE1SendLinkAsks(String amount) {
    return 'Ссылка запрашивает $amount';
  }

  @override
  String get deskE1PaymentLink => 'Платёжная ссылка';

  @override
  String get deskE1RequestLink => 'Ссылка-запрос';

  @override
  String get deskRecvRequestQrLabel => 'QR-код ссылки-запроса';

  @override
  String get deskRecvInvoiceLine => 'Сопряжённому контакту';

  @override
  String get deskRecvAskHelper =>
      'Заполняет экран отправки у плательщика. Плательщик может изменить оба поля.';

  @override
  String get deskRecvClearRequestSem => 'Очистить сумму и сообщение';

  @override
  String get deskRecvQrPayment => 'платёжная ссылка';

  @override
  String get deskRecvQrRequest => 'ссылка-запрос';

  @override
  String get deskE1AddrChangedPhTitle => 'Адрес epic1 изменился';

  @override
  String get deskE1AddrChangedText =>
      'Ссылки и коды, отправленные до этого обновления, больше не работают. Поделитесь адресом заново.';

  @override
  String get deskMbTitle => 'Почтовые ящики';

  @override
  String get deskMbHelpSem => 'О почтовых ящиках';

  @override
  String get deskMbFieldLabel => 'Почтовый ящик';

  @override
  String get deskMbReadsAll => 'Этот кошелёк читает каждый ящик из списка.';

  @override
  String get deskMbProbeTls => 'Защищённое соединение';

  @override
  String get deskMbProbeGreeting => 'Приветствие Epicmail';

  @override
  String get deskMbProbePush => 'Push';

  @override
  String get deskMbProbeOk => 'OK';

  @override
  String get deskMbProbeNoAnswer => 'Нет ответа';

  @override
  String get deskMbProbeNotOffered => 'Не поддерживается';

  @override
  String get deskMbProbeNotChecked => 'Не проверено';

  @override
  String deskMbProbeLine(String step, String result) {
    return '$step: $result';
  }

  @override
  String deskMbProbeFailedTitle(String host) {
    return 'Ящик $host не прошёл проверку';
  }

  @override
  String get deskMbProbeFailedText =>
      'Его всё равно можно добавить. Состояние видно в списке.';

  @override
  String get deskMbAddAnyway => 'Всё равно добавить';

  @override
  String get deskMbStateOk => 'Подключён · push включён';

  @override
  String get deskMbStateNoPush => 'Подключён · без push';

  @override
  String deskMbStateDown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n сбоя',
      many: '$n сбоев',
      few: '$n сбоя',
      one: '$n сбой',
    );
    return 'Не отвечает · $_temp0';
  }

  @override
  String get deskMbStateConnecting => 'Подключение…';

  @override
  String deskMbLastSuccess(String when) {
    return 'Успешно прочитан $when';
  }

  @override
  String deskMbLastSuccessBy(String operator, String when) {
    return '$operator · Успешно прочитан $when';
  }

  @override
  String get deskMbNoSuccessYet => 'Ещё ни разу не прочитан';

  @override
  String get deskMbNotAnAddress =>
      'Это не адрес ящика. Укажите хост или хост:порт.';

  @override
  String get deskMbRefusedLocal =>
      'Не добавлен: ящик с локальным или частным адресом недоступен другим кошелькам.';

  @override
  String get deskMbFull => 'Список заполнен. Сначала удалите один ящик.';

  @override
  String get deskMbLastDefaultTitle => 'Удалить последний ящик по умолчанию?';

  @override
  String get deskMbLastDefaultText =>
      'Без ящика по умолчанию этому кошельку смогут платить только кошельки, в списке которых есть один из его ящиков. Оплата по ссылке epic1 тогда запросит ящик получателя.';

  @override
  String get deskMbNoneReachableTitle => 'Нет доступных почтовых ящиков';

  @override
  String get deskMbNoneReachableText =>
      'Платежи и сообщения ждут, пока один из ящиков не ответит.';

  @override
  String get deskMbHelp1 =>
      'Почтовый ящик — это сервер, который хранит платежи и сообщения, пока этот кошелёк их не прочитает.';

  @override
  String get deskMbHelp2 =>
      'Кошелёк сам выбирает из этого списка. Двум кошелькам нужен один общий ящик, чтобы связаться друг с другом.';

  @override
  String get deskMbHelp3 =>
      'Ящик, который перестал отвечать, остаётся в списке. Тем временем почту доставляют другие ящики.';

  @override
  String get deskMbHelp4 =>
      'Без push: ящик не предложил сообщать кошельку о новой почте. Кошелёк повторит запрос позже.';

  @override
  String get deskMbHelp5 => 'У старого адреса Epicbox своя настройка сервера.';

  @override
  String get deskRecvNoMailbox => 'Нет доступных почтовых ящиков.';

  @override
  String get deskNsmTitle => 'Нет общего почтового ящика';

  @override
  String get deskNsmBody =>
      'Ничего не отправлено. В списке этого кошелька нет ящика по умолчанию. Плательщику и получателю нужен один общий ящик.';

  @override
  String get deskNsmFieldLabel => 'Ящик получателя';

  @override
  String get deskNsmFieldHint => 'хост или хост:порт';

  @override
  String get deskNsmFieldHelp =>
      'Он будет добавлен в список ящиков этого кошелька.';

  @override
  String get deskNsmDefaults => 'Ящики по умолчанию';

  @override
  String get deskNsmAddAndPay => 'Добавить и оплатить';

  @override
  String get deskNsmAddAnywayAndPay => 'Всё равно добавить и оплатить';

  @override
  String get deskMbStateNoMux => 'Без push · не используется';

  @override
  String get deskE1ErrOlderVersion =>
      'Создано более старой версией приложения и больше не читается. Используйте старый адрес Epicbox либо адрес или ссылку epic1 из обновлённого приложения.';

  @override
  String deskErrNotDeliveredRefused(String relay) {
    return 'Не доставлено: $relay не принял платёж. Платёж ждёт в «Активности»; отмените его там, чтобы освободить монеты.';
  }

  @override
  String deskErrRelayRefused(String relay) {
    return '$relay не принял платёж.';
  }

  @override
  String get deskInvNoticeSendDeclined =>
      'Монеты вернулись на баланс. Получатель отклонил платёж.';

  @override
  String get deskInvNoticePaymentRefused =>
      'Входящий платёж не принят: в этом кошельке слишком много платежей ждут отправителей. Его можно отправить снова, когда часть из них завершится.';

  @override
  String get deskInvNoticePaymentRefusedSender =>
      'Входящий платёж не принят: слишком много платежей от того же отправителя ждут этого отправителя. Его можно отправить снова, когда часть из них завершится.';

  @override
  String deskInvNoticePaymentRefusedFrom(String who) {
    return 'Платёж от отправителя $who не принят: в этом кошельке слишком много платежей ждут отправителей. Его можно отправить снова, когда часть из них завершится.';
  }

  @override
  String deskInvNoticePaymentRefusedSenderFrom(String who) {
    return 'Платёж от отправителя $who не принят: слишком много платежей от этого отправителя ждут самого отправителя. Его можно отправить снова, когда часть из них завершится.';
  }

  @override
  String deskMbCount(int n) {
    return 'Почтовых ящиков: $n';
  }

  @override
  String get deskFinPostedBeforeText =>
      'Этот платёж уже был завершён и опубликован ранее. Повторно ничего не отправлено. Следите за ним в «Активности».';

  @override
  String deskImpSignedBeforeText(String file) {
    return 'Этот файл платежа уже был подписан. Тот же ответ сохранён снова как $file. Верните его отправителю, если у отправителя его ещё нет.';
  }

  @override
  String deskTfSignedBefore(String path) {
    return 'Уже подписано ранее. Файл ответа сохранён снова: $path';
  }

  @override
  String get deskCoTitle => 'Запрос оплаты';

  @override
  String deskCoRequestedBy(String domain) {
    return 'Запрос от $domain';
  }

  @override
  String get deskCoUnknownRequester => 'Отправитель запроса неизвестен';

  @override
  String get deskCoDomainChecked => 'Домен проверен';

  @override
  String deskCoApproveOnlyAt(String domain) {
    return 'Подтверждайте, только если вы сейчас оплачиваете на $domain.';
  }

  @override
  String get deskCoCaution =>
      'Этот запрос не доказывает, какой сайт его создал. Подтверждайте, только если вы сами начали эту оплату.';

  @override
  String get deskCoAmount => 'Сумма';

  @override
  String get deskCoNetworkFee => 'Комиссия сети';

  @override
  String deskCoExpiresIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Истекает примерно через $count минуты',
      many: 'Истекает примерно через $count минут',
      few: 'Истекает примерно через $count минуты',
      one: 'Истекает примерно через $count минуту',
    );
    return '$_temp0';
  }

  @override
  String deskCoAnswerGoesTo(String host) {
    return 'Ответ уйдёт на $host';
  }

  @override
  String get deskCoShopCompletes =>
      'Магазин завершит оплату. Теперь можно закрыть кошелёк.';

  @override
  String get deskCoApprove => 'Подтвердить';

  @override
  String get deskCoDecline => 'Отклонить';

  @override
  String deskCoChecking(String domain) {
    return 'Проверка $domain…';
  }

  @override
  String deskCoKeyChanged(String domain) {
    return '$domain подписал этот запрос новым ключом. Сайт мог сменить ключ, а мог кто-то выдать себя за него.';
  }

  @override
  String get deskCoKeyChangedConfirm => 'Подтвердить с новым ключом?';

  @override
  String deskCoKeyChangedConfirmBody(String domain) {
    return 'Подтверждайте, только если вы сейчас оплачиваете на $domain. Кошелёк запомнит новый ключ.';
  }

  @override
  String get deskCoExpired => 'Срок запроса истёк. Ничего не оплачено.';

  @override
  String get deskCoNotOpened => 'Запрос не открыт';

  @override
  String get deskCoWhyNoClaim =>
      'Ссылка должна указывать, какой сайт создал запрос. Эта не указывает. Ничего не оплачено.';

  @override
  String deskCoWhyNotChecked(String domain) {
    return 'Кошельку не удалось проверить $domain. Ничего не оплачено. Повторите попытку или попросите у магазина новую ссылку.';
  }

  @override
  String deskCoWhyFalseClaim(String domain) {
    return '$domain не подтвердил этот запрос. Возможно, кто-то выдаёт себя за этот сайт. Ничего не оплачено.';
  }

  @override
  String get deskCoWhyBadLink =>
      'Эта ссылка не является запросом оплаты, который кошелёк может прочитать. Ничего не оплачено.';

  @override
  String deskCoApproved(String domain) {
    return 'Подтверждено. Ждём, когда $domain завершит оплату.';
  }

  @override
  String get deskCoApprovedUnknown =>
      'Подтверждено. Ждём, когда магазин завершит оплату.';

  @override
  String deskCoReference(String code) {
    return 'Код $code';
  }

  @override
  String get deskCoRefusedTitle => 'Оплата отклонена';

  @override
  String get deskCoRefusedFinalized =>
      'Магазин уже принял другой ответ на этот заказ.';

  @override
  String get deskCoRefusedExpired =>
      'Срок запроса истёк до того, как магазин получил ответ.';

  @override
  String get deskCoRefusedSpent =>
      'Монеты этой оплаты уже потрачены в другом месте.';

  @override
  String get deskCoRefusedBad => 'Магазин не смог использовать этот ответ.';

  @override
  String get deskCoRefusedOther => 'Магазин отклонил оплату.';

  @override
  String get deskCoCancelFailed =>
      'Кошельку не удалось вернуть монеты. Попробуйте «Вернуть монеты» в разделе «Активность» или подождите: монеты вернутся на баланс, когда истечёт срок платежа.';

  @override
  String deskCoPaymentTo(String domain) {
    return 'Оплата $domain';
  }

  @override
  String get deskCoPaymentToUnknown =>
      'Оплата неизвестному отправителю запроса';

  @override
  String get txCheckoutMethod => 'Магазин';

  @override
  String get deskCoStatusWaiting => 'Ждёт магазин';

  @override
  String get deskCoStatusPosted => 'Опубликован магазином';

  @override
  String deskCoPosted(String domain) {
    return '$domain опубликовал платёж. Ждём, когда он попадёт в блок.';
  }

  @override
  String get deskCoPostedUnknown =>
      'Магазин опубликовал платёж. Ждём, когда он попадёт в блок.';

  @override
  String get deskCoStatusRefused => 'Отклонено';

  @override
  String get deskCoStatusExpired => 'Истёк срок';

  @override
  String get deskCoExpiredDetail =>
      'Монеты вернулись на баланс. Магазин не завершил оплату вовремя.';

  @override
  String get deskCoRefusedDetail =>
      'Монеты вернулись на баланс. Магазин отклонил оплату.';

  @override
  String get deskCoCancelPayment => 'Отменить платёж';

  @override
  String get deskCoCancelled => 'Ваша оплата отменена. Ничего не оплачено.';

  @override
  String get deskCoTorOnly =>
      'Магазин недоступен, пока кошелёк использует только Tor. «Вернуть монеты» сразу освобождает средства за комиссию сети, иначе они вернутся, когда истечёт срок платежа.';

  @override
  String get deskCoRefusedCancelled => 'Магазин отменил этот запрос.';

  @override
  String get phoneHomeShowPrice => 'Показать цену 1 EPIC';

  @override
  String get phoneHomeShowValue => 'Показать стоимость баланса';

  @override
  String get deskConBtLabsNote => 'BT Labs, создатели этого кошелька.';

  @override
  String get deskOvEmptyHintEpic1 =>
      'Поделитесь адресом epic1, чтобы получить первые EPIC.';

  @override
  String deskKitPasswordShow(String keys) {
    return 'Показать пароль ($keys)';
  }

  @override
  String deskKitPasswordHide(String keys) {
    return 'Скрыть пароль ($keys)';
  }

  @override
  String get deskRecvCodeSwitch => 'Показанный адрес';

  @override
  String get phoneRecvOtherCodeLine => 'Показать его QR-код';

  @override
  String get deskSetAcctPayPassword => 'Запрашивать пароль при платежах';

  @override
  String get deskSetAcctPayPasswordHint =>
      'Перед каждой отправкой и оплатой. Только этот кошелёк.';

  @override
  String get deskSetAcctPayOffTitle => 'Платить без пароля?';

  @override
  String get deskSetAcctPayOffBody =>
      'Любой за этим компьютером, пока кошелёк разблокирован, сможет отправить ваши EPIC. Для разблокировки пароль по-прежнему нужен.';

  @override
  String get deskSetAcctPayOffKeep => 'Оставить запрос';

  @override
  String get deskSetAcctPayOffConfirm => 'Отключить';

  @override
  String get phoneSettingsPayPin => 'Запрашивать PIN-код при платежах';

  @override
  String get phoneSettingsPayPassphrase => 'Запрашивать пароль при платежах';

  @override
  String get phoneSettingsPayPinLine => 'Перед каждой отправкой и оплатой';

  @override
  String get phoneSettingsPayOffTitle => 'Платить без PIN-кода?';

  @override
  String get phoneSettingsPayOffTitlePassphrase => 'Платить без пароля?';

  @override
  String get phoneSettingsPayOffBody =>
      'Платежи отправляются без PIN-кода. Для разблокировки он по-прежнему нужен.';

  @override
  String get phoneSettingsPayOffBodyPassphrase =>
      'Платежи отправляются без пароля. Для разблокировки он по-прежнему нужен.';

  @override
  String get phoneSettingsPayOffKeep => 'Оставить запрос';

  @override
  String get phoneSettingsPayOffConfirm => 'Отключить';

  @override
  String get phoneSettingsPayOffPinReason =>
      'Введите PIN-код, чтобы больше не запрашивать его при платежах.';

  @override
  String get phoneSettingsPayOffPassphraseReason =>
      'Введите пароль, чтобы больше не запрашивать его при платежах.';

  @override
  String get deskSetSynPayPassword =>
      'пин, пароль, подтвердить, отправить, оплатить, одобрить, без пароля';

  @override
  String deskInvPayerApproveTextNoPassword(String total) {
    return 'Из этого кошелька уйдёт $total EPIC.';
  }

  @override
  String get linkSetupTitle => 'Связать с другим устройством';

  @override
  String get linkSetupSub => 'Использовать здесь кошелёк с другого устройства';

  @override
  String get linkSetupLead =>
      'Один и тот же кошелёк на двух устройствах, например на телефоне и компьютере. Платите с любого из них. Оба показывают каждый платёж.';

  @override
  String get linkSetupLimit => 'Связать можно два устройства: это и ещё одно.';

  @override
  String get linkSetupStepsTitle => 'Шаги';

  @override
  String get linkSetupStepPhrase =>
      'Ввести фразу восстановления кошелька с другого устройства';

  @override
  String get linkSetupStepLink => 'Соединить два устройства по QR-коду';

  @override
  String get linkSetupPhraseLead =>
      'Это тот же кошелёк, поэтому он открывается той же фразой восстановления. Другое устройство показывает фразу в Настройках.';

  @override
  String get linkSetupLater => 'Связать позже';

  @override
  String devicesLinkedTo(String name) {
    return 'Связан с: $name';
  }

  @override
  String get devicesExampleDrawing =>
      'На компьютере кошельки «Сбережения» и «Расходы». На телефоне только «Расходы». «Расходы» связаны между ними.';

  @override
  String get devicesExampleDesktop => 'Компьютер';

  @override
  String get devicesExamplePhone => 'Телефон';

  @override
  String get devicesExampleSavings => 'Сбережения';

  @override
  String get devicesExampleSpending => 'Расходы';

  @override
  String get devicesExampleNotLinked => 'Не связан';

  @override
  String get devicesExampleNotHere => '«Сбережений» здесь нет';

  @override
  String get devicesExampleLinked => 'Связан';

  @override
  String get deskLinkSetupStepPassword => 'Выбрать пароль для этого компьютера';

  @override
  String get deskLinkSetupPasswordLead =>
      'Он открывает этот кошелёк на этом компьютере.';

  @override
  String get deskLinkSetupStepLink => 'Связь';

  @override
  String get phoneLinkSetupStepPin => 'Выбрать PIN для этого устройства';

  @override
  String get phoneLinkSetupPinNote =>
      'Он открывает этот кошелёк на этом устройстве.';

  @override
  String get sendWaitNotificationTitle => 'Завершение платежа';

  @override
  String get sendWaitNotificationText => 'Ожидание ответа кошелька получателя.';

  @override
  String get sendWaitNotificationChannel => 'Ожидание платежей';

  @override
  String get receiveWatchNotificationTitle => 'Ожидание платежа';

  @override
  String get receiveWatchNotificationText =>
      'Проверяет входящие платежи до 15 минут.';

  @override
  String get holdNotificationStop => 'Остановить';

  @override
  String get sendWaitingKeepOpen =>
      'Ожидание кошелька получателя. Не закрывайте приложение, пока он не подтвердит.';

  @override
  String get txDetailsCheckingAnswer => 'Проверка ответа получателя…';

  @override
  String get txDetailsAnswerCame =>
      'Кошелёк получателя ответил. Платёж проводится, поэтому его нельзя отменить.';

  @override
  String get txDetailsMailboxNotRead =>
      'Не удалось прочитать почтовый ящик. Ответ может быть ещё там.';

  @override
  String get deskErrInputsReorged =>
      'Недавний блок в сети был заменён. Ваш платёж пройдёт, когда его снова подтвердят, обычно в течение нескольких минут.';

  @override
  String phoneChangeInMinutes(int minutes) {
    return 'Доступно примерно через $minutes мин';
  }

  @override
  String phoneChangeAmountInMinutes(String amount, int minutes) {
    return '$amount будут доступны примерно через $minutes мин';
  }

  @override
  String get phoneTxCancelsAtBlock => 'Отменится на блоке';

  @override
  String get phoneTxCoinsUsed => 'Списано с баланса';

  @override
  String get phoneTxReturnedToBalance => 'Вернулось на баланс';

  @override
  String deskOvAvailableIn(String amount, int minutes) {
    return '$amount доступно примерно через $minutes мин';
  }

  @override
  String deskSendAvailableIn(String amount, int minutes) {
    return '$amount EPIC можно будет отправить примерно через $minutes мин.';
  }

  @override
  String deskSendAvailableInHidden(int minutes) {
    return 'Часть баланса можно будет отправить примерно через $minutes мин.';
  }

  @override
  String get deskTxFactCoinsUsed => 'Списано с баланса';

  @override
  String get deskTxFactReturned => 'Вернулось на баланс';

  @override
  String get deskTxNowCancelledSend =>
      'Монеты вернулись на баланс. Ничего не оплачено.';

  @override
  String get deskTxStatusCancelledReturned => 'Отменён · монеты вернулись';

  @override
  String get deskInvNoticeSendDeclinedTitle => 'Получатель отклонил платёж';

  @override
  String deskInvNoticeSendDeclinedNote(String note) {
    return 'Заметка получателя: «$note». Монеты вернулись на баланс.';
  }

  @override
  String get phoneStepPaidScan => 'Отсканируйте код счёта';

  @override
  String get phoneQrDonePayerScanned => 'Плательщик отсканировал этот код';

  @override
  String get phoneQrDoneRequestRead => 'Это устройство отсканировало код счёта';

  @override
  String get phoneQrDoneRecipientScanned =>
      'Получатель отсканировал код ответа';

  @override
  String get phoneStepRequestShow => 'Покажите код счёта';

  @override
  String get deskSetCurrencyHint =>
      'Валюта для стоимости и для цены EPIC. Избранные валюты стоят вверху списка и на странице цены EPIC.';

  @override
  String get deskSetShowPricesHint =>
      'Показывает стоимость в выбранной валюте под суммами и цену EPIC в строке состояния. Цены собирает и подписывает BT Labs. Кошелёк загружает один список для всех валют.';

  @override
  String get deskBarNoPrice => 'Нет цены';

  @override
  String get deskCurKeyMove => 'Перейти';

  @override
  String get deskCurKeyChoose => 'Выбрать';

  @override
  String get deskCurKeyClose => 'Закрыть';

  @override
  String get deskPriceKeyRead => 'Читать график';

  @override
  String deskPriceMarkets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рынка',
      many: '$count рынков',
      few: '$count рынка',
      one: '$count рынок',
    );
    return '$_temp0';
  }

  @override
  String get deskCurSearchLabel => 'Поиск валют';

  @override
  String get deskSetSynCurrency =>
      'валюта, фиат, деньги, курс, доллар, евро, фунт, иена, рубль, биткоин';

  @override
  String get deskSetSynShowPrices => 'цена, стоимость, курс, фиат';

  @override
  String get deskRestoreAddrText =>
      'Новый адрес Epicbox. Обновите его, где сохранили.';

  @override
  String get deskRestoreAddrLink => 'Показать';

  @override
  String deskOvWaitingAnswer(String amount) {
    return '$amount ждут ответа';
  }

  @override
  String deskOvWaitingBlock(String amount) {
    return '$amount ждут блока';
  }

  @override
  String phoneChangeWaitingFor(String name) {
    return 'Ждёт ответа от $name';
  }

  @override
  String phoneChangeAmountWaitingFor(String amount, String name) {
    return '$amount ждут ответа от $name';
  }

  @override
  String get phoneChangeWaitingAnswer => 'Ждёт ответа';

  @override
  String phoneChangeAmountWaitingAnswer(String amount) {
    return '$amount ждут ответа';
  }

  @override
  String phoneChangeWaitingAnswers(int count) {
    return 'Ждёт ответов: $count';
  }

  @override
  String phoneChangeAmountWaitingAnswers(String amount, int count) {
    return '$amount ждут ответов: $count';
  }

  @override
  String get phoneChangeWaitingBlock => 'Ждёт блока';

  @override
  String phoneChangeAmountWaitingBlock(String amount) {
    return '$amount ждут блока';
  }

  @override
  String deskErrNodeAnswered(String answer) {
    return 'Ответ узла: $answer';
  }

  @override
  String get deskFinPosting => 'Платёж публикуется';

  @override
  String get deskFinPostingText =>
      'Платёж завершён. Узел его ещё не принял. Следите за ним в «Активности».';

  @override
  String deskInvPaySaysPosted(String name) {
    return '$name сообщает о публикации';
  }

  @override
  String get phoneProgWaitingPost =>
      'Ожидание, пока отправитель запроса опубликует платёж';

  @override
  String phoneProgWaitingPostNamed(String name) {
    return 'Ожидание, пока $name опубликует платёж';
  }

  @override
  String get deskSetRowPostWayHint =>
      '«Сначала тихо» передаёт его от узла к узлу; «Сразу» объявляет его немедленно.';

  @override
  String get deskSetRowPostWayInfo =>
      '«Сначала тихо» скрывает, с какого узла начался платёж.';

  @override
  String get deskSetSynPostWay =>
      'dandelion, stem, fluff, broadcast, relay, приватность, публикация, трансляция, распространение';

  @override
  String get deskCoCoinsBackAtExpiry =>
      'Если не вернуть монеты, они вернутся на баланс, когда истечёт срок платежа.';

  @override
  String get firstPaymentReceived => 'Платёж получен';

  @override
  String get paymentSent => 'Платёж отправлен';

  @override
  String paymentAmountTo(String amount, String name) {
    return '$amount получателю $name';
  }

  @override
  String get paymentApproveTitle => 'Подтвердите платёж';

  @override
  String get settingsPaymentAnimations => 'Анимация платежей';

  @override
  String get settingsPaymentSound => 'Звук';

  @override
  String get settingsPaymentHaptics => 'Вибрация';

  @override
  String get screenLockTitle => 'Подтвердите, что это вы';

  @override
  String get screenLockFailed =>
      'Блокировка экрана не ответила. Попробуйте ещё раз.';

  @override
  String get screenLockShowPhrase => 'Показать фразу восстановления';

  @override
  String get screenLockDelete => 'Удалить этот кошелёк';

  @override
  String get setPinTitle => 'Задайте PIN-код';

  @override
  String get setPinNewTitle => 'Новый PIN-код';

  @override
  String get setPinHint =>
      'Шесть цифр, чтобы открывать кошелёк и подтверждать платежи на этом телефоне.';

  @override
  String get setPinBiometrics => 'В следующий раз использовать биометрию';

  @override
  String setPinBiometricsNamed(String name) {
    return 'В следующий раз использовать $name';
  }

  @override
  String get unlockRestoreTitle => 'Восстановите этот кошелёк';

  @override
  String get unlockRestoreBody =>
      'Введите фразу восстановления, чтобы открыть его на этом телефоне.';

  @override
  String get restorePhraseOther =>
      'Эти слова от другого кошелька. Введите фразу восстановления кошелька на этом телефоне.';

  @override
  String get welcomeName => 'Epic Wallet';

  @override
  String get welcomeLine => 'Приватные цифровые наличные.';

  @override
  String get welcomeCreate => 'Создать мой кошелёк';

  @override
  String get welcomeCreating => 'Создаётся ваш кошелёк';

  @override
  String get firstReceiveTitle => 'Ваш кошелёк готов';

  @override
  String get firstReceiveBody => 'Получите свой первый платёж.';

  @override
  String get firstReceiveHint =>
      'Попросите отправителя отсканировать этот код.';

  @override
  String get firstReceiveWaiting => 'Ожидание платежа';

  @override
  String get firstReceiveComing => 'Платёж поступает';

  @override
  String get firstReceiveGo => 'Перейти в кошелёк';

  @override
  String homeReceivedConfirming(String count, String target) {
    return 'Получено. Подтверждение $count из $target.';
  }

  @override
  String get setupTitle => 'Завершите настройку';

  @override
  String setupProgress(String done, String total) {
    return 'Завершите настройку, $done из $total';
  }

  @override
  String get setupPhrase => 'Сохраните фразу восстановления';

  @override
  String get setupPhraseLine =>
      '24 слова, которые открывают ваш кошелёк на любом телефоне.';

  @override
  String get deskMbNotEpicmail => 'На этом сервере нет Epicmail.';

  @override
  String get deskMbNoMatch => 'Подходящих ящиков нет.';

  @override
  String deskSlMovesAll(String server) {
    return 'Все кошельки на этом компьютере будут использовать $server.';
  }

  @override
  String get deskSignInTitle => 'Войти на этот сайт?';

  @override
  String get deskSignInAsks => 'Просит войти';

  @override
  String deskSignInSameAccount(String primary) {
    return 'Та же учётная запись, что у $primary';
  }

  @override
  String get deskSignInLead =>
      'Сайт получает ключ сайта ниже. Баланс и платежи он не видит.';

  @override
  String get deskSignInSiteKey => 'Ключ сайта';

  @override
  String get deskSignInKeyThisSite => 'Создан только для этого сайта';

  @override
  String deskSignInKeyFor(String primary) {
    return 'Создан для $primary';
  }

  @override
  String deskSignInFromQr(String site) {
    return 'Проверьте, что в браузере открыт сайт $site.';
  }

  @override
  String get deskSignInLocalDev => 'Локальный тестовый сайт';

  @override
  String get deskSignInChecking => 'Проверка запроса…';

  @override
  String get deskSignInAction => 'Войти';

  @override
  String get deskSignInSending => 'Вход…';

  @override
  String get deskSignInTryAgain => 'Повторить';

  @override
  String get deskSignInDone => 'Вход выполнен';

  @override
  String deskSignInDoneAt(String site) {
    return 'Вход выполнен: $site';
  }

  @override
  String get deskSignInBrowserFailed =>
      'Браузер не открылся. Начните заново на сайте.';

  @override
  String get deskSignInUnavailable => 'Вход недоступен в этом кошельке.';

  @override
  String get deskSignInErrBadLink => 'Эта ссылка для входа недействительна.';

  @override
  String get deskSignInErrExpired =>
      'Срок этого запроса на вход истёк. Начните заново на сайте.';

  @override
  String get deskSignInErrWrongNetwork =>
      'Этот запрос на вход относится к другой сети.';

  @override
  String deskSignInErrNotRelated(String site, String primary) {
    return '$site не связан с $primary. Ничего не отправлено.';
  }

  @override
  String get deskSignInErrNotRelatedPlain =>
      'Сайт не связан с учётной записью, которую запрашивает. Ничего не отправлено.';

  @override
  String deskSignInErrRelatedDown(String site, String primary) {
    return 'Не удалось проверить $site через $primary. Повторите попытку.';
  }

  @override
  String get deskSignInErrRelatedDownPlain =>
      'Не удалось проверить сайт. Повторите попытку.';

  @override
  String get deskSignInErrRefused =>
      'Сайт не принял вход. Начните заново на сайте.';

  @override
  String get deskSignInErrUnreachable =>
      'Сайт не ответил. Проверьте соединение и повторите попытку.';

  @override
  String get deskSignInSites => 'Сайты';

  @override
  String get deskSignInSitesLead => 'Сайты, на которые входил этот кошелёк.';

  @override
  String get deskSignInSitesEmpty =>
      'Сайтов пока нет. Сайт появится здесь после первого входа.';

  @override
  String get deskSignInSignedToday => 'Вход сегодня';

  @override
  String deskSignInSignedOn(String date) {
    return 'Вход $date';
  }

  @override
  String get deskSignInFirst => 'Первый вход';

  @override
  String get deskSignInLast => 'Последний вход';

  @override
  String get deskSignInRemove => 'Удалить сайт';

  @override
  String get deskSignInRemoveShort => 'Удалить';

  @override
  String get deskSignInRemoveNote =>
      'Удаление убирает сайт только из этого списка. Сайт хранит собственную запись и при следующем входе спросит снова.';

  @override
  String get deskSignInRemoved => 'Удалено';

  @override
  String deskSignInRemovedSite(String site) {
    return 'Удалено: $site';
  }

  @override
  String get deskSignInSitesHelpKey =>
      'Каждый сайт получает собственный ключ сайта. По ключам два сайта не определят, что они относятся к одному кошельку.';

  @override
  String get deskSignInSitesView => 'Открыть';

  @override
  String get deskSignInSitesSynonyms => 'вход, войти, логин, сайт, ключ сайта';

  @override
  String get deskSignInBrowserOff =>
      'Этот сайт принимает вход через браузер. В этом режиме сети браузер выключен.';
}
