// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'BT Wallet';

  @override
  String get commonCancel => 'Anuluj';

  @override
  String get commonClose => 'Zamknij';

  @override
  String get noticeLevelInfo => 'Informacja';

  @override
  String get noticeLevelSuccess => 'Gotowe';

  @override
  String get noticeLevelWarning => 'Ostrzeżenie';

  @override
  String get noticeLevelError => 'Błąd';

  @override
  String get commonContinue => 'Dalej';

  @override
  String get commonCopy => 'Kopiuj';

  @override
  String get commonDelete => 'Usuń';

  @override
  String get commonDone => 'Gotowe';

  @override
  String get commonError => 'Błąd';

  @override
  String get commonOk => 'OK';

  @override
  String get commonPaste => 'Wklej';

  @override
  String get commonRetry => 'Ponów';

  @override
  String get commonSave => 'Zapisz';

  @override
  String get commonShare => 'Udostępnij';

  @override
  String get commonUnknown => 'Nieznane';

  @override
  String get passwordShow => 'Pokaż hasło';

  @override
  String get passwordHide => 'Ukryj hasło';

  @override
  String get slateCopyTooltip => 'Kopiuj tekst płatności';

  @override
  String get slatePastedTitle => 'Wklejona płatność';

  @override
  String get slateCopyReply => 'Kopiuj odpowiedź';

  @override
  String get biometricPromptTitle => 'Odblokuj portfel';

  @override
  String get biometricPromptSubtitle => 'Potwierdź odciskiem palca lub twarzą';

  @override
  String get biometricPromptUsePin => 'Użyj kodu PIN';

  @override
  String get amountEnterExample => 'Wpisz kwotę, np. 1,5';

  @override
  String amountTooManyDecimals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Maksymalnie $count miejsca po przecinku',
      many: 'Maksymalnie $count miejsc po przecinku',
      few: 'Maksymalnie $count miejsca po przecinku',
      one: 'Maksymalnie $count miejsce po przecinku',
      zero: 'Tylko liczby całkowite',
    );
    return '$_temp0';
  }

  @override
  String dateWithTime(String date, String time) {
    return '$date, $time';
  }

  @override
  String get dateToday => 'Dzisiaj';

  @override
  String get dateYesterday => 'Wczoraj';

  @override
  String get txMiningReward => 'Nagroda za kopanie';

  @override
  String get txRestoredFunds => 'Przywrócono';

  @override
  String txSpokenLabelled(String label, String row) {
    return '$label, $row';
  }

  @override
  String get txLabel => 'Etykieta';

  @override
  String get txLabelAdd => 'Dodaj etykietę';

  @override
  String get txLabelEdit => 'Edytuj etykietę';

  @override
  String get txLabelHint => 'Dodaj etykietę';

  @override
  String get txLabelAddedNotice => 'Dodano etykietę';

  @override
  String get txLabelSavedNotice => 'Zapisano etykietę';

  @override
  String get txLabelRemovedNotice => 'Usunięto etykietę';

  @override
  String get txEditAdd => 'Dodaj szczegóły';

  @override
  String get txEditEdit => 'Edytuj szczegóły';

  @override
  String get txEditFrom => 'Od';

  @override
  String get txEditFromHint => 'Adres';

  @override
  String get txEditFromHelper => 'Niezweryfikowane. Tylko do ewidencji.';

  @override
  String get txMethodUnknown => 'Nieznana';

  @override
  String get txManualTag => 'Dodane przez ciebie';

  @override
  String txManualTip(String date) {
    return 'Dodane przez ciebie dnia $date. Nie pochodzi z łańcucha.';
  }

  @override
  String get txManualTipNoDate =>
      'Dodane przez ciebie. Nie pochodzi z łańcucha.';

  @override
  String txManualTipFrom(String date) {
    return 'Dodane przez ciebie dnia $date. Nie pochodzi z łańcucha, niezweryfikowane.';
  }

  @override
  String get txManualTipFromNoDate =>
      'Dodane przez ciebie. Nie pochodzi z łańcucha, niezweryfikowane.';

  @override
  String get txEditAddedNotice => 'Dodano szczegóły';

  @override
  String get txEditSavedNotice => 'Zapisano szczegóły';

  @override
  String get txEditRemovedNotice => 'Usunięto szczegóły';

  @override
  String get histConflictTitle => 'Szczegóły się różnią';

  @override
  String histConflictLead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Plik ma inne szczegóły dla $n płatności. Obecne zostają; wybierz te z pliku, aby je zastąpić.',
      many:
          'Plik ma inne szczegóły dla $n płatności. Obecne zostają; wybierz te z pliku, aby je zastąpić.',
      few:
          'Plik ma inne szczegóły dla $n płatności. Obecne zostają; wybierz te z pliku, aby je zastąpić.',
      one:
          'Plik ma inne szczegóły dla $n płatności. Obecne zostają; wybierz te z pliku, aby je zastąpić.',
    );
    return '$_temp0';
  }

  @override
  String get histConflictMine => 'Obecne';

  @override
  String get histConflictBackup => 'Plik';

  @override
  String get histConflictKeepAll => 'Zachowaj wszystkie obecne';

  @override
  String get histConflictImport => 'Importuj';

  @override
  String get histConflictEmpty => 'puste';

  @override
  String histImportedReplaced(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Zastąpiono szczegółów: $n. Pozostałe zachowano.',
      many: 'Zastąpiono szczegółów: $n. Pozostałe zachowano.',
      few: 'Zastąpiono szczegółów: $n. Pozostałe zachowano.',
      one: 'Zastąpiono szczegółów: $n. Pozostałe zachowano.',
    );
    return '$_temp0';
  }

  @override
  String get txOutgoingPayment => 'Płatność wychodząca';

  @override
  String get txIncomingPayment => 'Płatność przychodząca';

  @override
  String get txStatusWaitingRecipient => 'Czeka na odbiorcę';

  @override
  String get txStatusWaitingSender => 'Czeka na nadawcę';

  @override
  String get txStatusSenderPosted => 'Nadawca zgłasza publikację';

  @override
  String get txStatusRequesterPosted => 'Żądający zgłasza publikację';

  @override
  String txStatusConfirming(int count, int target) {
    return 'Potwierdzanie $count/$target';
  }

  @override
  String get txStatusCompleted => 'Zakończona';

  @override
  String get txStatusCancelled => 'Anulowana';

  @override
  String get txStatusFromBackup => 'Zaimportowana';

  @override
  String get txIconCancelled => 'Anulowana';

  @override
  String get txIconIncoming => 'Przychodząca';

  @override
  String get txIconOutgoing => 'Wychodząca';

  @override
  String get txSpokenHiddenAmount => 'ukryta kwota';

  @override
  String txSpokenMiningReward(String amount) {
    return 'Nagroda za kopanie: $amount';
  }

  @override
  String txSpokenRestoredFunds(String amount) {
    return 'Przywrócono: $amount';
  }

  @override
  String txSpokenCancelledSend(String amount) {
    return 'Anulowana wysyłka: $amount';
  }

  @override
  String txSpokenCancelledSendTo(String amount, String who) {
    return 'Anulowana wysyłka: $amount, odbiorca: $who';
  }

  @override
  String txSpokenCancelledReceive(String amount) {
    return 'Anulowany odbiór: $amount';
  }

  @override
  String txSpokenCancelledReceiveFrom(String amount, String who) {
    return 'Anulowany odbiór: $amount, nadawca: $who';
  }

  @override
  String txSpokenSending(String amount) {
    return 'Wysyłanie: $amount';
  }

  @override
  String txSpokenSendingTo(String amount, String who) {
    return 'Wysyłanie: $amount, odbiorca: $who';
  }

  @override
  String txSpokenReceiving(String amount) {
    return 'Odbieranie: $amount';
  }

  @override
  String txSpokenReceivingFrom(String amount, String who) {
    return 'Odbieranie: $amount, nadawca: $who';
  }

  @override
  String txSpokenSent(String amount) {
    return 'Wysłano: $amount';
  }

  @override
  String txSpokenSentTo(String amount, String who) {
    return 'Wysłano: $amount, odbiorca: $who';
  }

  @override
  String txSpokenReceived(String amount) {
    return 'Odebrano: $amount';
  }

  @override
  String txSpokenReceivedFrom(String amount, String who) {
    return 'Odebrano: $amount, nadawca: $who';
  }

  @override
  String txSpokenRow(String what, String status, String date) {
    return '$what, $status, $date';
  }

  @override
  String get errorInvalidMnemonic =>
      'Fraza odzyskiwania jest nieprawidłowa. Sprawdź każde słowo i ich kolejność.';

  @override
  String get errorWrongPassword => 'Nieprawidłowe hasło.';

  @override
  String get errorWalletAlreadyExists => 'Portfel dla tej sieci już istnieje.';

  @override
  String get errorWalletNotFound => 'Nie znaleziono portfela dla tej sieci.';

  @override
  String get errorNodeUnreachable =>
      'Nie można połączyć się z węzłem. Sprawdź adres URL węzła i połączenie z internetem.';

  @override
  String get errorNotEnoughFunds =>
      'Za mało dostępnych EPIC na tę kwotę wraz z opłatą.';

  @override
  String get errorInvalidSlate =>
      'Ten tekst płatności nie pasuje do tego kroku. Sprawdź, czy wklejono go w całości.';

  @override
  String get errorInvalidInput => 'Nieprawidłowe dane.';

  @override
  String get errorTransportFailed => 'Nie udało się połączyć z odbiorcą.';

  @override
  String get errorTorNotRunning => 'Tor nie jest połączony.';

  @override
  String get errorOnionUnreachable =>
      'Nie udało się połączyć z portfelem odbiorcy przez Tor.';

  @override
  String get errorChainBusy =>
      'Portfel jest jeszcze zajęty w drugiej sieci. Poczekaj chwilę i spróbuj ponownie albo zamknij i ponownie otwórz aplikację.';

  @override
  String get errorWalletBusy =>
      'Portfel kończy jeszcze zadanie. Spróbuj ponownie za chwilę.';

  @override
  String get errorPaymentExpired =>
      'Odpowiedź na tę płatność nadeszła za późno, więc płatność anulowano. Nic nie zostało wysłane.';

  @override
  String get errorIo => 'Nie można odczytać ani zapisać plików portfela.';

  @override
  String get errorOther => 'Błąd portfela.';

  @override
  String get errorScanFailed => 'Skanowanie nie powiodło się.';

  @override
  String get errorUnexpected => 'Nieoczekiwany błąd. Spróbuj ponownie.';

  @override
  String get errorHistoryNotOurs =>
      'To nie jest plik danych portfela z tej aplikacji.';

  @override
  String get errorHistoryNewer =>
      'Ten plik danych portfela utworzono w nowszej wersji aplikacji.';

  @override
  String get errorHistoryDamaged => 'Ten plik danych portfela jest uszkodzony.';

  @override
  String get errorHistoryOtherWallet =>
      'Ten plik należy do innego portfela. Otworzy go tylko portfel przywrócony z tej samej frazy odzyskiwania.';

  @override
  String get errorHistoryOtherNetwork =>
      'Ten plik danych portfela pochodzi z innej sieci.';

  @override
  String get autoLockNever => 'Nigdy';

  @override
  String get autoLockImmediately => 'Natychmiast';

  @override
  String autoLockAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Po $minutes minuty',
      many: 'Po $minutes minutach',
      few: 'Po $minutes minutach',
      one: 'Po $minutes minucie',
    );
    return '$_temp0';
  }

  @override
  String get scanStarting => 'Rozpoczynanie skanowania';

  @override
  String scanProgress(int percent) {
    return 'Skanowanie łańcucha ($percent %)';
  }

  @override
  String get scanComplete => 'Skanowanie zakończone';

  @override
  String get scanResuming => 'Wznawianie skanowania';

  @override
  String get scanResumedNotice =>
      'Skanowanie było wstrzymane, gdy aplikacja działała w tle. Jest kontynuowane od miejsca, w którym się zatrzymało.';

  @override
  String get languageSetting => 'Język';

  @override
  String get languageSystem => 'Systemowy';

  @override
  String get currencySearchHint => 'Nazwa lub kod';

  @override
  String get currencyPerEpic => '1 EPIC';

  @override
  String get currencyFavourites => 'Ulubione';

  @override
  String get currencyPopular => 'Popularne';

  @override
  String get currencyAll => 'Wszystkie waluty';

  @override
  String get currencyCrypto => 'Kryptowaluty';

  @override
  String get currencyMetals => 'Metale szlachetne';

  @override
  String currencyFavAdd(String name) {
    return 'Dodaj $name do ulubionych';
  }

  @override
  String currencyFavRemove(String name) {
    return 'Usuń $name z ulubionych';
  }

  @override
  String get currencyNoRateNow => 'Brak kursu';

  @override
  String get currencyNoneFound => 'Nie znaleziono waluty';

  @override
  String get currencyNoneFoundHint => 'Szukaj po nazwie lub kodzie.';

  @override
  String get currencyChange => 'Zmień walutę';

  @override
  String get currencyChoose => 'Wybierz walutę';

  @override
  String get currencyFavEdit => 'Edytuj';

  @override
  String get currencyFavAddRow => 'Dodaj ulubione';

  @override
  String currencyRowLabel(String name, String code, String price) {
    return '$name, $code, 1 EPIC = $price';
  }

  @override
  String get priceTitle => 'Cena EPIC';

  @override
  String get priceOpen => 'Otwórz cenę EPIC';

  @override
  String priceAsOf(String time) {
    return 'Stan na $time';
  }

  @override
  String priceNotUpdatedSince(String time) {
    return 'Bez aktualizacji od $time';
  }

  @override
  String priceNoMarketSince(String time) {
    return 'Brak danych rynkowych od $time';
  }

  @override
  String priceRateFrom(String code, String date) {
    return 'Kurs $code z $date';
  }

  @override
  String get priceLimitedData => 'Mało danych rynkowych';

  @override
  String priceLastFrom(String date) {
    return 'Ostatnia cena: $date';
  }

  @override
  String get priceNoneNow => 'Brak aktualnej ceny';

  @override
  String priceNoRateTitle(String name) {
    return 'Brak kursu dla $name';
  }

  @override
  String get priceNoRateText => 'Ta waluta nie ma teraz kursu.';

  @override
  String get priceNoneTitle => 'Jeszcze brak ceny';

  @override
  String get priceNoneText => 'Ceny wczytają się, gdy portfel będzie online.';

  @override
  String get priceSeg1d => '1D';

  @override
  String get priceSeg7d => '7D';

  @override
  String get priceSeg30d => '30D';

  @override
  String get priceSeg1y => '1R';

  @override
  String get priceSegAll => 'Całość';

  @override
  String get priceRange24h => '24 godziny';

  @override
  String get priceRange7d => '7 dni';

  @override
  String get priceRange30d => '30 dni';

  @override
  String get priceRange1y => '1 rok';

  @override
  String get priceRangeAll => 'Cały okres';

  @override
  String priceChangeUp(String pct, String range) {
    return 'Wzrost o $pct, $range';
  }

  @override
  String priceChangeDown(String pct, String range) {
    return 'Spadek o $pct, $range';
  }

  @override
  String get priceBalanceValue => 'Wartość salda';

  @override
  String get priceHigh => 'Maksimum';

  @override
  String get priceLow => 'Minimum';

  @override
  String get priceVolume24h => 'Wolumen, 24 godziny';

  @override
  String get priceMarkets => 'Rynki';

  @override
  String get priceChartLoading => 'Wczytywanie wykresu';

  @override
  String get priceChartNone => 'Wykres niedostępny';

  @override
  String get priceChartFew => 'Za mało danych dla tego okresu';

  @override
  String priceChartLabel(String range, String low, String high, String now) {
    return 'Wykres ceny, $range. Minimum $low, maksimum $high, teraz $now.';
  }

  @override
  String get priceTryAgain => 'Spróbuj ponownie';

  @override
  String get pricesInfoTitle => 'Ceny';

  @override
  String get pricesInfoBody =>
      'BT Labs zbiera ceny z giełd i banków centralnych, a potem je podpisuje. Portfel sprawdza podpis i pokazuje czas ceny, którą ma. Stara cena zostaje, dopóki nie przyjdzie nowsza.\n\nPortfel pobiera jedną listę dla wszystkich walut, więc serwer nie wie, która jest wybrana. Wykres pobiera historię wybranej waluty.';

  @override
  String get currencyShowPricesOff => '„Pokazuj ceny” jest wyłączone';

  @override
  String txDetailsWaitingTooLong(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Płatność czeka już $days dnia. Serwer Epicbox usuwa płatności po 7 dniach, więc tej nie da się już dokończyć. Anuluj ją, aby odblokować monety, a potem wyślij ponownie.',
      many:
          'Płatność czeka już $days dni. Serwer Epicbox usuwa płatności po 7 dniach, więc tej nie da się już dokończyć. Anuluj ją, aby odblokować monety, a potem wyślij ponownie.',
      few:
          'Płatność czeka już $days dni. Serwer Epicbox usuwa płatności po 7 dniach, więc tej nie da się już dokończyć. Anuluj ją, aby odblokować monety, a potem wyślij ponownie.',
      one:
          'Płatność czeka już $days dzień. Serwer Epicbox usuwa płatności po 7 dniach, więc tej nie da się już dokończyć. Anuluj ją, aby odblokować monety, a potem wyślij ponownie.',
    );
    return '$_temp0';
  }

  @override
  String get txDetailsWaitingEpicbox =>
      'Wysłano przez Epicbox. Zakończy się, gdy portfel odbiorcy będzie online; do tego czasu lub do anulowania kwota pozostaje zablokowana.';

  @override
  String get txDetailsUnanswered =>
      'Od doby brak odpowiedzi. Portfel odbiorcy może być offline albo mógł nie przyjąć płatności. Płatność zakończy się, jeśli portfel odpowie. Anuluj ją, aby odblokować monety.';

  @override
  String get txDetailsWaitingRecipient =>
      'Oczekiwanie na plik odpowiedzi odbiorcy. Kwota pozostaje zablokowana do tego czasu lub do anulowania.';

  @override
  String get txDetailsWaitingSender =>
      'Czeka, aż nadawca opublikuje ją w sieci.';

  @override
  String get txDetailsSenderPosted =>
      'Według nadawcy ta płatność została opublikowana w sieci. Zakończy się, gdy sieć ją potwierdzi.';

  @override
  String get txDetailsPublished =>
      'Opublikowano w sieci. Oczekiwanie na pierwsze potwierdzenie.';

  @override
  String get txDetailsPosting =>
      'Publikowanie w sieci. Węzeł jeszcze nie odpowiedział.';

  @override
  String get txDetailsWaitingConfirmation =>
      'Oczekiwanie na potwierdzenie przez sieć.';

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
      other: '$target potwierdzenia',
      many: '$target potwierdzeń',
      few: '$target potwierdzeń',
      one: '$target potwierdzenia',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuty',
      many: '$minutes minut',
      few: '$minutes minuty',
      one: '$minutes minutę',
    );
    return 'W bloku $height. $count z $_temp0; pełne potwierdzenie za około $_temp1.';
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
      other: '$target potwierdzenia',
      many: '$target potwierdzeń',
      few: '$target potwierdzeń',
      one: '$target potwierdzenia',
    );
    String _temp1 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours godziny',
      many: '$hours godzin',
      few: '$hours godziny',
      one: '$hours godzinę',
    );
    return 'W bloku $height. $count z $_temp0; pełne potwierdzenie za około $_temp1.';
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
      other: '$target potwierdzenia',
      many: '$target potwierdzeń',
      few: '$target potwierdzeń',
      one: '$target potwierdzenia',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '$days dzień',
    );
    return 'W bloku $height. $count z $_temp0; pełne potwierdzenie za około $_temp1.';
  }

  @override
  String get txDetailsCompleted => 'Płatność zakończona.';

  @override
  String txDetailsCompletedInBlock(String height) {
    return 'Płatność zakończona w bloku $height.';
  }

  @override
  String get txDetailsCancelledReleased =>
      'Sieć nie przyjęła tej płatności, więc jej monety zostały odblokowane. Przed ponownym wysłaniem sprawdź, czy odbiorca jej nie otrzymał.';

  @override
  String get txDetailsCancelledRecovered =>
      'Monety tej płatności wróciły do tego portfela. Nie da się jej już dokończyć.';

  @override
  String get txDetailsRecoverCoins => 'Odzyskaj monety';

  @override
  String txDetailsRecoverFee(String fee) {
    return 'Opłata sieciowa: $fee';
  }

  @override
  String get txDetailsRecoverTitle => 'Odzyskać monety?';

  @override
  String get txDetailsRecoverBody =>
      'Monety tej płatności wrócą do tego portfela. Płatność może jeszcze zakończyć się wcześniej. Wtedy pokaże się jako zapłacona.';

  @override
  String get txDetailsRecoverStarted =>
      'Trwa odzyskiwanie monet. Płatność zostanie anulowana, gdy sieć to potwierdzi.';

  @override
  String get txDetailsRecoveryWaiting =>
      'Trwa odzyskiwanie monet. Czekanie na sieć.';

  @override
  String txDetailsRecoveryConfirming(int count, int needed) {
    return 'Odzyskiwanie monet: $count z $needed potwierdzeń';
  }

  @override
  String get txDetailsRecoveryFailed =>
      'Monety nie zostały odzyskane. Płatność jest bez zmian.';

  @override
  String get txDetailsCancelledNotOnChain =>
      'Płatność nie trafiła do sieci na czas i została anulowana. Przed ponownym wysłaniem sprawdź, czy odbiorca jej nie otrzymał.';

  @override
  String get txDetailsCancelledUnanswered =>
      'Monety wróciły do salda. Odbiorca nie odpowiedział na czas.';

  @override
  String get txDetailsCancelledLateAnswer =>
      'Monety wróciły do salda. Odbiorca odpowiedział po terminie.';

  @override
  String get txDetailsCancelledRefused =>
      'Monety wróciły do salda. Sieć nie przyjęła płatności przed jej wygaśnięciem.';

  @override
  String get txDetailsReorgReopened =>
      'Ponowne potwierdzanie: niedawny blok został zastąpiony.';

  @override
  String get txDetailsReorgRecent =>
      'Nadal w drodze. Sieć zastąpiła niedawny blok.';

  @override
  String get txDetailsCancelledReorged =>
      'Nie wysłano: sieć zastąpiła niedawny blok, a monety tej płatności nie wróciły. Twoje saldo zostało skorygowane.';

  @override
  String get txDetailsDelivery => 'Doręczenie';

  @override
  String get txDeliveryWaiting => 'Czeka na wysłanie';

  @override
  String get txDeliveryUncertain => 'Wysłano, mogło nie dotrzeć';

  @override
  String get txDetailsNodeReply => 'Odpowiedź węzła';

  @override
  String txDetailsNodeAnswer(String answer, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count próby',
      many: '$count prób',
      few: '$count próby',
      one: '1 próba',
    );
    return '$answer · $_temp0';
  }

  @override
  String get txDetailsNodeText => 'Komunikat węzła';

  @override
  String get txNodeAccepted => 'Przyjęto';

  @override
  String get txNodeRefused => 'Odrzucono';

  @override
  String get txNodeUnreachable => 'Węzeł nieosiągalny';

  @override
  String get txNodeOnChain => 'Już w bloku';

  @override
  String get txNodeSpentInputs => 'Monety już wydane';

  @override
  String get txStatusNodeBusy => 'Węzeł zajęty, ponowna próba';

  @override
  String get txDetailsNodeBusy =>
      'Węzeł jest zajęty i jeszcze nie przyjął tej płatności. Portfel sam opublikuje ją ponownie.';

  @override
  String get txNodeChainUnread => 'Węzeł nie odczytał swojego łańcucha';

  @override
  String get txDetailsNextTry => 'Następna próba w bloku';

  @override
  String get txDetailsCancelledUndelivered =>
      'Monety wróciły do salda. Nie udało się dostarczyć płatności.';

  @override
  String get txDetailsCancelledIncoming =>
      'Anulowano. Jeśli nadawca opublikuje płatność później, i tak dotrze.';

  @override
  String get txStatusReceiverDeclined => 'Odrzucona przez odbiorcę';

  @override
  String get txDetailsReceiverDeclined =>
      'Odbiorca odrzucił tę płatność. Została anulowana; saldo się nie zmieniło.';

  @override
  String txDetailsReceiverNote(String note) {
    return 'Notatka odbiorcy: „$note”';
  }

  @override
  String get invoiceOrderIdLabel => 'Nr zamówienia / ID płatności';

  @override
  String get txStatusSenderCancelled => 'Anulowana przez nadawcę';

  @override
  String get txDetailsSenderCancelledWaiting =>
      'Nadawca anulował tę płatność. Portfel usunie ją tutaj po sprawdzeniu sieci.';

  @override
  String get txDetailsSenderCancelled =>
      'Nadawca anulował tę płatność. Jeśli została wcześniej opublikowana, i tak dotrze.';

  @override
  String get txDetailsFromBackup =>
      'Zaimportowano z pliku danych portfela, w którym nie była zakończona. Ten portfel nie ma własnego zapisu, więc nie wie, czy się zakończyła. Nic nie jest zablokowane.';

  @override
  String txDetailsCancelsAtBlock(String height) {
    return 'Jeśli płatność nie zostanie przyjęta do bloku $height, zostanie anulowana, a monety wrócą do salda.';
  }

  @override
  String txDetailsCancelsAtBlockInMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuty',
      many: '$minutes minut',
      few: '$minutes minut',
      one: '$minutes minuty',
    );
    return 'Jeśli płatność nie zostanie przyjęta w ciągu ok. $_temp0, zostanie anulowana, a monety wrócą do salda.';
  }

  @override
  String txDetailsCancelsAtBlockInHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours godziny',
      many: '$hours godzin',
      few: '$hours godzin',
      one: '$hours godziny',
    );
    return 'Jeśli płatność nie zostanie przyjęta w ciągu ok. $_temp0, zostanie anulowana, a monety wrócą do salda.';
  }

  @override
  String txDetailsCancelsAtBlockInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '$days dnia',
    );
    return 'Jeśli płatność nie zostanie przyjęta w ciągu ok. $_temp0, zostanie anulowana, a monety wrócą do salda.';
  }

  @override
  String txDetailsExpiredAtBlock(String height) {
    return 'Wygasła w bloku $height. Portfel anuluje ją przy następnym odświeżeniu.';
  }

  @override
  String get txDetailsLoading => 'Wczytywanie';

  @override
  String get txDetailsGone => 'Tej płatności nie ma już w portfelu.';

  @override
  String get txDetailsWorking => 'Przetwarzanie';

  @override
  String get txDetailsAmountHidden => 'Kwota ukryta';

  @override
  String get txWaitNoNewBlock => 'Oczekiwanie na wykopanie kolejnego bloku.';

  @override
  String get txWaitNotInBlock =>
      'Jeszcze nie w bloku. Płatność może być wciąż w drodze do sieci.';

  @override
  String get txDetailsStuckBody =>
      'Sieć nie przyjęła tej płatności. Opublikuj ją ponownie; nie może przejść dwa razy.';

  @override
  String get txDetailsBroadcastAgain => 'Opublikuj ponownie';

  @override
  String get txDetailsBroadcastAgainDone => 'Opublikowano ponownie.';

  @override
  String get txDetailsCancelPayment => 'Anuluj płatność';

  @override
  String get txDetailsCancelTitle => 'Anulować tę płatność?';

  @override
  String get txDetailsCancelReceiveBody =>
      'Nic jeszcze nie dotarło. Nadawca zostanie powiadomiony. Jeśli mimo to ją wyśle, płatność dotrze i pokaże się jako odebrana.';

  @override
  String get txDetailsCancelSendBody =>
      'Nic jeszcze nie zapłacono: anulowanie jest bezpłatne i pewne.';

  @override
  String get txDetailsCancelKeep => 'Zachowaj';

  @override
  String get txDetailsPaymentCancelled => 'Płatność anulowana';

  @override
  String get txDetailsDate => 'Data';

  @override
  String get txDetailsCreated => 'Utworzono';

  @override
  String get txDetailsSentTo => 'Wysłano do';

  @override
  String get txDetailsReceivedFrom => 'Odebrano od';

  @override
  String get txDetailsCopyAddress => 'Kopiuj adres';

  @override
  String get txDetailsAddToContacts => 'Dodaj do kontaktów';

  @override
  String get txDetailsSendAgain => 'Wyślij ponownie';

  @override
  String get txDetailsFee => 'Opłata';

  @override
  String get txDetailsNoteLabel => 'Prywatna notatka';

  @override
  String get txDetailsPrivateNoteLabel => 'Prywatna notatka';

  @override
  String get txDetailsMessageFromSender => 'Wiadomość';

  @override
  String get txDetailsMessageFromRecipient => 'Wiadomość od odbiorcy';

  @override
  String get txDetailsYourMessage => 'Wiadomość';

  @override
  String get txDetailsMessageHintToRecipient => 'Wysłana do odbiorcy';

  @override
  String get txDetailsMessageHintFromSender => 'Od nadawcy';

  @override
  String get txDetailsMessageHintFromRecipient => 'Od odbiorcy';

  @override
  String get txDetailsMessageHintToSender => 'Wysłana do płacącego';

  @override
  String get txDetailsNoteDialogTitle => 'Prywatna notatka';

  @override
  String get txDetailsNoteHelper =>
      'Tylko w tej aplikacji i w wyeksportowanych danych portfela.';

  @override
  String get txDetailsNoteSaved => 'Zapisano notatkę';

  @override
  String get txDetailsNoteRemoved => 'Usunięto notatkę';

  @override
  String get txDetailsExplorerLink => 'Kopiuj link do eksploratora';

  @override
  String get txDetailsExplorerOpen => 'Zobacz w eksploratorze';

  @override
  String get txDetailsTechnical => 'Szczegóły techniczne';

  @override
  String get txDetailsBlockHeight => 'Wysokość bloku';

  @override
  String get txDetailsSlateId => 'ID slate';

  @override
  String get txDetailsSlateIdCopy => 'Kopiuj ID slate';

  @override
  String get txDetailsKernel => 'Kernel';

  @override
  String get txDetailsKernelCopy => 'Kopiuj kernel';

  @override
  String get txDetailsOutputCommitment => 'Zobowiązanie wyjścia';

  @override
  String get txDetailsOutputCommitmentCopy => 'Kopiuj zobowiązanie wyjścia';

  @override
  String txDetailsOutputCommitmentNumbered(int number) {
    return 'Zobowiązanie wyjścia $number';
  }

  @override
  String txDetailsOutputCommitmentNumberedCopy(int number) {
    return 'Kopiuj zobowiązanie wyjścia $number';
  }

  @override
  String get txDetailsExpiryHeight => 'Wysokość wygaśnięcia';

  @override
  String get txDetailsLocalId => 'Lokalny identyfikator';

  @override
  String get txDetailsSourceRestored =>
      'Znaleziono w łańcuchu. Nadawcy i opłaty nie ma w łańcuchu; zaimportuj dane portfela, aby je dodać.';

  @override
  String get txDetailsSourceImported =>
      'Zaimportowano z pliku danych portfela. Status nie został sprawdzony w łańcuchu.';

  @override
  String get historyTitle => 'Aktywność';

  @override
  String get historyLoading => 'Wczytywanie płatności';

  @override
  String get historyClearSearch => 'Wyczyść wyszukiwanie';

  @override
  String get historyFilterAll => 'Wszystkie';

  @override
  String get historyFilterSent => 'Wysłane';

  @override
  String get historyFilterReceived => 'Odebrane';

  @override
  String get historyFilterPending => 'Oczekujące';

  @override
  String get historyFilterCancelled => 'Anulowane';

  @override
  String get historySectionPending => 'Oczekujące';

  @override
  String get historyEmpty =>
      'Nic tu jeszcze nie ma. Tutaj pojawią się wysłane i odebrane płatności.';

  @override
  String get paneActivityEmpty => 'Wybierz płatność';

  @override
  String get paneContactsEmpty => 'Wybierz kontakt';

  @override
  String get paneSettingsEmpty => 'Wybierz sekcję';

  @override
  String get historyNoSent => 'Brak wysłanych płatności.';

  @override
  String get historyNoReceived => 'Brak odebranych płatności.';

  @override
  String get historyNoPending => 'Brak oczekujących płatności.';

  @override
  String get historyNoCancelled => 'Brak anulowanych płatności.';

  @override
  String historyNoMatch(String query) {
    return 'Brak wyników dla „$query”.';
  }

  @override
  String get historyBackupSaveDialogTitle => 'Zapisz dane portfela';

  @override
  String get importWarnTitle => 'Zanim zaimportujesz';

  @override
  String get importWarnEarly => 'To wczesna wersja nowej aplikacji.';

  @override
  String get importWarnReads =>
      'Import tylko odczytuje stare portfele i pliki; nigdy ich nie usuwa ani nie zmienia.';

  @override
  String get importWarnBackup =>
      'Przed kontynuacją zadbaj o kopię zapasową każdego portfela: jego frazę odzyskiwania oraz pliki portfela, jeśli są przechowywane.';

  @override
  String get importWarnRiskPlain =>
      'Import odbywa się na własne ryzyko. Za straty nie przyjmuje się odpowiedzialności.';

  @override
  String get importWarnAck => 'Każdy portfel ma kopię zapasową';

  @override
  String get historyBackupOpenDialogTitle => 'Otwórz plik danych portfela';

  @override
  String get historyBackupFileTooLarge =>
      'Ten plik jest za duży, aby mógł być plikiem danych portfela.';

  @override
  String get historyBackupShare => 'Udostępnij';

  @override
  String get historyBackupShareSubtitle =>
      'Kopia w innym miejscu, np. w chmurze lub na innym urządzeniu.';

  @override
  String get historyBackupSaveToDevice => 'Zapisz na urządzeniu';

  @override
  String get historyBackupSaveToDeviceSubtitle =>
      'Skopiuj go także poza to urządzenie.';

  @override
  String historyBackupSaved(String fileName) {
    return 'Zapisano $fileName';
  }

  @override
  String get historyBackupExportTitle => 'Eksportuj dane portfela';

  @override
  String get historyBackupCsvTitle => 'Eksportuj CSV';

  @override
  String get historyBackupCsvWarning =>
      'Bez szyfrowania: każdy, kto ma plik, odczyta kwoty, daty, adresy i notatki. Nie da się go zaimportować; kopię zapasową zrobisz przez „Eksportuj dane portfela”.';

  @override
  String get historyBackupCsvConfirm => 'Eksportuj CSV';

  @override
  String get historyBackupImportedTitle => 'Zaimportowano dane portfela';

  @override
  String historyBackupImportFailed(String reason) {
    return 'Nie zaimportowano danych portfela. $reason';
  }

  @override
  String get historyBackupImportNothingNew =>
      'Plik nie zawierał niczego nowego.';

  @override
  String get shellTitle => 'BT Wallet';

  @override
  String get homeSendButton => 'Wyślij';

  @override
  String get shellWalletTab => 'Portfel';

  @override
  String get homeReceiveButton => 'Odbierz';

  @override
  String get homeBackedUpNotice => 'Fraza odzyskiwania zabezpieczona';

  @override
  String get homeNoticeView => 'Pokaż';

  @override
  String get homeNoticeReceived => 'Płatność jest w drodze.';

  @override
  String homeNoticeReceivedFrom(String who) {
    return '$who wysyła płatność.';
  }

  @override
  String homeNoticeReceivedAmount(String amount) {
    return '$amount w drodze.';
  }

  @override
  String homeNoticeReceivedAmountFrom(String amount, String who) {
    return '$who wysyła $amount.';
  }

  @override
  String get homeNoticeSenderPosted =>
      'Według nadawcy płatność została opublikowana.';

  @override
  String homeNoticeSenderPostedAmount(String amount) {
    return 'Według nadawcy opublikowano $amount.';
  }

  @override
  String get homeNoticeFinished => 'Płatność sfinalizowana. Potwierdzanie.';

  @override
  String homeNoticeFinishedTo(String who) {
    return 'Płatność sfinalizowana, odbiorca: $who. Potwierdzanie.';
  }

  @override
  String get homeNoticeDelayed => 'Brak połączenia z węzłem. Płatność czeka.';

  @override
  String get homeNoticePaymentFailed => 'Płatność nie powiodła się.';

  @override
  String get torAddressChangedTitle => 'Adres Tor się zmienił';

  @override
  String homeHistoryNotBackedUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count płatności nie ma w wyeksportowanych danych portfela.',
      many: '$count płatności nie ma w wyeksportowanych danych portfela.',
      few: '$count płatności nie ma w wyeksportowanych danych portfela.',
      one: '$count płatności nie ma w wyeksportowanych danych portfela.',
    );
    return '$_temp0';
  }

  @override
  String homeHistoryChangedSinceBackup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count płatności jest nowych lub zmienionych od ostatniego eksportu danych portfela.',
      many:
          '$count płatności jest nowych lub zmienionych od ostatniego eksportu danych portfela.',
      few:
          '$count płatności są nowe lub zmienione od ostatniego eksportu danych portfela.',
      one:
          '$count płatność jest nowa lub zmieniona od ostatniego eksportu danych portfela.',
    );
    return '$_temp0';
  }

  @override
  String get homeHistoryReminderNotNow => 'Nie teraz';

  @override
  String get homeHistoryExportButton => 'Eksportuj dane portfela';

  @override
  String get balanceHelpLabel => 'Co oznaczają te salda';

  @override
  String get homeBalanceSpendableNow => 'Do wydania teraz';

  @override
  String get balanceWalletHelp =>
      'Do wydania teraz oraz płatności i reszta, które wciąż się potwierdzają, a także pieniądze odłożone na płatności połączonego urządzenia.';

  @override
  String get balanceSpendableNowHelp =>
      'Tyle możesz teraz wysłać. Pozostała część będzie dostępna po potwierdzeniu.';

  @override
  String get balanceTotal => 'Łącznie';

  @override
  String balanceHelpRow(String label, String amount) {
    return '$label: $amount';
  }

  @override
  String get balanceTotalHelp => 'Wszystko w tym portfelu, dostępne lub nie.';

  @override
  String get homeBalanceHiddenLabel => 'Saldo ukryte';

  @override
  String balanceExactTip(String amount) {
    return 'Dokładna kwota: $amount';
  }

  @override
  String get homeShowBalances => 'Pokaż kwoty';

  @override
  String get homeHideBalances => 'Ukryj kwoty';

  @override
  String get homeBalanceConfirming => 'Potwierdzanie';

  @override
  String get balanceConfirmingHelp =>
      'W łańcuchu, czeka na wystarczającą liczbę potwierdzeń.';

  @override
  String get homeBalanceNotOnChain => 'Jeszcze nie w łańcuchu';

  @override
  String get balanceNotOnChainHelp =>
      'Płatności przychodzące, których nadawca jeszcze nie dokończył lub które nie są jeszcze w bloku, oraz reszta z wysłanych płatności. Liczą się dopiero w łańcuchu: zaproponowana płatność może nigdy nie dotrzeć.';

  @override
  String get homeBalanceLocked => 'Zablokowane przez trwającą płatność';

  @override
  String get balanceLockedHelp =>
      'Zarezerwowane na rozpoczętą płatność; reszta wróci po jej zakończeniu.';

  @override
  String get homeBalanceImmature => 'Nagrody za kopanie';

  @override
  String get balanceImmatureHelp =>
      'Nagrody za kopanie czekają określoną liczbę bloków, zanim można je wydać.';

  @override
  String get balanceLineAllConfirmed => 'Wszystko potwierdzone';

  @override
  String get homeSyncSyncing => 'Synchronizacja…';

  @override
  String homeSyncSyncingPercent(int percent) {
    return 'Synchronizacja… $percent %';
  }

  @override
  String get homeSyncNodeUnreachable =>
      'Węzeł nieosiągalny. Salda mogą być nieaktualne.';

  @override
  String get homeSyncNotValidated =>
      'Niezweryfikowane przez węzeł. Salda mogą być nieaktualne.';

  @override
  String get syncPaymentsSkipped =>
      'Nie udało się sprawdzić niektórych płatności. Portfel spróbuje ponownie.';

  @override
  String get homeSyncUpToDate => 'Aktualne.';

  @override
  String get homeSyncContactingNode => 'Łączenie z węzłem…';

  @override
  String get statusNodeOnline => 'Węzeł online';

  @override
  String get statusNodeSyncing => 'Synchronizacja węzła';

  @override
  String statusNodeSyncingPercent(int percent) {
    return 'Synchronizacja węzła $percent %';
  }

  @override
  String percentValue(String percent) {
    return '$percent %';
  }

  @override
  String get statusNodeConnecting => 'Łączenie z węzłem';

  @override
  String get statusNodeOffline => 'Węzeł offline';

  @override
  String get statusEpicboxOnline => 'Epicbox połączony';

  @override
  String get relayNameEpicmail => 'Epicmail';

  @override
  String get statusEpicboxConnecting => 'Łączenie z Epicbox';

  @override
  String get statusEpicboxOffline => 'Epicbox niepołączony';

  @override
  String get statusEpicboxBlocked => 'Epicbox zablokowany';

  @override
  String epicboxBlockedBody(String host) {
    return 'Ta sieć blokuje $host.';
  }

  @override
  String epicboxDownBody(String host) {
    return '$host nie odpowiada. Portfel próbuje dalej.';
  }

  @override
  String get netStatusBlocked => 'Zablokowany';

  @override
  String statusNodeHost(Object host) {
    return 'Węzeł: $host';
  }

  @override
  String statusNodeVersion(Object version) {
    return 'Wersja węzła $version';
  }

  @override
  String statusRelay(Object relay) {
    return 'Serwer: $relay';
  }

  @override
  String get homeEpicboxConnecting => 'Łączenie z Epicbox…';

  @override
  String homeSyncedAtBlock(String height) {
    return 'Zsynchronizowano do bloku $height';
  }

  @override
  String contactsStaleOpened(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Ostatnio otwarto $days dnia temu. Sprawdzanie sparowanych kontaktów.',
      many:
          'Ostatnio otwarto $days dni temu. Sprawdzanie sparowanych kontaktów.',
      few:
          'Ostatnio otwarto $days dni temu. Sprawdzanie sparowanych kontaktów.',
      one:
          'Ostatnio otwarto $days dzień temu. Sprawdzanie sparowanych kontaktów.',
    );
    return '$_temp0';
  }

  @override
  String get invoicesTitle => 'Faktury';

  @override
  String invoicesEntryTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faktury, $count oczekuje',
      many: 'Faktury, $count oczekuje',
      few: 'Faktury, $count oczekują',
      one: 'Faktury, $count oczekuje',
      zero: 'Faktury',
    );
    return '$_temp0';
  }

  @override
  String get invoicesChecking => 'Sprawdzanie faktur';

  @override
  String get invoicesEmpty =>
      'Żadna faktura nie czeka. Gdy sparowany kontakt, któremu na to pozwalasz, poprosi o zapłatę, faktura pojawi się tutaj i nic nie zostanie zapłacone, dopóki jej nie zatwierdzisz.';

  @override
  String get invoiceUnknownRequester => 'Nieznany nadawca prośby';

  @override
  String invoiceTimeLeftHours(int hours, int minutes) {
    return 'Zostało $hours godz. $minutes min';
  }

  @override
  String invoiceTimeLeftMinutes(int minutes) {
    return 'Zostało $minutes min';
  }

  @override
  String get invoiceTimeLeftUnderMinute => 'Została niecała minuta';

  @override
  String get invoiceExpired => 'Ta faktura wygasła. Nic nie zostało zapłacone.';

  @override
  String get invoiceGone =>
      'Ta faktura nie jest już otwarta. Nic nie zostało zapłacone.';

  @override
  String invoiceReviewAsks(String service) {
    return 'Serwis $service prosi o zapłatę';
  }

  @override
  String get invoiceApprove => 'Zatwierdź i zapłać';

  @override
  String get invoiceDecline => 'Odrzuć';

  @override
  String get invoiceDeclineTitle => 'Odrzucić tę fakturę?';

  @override
  String invoiceDeclineBody(String service) {
    return 'Serwis $service dowie się, że odrzucasz fakturę. Nic nie zostanie zapłacone.';
  }

  @override
  String get invoiceDeclineKeep => 'Zostaw';

  @override
  String get invoiceDeclinedNotice => 'Faktura odrzucona.';

  @override
  String invoicePaidNotice(String service) {
    return 'Zapłacono. Serwis $service teraz kończy płatność.';
  }

  @override
  String invoiceReplyFailedTitle(String service) {
    return 'Płatność nie dotarła jeszcze do serwisu $service';
  }

  @override
  String get invoiceReplyFailedBody =>
      'Jest podpisana i zapisana na tym urządzeniu. „Ponów” wyśle ją jeszcze raz, bez ponownego zatwierdzania.';

  @override
  String get invoiceReplyFailedNotice =>
      'Płatność nie dotarła do serwisu. Dotknij „Ponów”, aby wysłać ją ponownie.';

  @override
  String get invoiceRetry => 'Ponów';

  @override
  String get invoiceDetailsSection => 'Faktura';

  @override
  String get invoiceDetailsService => 'Wystawca';

  @override
  String invoiceDetailsReplied(String service) {
    return 'Oczekiwanie, aż serwis $service opublikuje płatność.';
  }

  @override
  String invoiceDetailsResendHelp(String service) {
    return 'Jeśli serwis $service jej nie opublikował, wyślij płatność ponownie: nic nie zostanie podpisane dwa razy.';
  }

  @override
  String invoiceDetailsPosted(String service) {
    return 'Serwis $service zgłasza, że płatność została opublikowana. Zakończy się, gdy sieć ją potwierdzi.';
  }

  @override
  String invoiceDetailsOnNetwork(String service) {
    return 'Płatność dla serwisu $service jest w sieci. Zakończy się, gdy trafi do bloku.';
  }

  @override
  String invoiceDetailsPostedStalled(String service) {
    return 'Serwis $service zgłasza, że płatność została opublikowana, ale nie ma jej jeszcze w sieci.';
  }

  @override
  String invoiceDetailsConfirmed(String service) {
    return 'Zapłacono. Sieć potwierdziła płatność dla serwisu $service.';
  }

  @override
  String invoiceDetailsReplyFailed(String service) {
    return 'Serwis $service nie otrzymał jeszcze płatności. „Ponów” wyśle ją jeszcze raz bez nowego zatwierdzenia.';
  }

  @override
  String invoiceDetailsWithdrawn(String service) {
    return 'Serwis $service wycofał tę fakturę po jej opłaceniu.';
  }

  @override
  String get invoiceNoticeReceived => 'Faktura czeka na zatwierdzenie.';

  @override
  String get invoiceNoticeWithdrawnPaid =>
      'Serwis wycofał fakturę, która jest już opłacona.';

  @override
  String get invoiceNoticeWithdrawn =>
      'Serwis wycofał fakturę przed twoją odpowiedzią.';

  @override
  String get invoiceNoticeExpired => 'Faktura wygasła przed twoją odpowiedzią.';

  @override
  String get requestMessageLabel =>
      'Nr zamówienia / ID płatności (opcjonalnie)';

  @override
  String get requestMessageHelper => 'Płacący zobaczy go razem z fakturą.';

  @override
  String get invoicesToPaySection => 'Do zapłaty';

  @override
  String get issuedPaid => 'Zapłacona';

  @override
  String get issuedDeclined => 'Odrzucona';

  @override
  String get issuedWithdrawn => 'Wycofana';

  @override
  String get issuedExpired => 'Wygasła';

  @override
  String get issuedWithdraw => 'Wycofaj';

  @override
  String get issuedWithdrawTitle => 'Wycofać tę fakturę?';

  @override
  String issuedWithdrawBody(String payer) {
    return '$payer nie zapłaci już tej faktury. Nic nie zapłacono, więc żadne monety nie zostaną przesłane. Tego nie można cofnąć.';
  }

  @override
  String get issuedWithdrawKeep => 'Zostaw';

  @override
  String get issuedDetailsSection => 'Faktura';

  @override
  String get issuedDetailsPayer => 'Prośba do';

  @override
  String get issuedDetailsWaiting =>
      'Oczekiwanie na płacącego. Ten portfel dokończy płatność, gdy ona dotrze.';

  @override
  String get issuedDetailsPaid =>
      'Opłacona. Ten portfel dokończył płatność; sieć jeszcze jej nie potwierdziła.';

  @override
  String get issuedDetailsDeclined =>
      'Płacący odrzucił tę fakturę, więc została wycofana. Nic nie zapłacono.';

  @override
  String get issuedDetailsWithdrawn =>
      'Ta faktura została przez ciebie wycofana. Nic nie zapłacono.';

  @override
  String get issuedDetailsExpired =>
      'Ta faktura wygasła, zanim ją zapłacono. Nic nie zapłacono.';

  @override
  String get issuerNoticePaid => 'Jedna z twoich faktur została zapłacona.';

  @override
  String get issuerNoticeDeclined => 'Jedna z twoich faktur została odrzucona.';

  @override
  String get issuerNoticeWithdrawn =>
      'Faktura wycofana. Nie można jej już zapłacić.';

  @override
  String get issuerNoticeExpired =>
      'Jedna z twoich faktur wygasła bez zapłaty.';

  @override
  String get txStatusWaitingPayer => 'Czeka na płacącego';

  @override
  String get txStepRequested => 'Wysłano prośbę';

  @override
  String get txStepPaid => 'Opłacono';

  @override
  String get txDetailsWaitingPayer =>
      'Poproszono o tę płatność. Nic jeszcze nie dotarło: płatność przyjdzie, gdy płacący opłaci fakturę.';

  @override
  String get txDetailsRequestEnded =>
      'Ta faktura zakończyła się bez zapłaty. Nic nie dotarło.';

  @override
  String get txDetailsRequestedFrom => 'Prośba do';

  @override
  String get txPaymentRequest => 'Wysłana prośba o płatność';

  @override
  String txSpokenRequesting(String amount) {
    return 'Prośba o $amount';
  }

  @override
  String txSpokenRequestingFrom(String amount, String who) {
    return 'Prośba o $amount, płacący: $who';
  }

  @override
  String receiveEpicboxConnected(String server) {
    return 'Połączono · $server';
  }

  @override
  String get receiveQrLabel => 'Kod QR adresu tego portfela';

  @override
  String get receiveAddressLabel => 'Stary adres Epicbox';

  @override
  String get receiveEpic1Label => 'Adres epic1';

  @override
  String get receiveEpic1QrLabel => 'Kod QR adresu epic1';

  @override
  String get receiveShareCardHeadline => 'Zapłać mi w Epic Cash';

  @override
  String get receiveFileTitle => 'Odbierz przez plik płatności';

  @override
  String get receivePasteEmpty =>
      'Najpierw skopiuj tekst płatności, a potem dotknij „Wklej”.';

  @override
  String get updateChecking => 'Sprawdzanie aktualizacji…';

  @override
  String get updateUpToDate => 'To najnowsza wersja.';

  @override
  String get updateNoInformation => 'Brak informacji o aktualizacjach.';

  @override
  String updateAvailable(String version) {
    return 'Dostępna jest wersja $version.';
  }

  @override
  String updateDownloading(String version, int percent) {
    return 'Pobieranie wersji $version… $percent %';
  }

  @override
  String updateInstalling(String version) {
    return 'Instalowanie wersji $version…';
  }

  @override
  String get updateFailed => 'Aktualizacja nie powiodła się.';

  @override
  String get updateInstallButton => 'Aktualizuj';

  @override
  String get updateTryAgain => 'Ponów';

  @override
  String get updateDownloadProgressLabel => 'Postęp pobierania';

  @override
  String get updateAllowInstalls =>
      'Zezwól na instalacje z BT Wallet, a potem wróć.';

  @override
  String get updateInstallCancelled =>
      'Aktualizacja nie została zainstalowana. Możesz spróbować ponownie.';

  @override
  String updateNotInstalled(String detail) {
    return 'Aktualizacja nie została zainstalowana: $detail';
  }

  @override
  String updateCannotInstall(String detail) {
    return 'Nie można zainstalować aktualizacji: $detail.';
  }

  @override
  String get updateCannotInstallUnknown =>
      'Nie można zainstalować aktualizacji: nieznany błąd.';

  @override
  String get updateNeedsReinstall =>
      'Ta aktualizacja jest podpisana nowym kluczem, więc nie może zastąpić tej wersji. Odinstalowanie usuwa ten portfel z urządzenia, więc najpierw zapisz frazę odzyskiwania. Potem odinstaluj tę aplikację i zainstaluj nową wersję.';

  @override
  String get updateManifestOtherApp =>
      'Informacje o aktualizacji dotyczą innej aplikacji.';

  @override
  String updateDownloadHttpFailed(int status) {
    return 'Pobieranie nie powiodło się (HTTP $status).';
  }

  @override
  String get updateDownloadTooLarge =>
      'Pobierany plik jest większy niż zapowiedziano.';

  @override
  String get updateDownloadDamaged =>
      'Pobrany plik jest uszkodzony (niezgodna suma kontrolna).';

  @override
  String get updateDownloadInterrupted => 'Pobieranie zostało przerwane.';

  @override
  String get updateNoTorDownload =>
      'Aktualizacji nie można jeszcze pobrać przez Tor. Wyłącz Tor, aby ją pobrać, albo pobierz ją ze strony pobierania.';

  @override
  String get updateServerUnreachable =>
      'Nie można połączyć się z serwerem aktualizacji.';

  @override
  String updateServerHttpStatus(int status) {
    return 'Serwer aktualizacji zwrócił HTTP $status.';
  }

  @override
  String get updateServerTimeout =>
      'Serwer aktualizacji nie odpowiedział na czas.';

  @override
  String get updateConnectionFailed =>
      'Połączenie z serwerem aktualizacji nie powiodło się.';

  @override
  String get updateCheckFailed => 'Sprawdzanie aktualizacji nie powiodło się.';

  @override
  String get setupNetworkSettingsTooltip => 'Węzeł i Epicbox';

  @override
  String get setupNetworkHeading => 'Sieć';

  @override
  String get setupWalletPerNetwork =>
      'Każda sieć ma własny portfel. W sieci, która go nie ma, zostanie utworzony nowy.';

  @override
  String get restorePhraseLabel => 'Fraza odzyskiwania';

  @override
  String get restorePhraseHelper =>
      'Wszystkie słowa (12, 15, 18, 21 lub 24) oddzielone spacjami.';

  @override
  String get restoreStartByMonth => 'Miesiąc';

  @override
  String get restoreStartByHeight => 'Wysokość bloku';

  @override
  String get restoreStartHeightLabel => 'Wysokość początkowa (opcjonalnie)';

  @override
  String get restoreStartHeightHelper =>
      'Skanuj od tego bloku. Zostaw puste, aby przeskanować cały łańcuch.';

  @override
  String get restoreBackToPhrase => 'Wróć do frazy';

  @override
  String get restoreDatePickerTitle => 'Kiedy utworzono portfel?';

  @override
  String get restorePickMonth => 'Wybierz miesiąc utworzenia portfela';

  @override
  String get restorePickMonthShort => 'Wybierz miesiąc';

  @override
  String restoreMonthStart(String height) {
    return 'Skanowanie zacznie się od bloku $height.';
  }

  @override
  String get restoreMonthRecent =>
      'Niedawny miesiąc: monety sprzed niego mogą zostać pominięte.';

  @override
  String get restoreMonthEarlierYear => 'Wcześniejszy rok';

  @override
  String get restoreMonthLaterYear => 'Późniejszy rok';

  @override
  String get restoreOpenWallet => 'Otwórz portfel';

  @override
  String get restoreUnfinishedTitle => 'Przywracanie nieukończone';

  @override
  String get restoreUnfinishedRunning =>
      'Wyszukiwanie monet tego portfela. Odbieranie i wysyłanie będą dostępne po zakończeniu.';

  @override
  String get restoreUnfinishedOffline =>
      'Skanowanie będzie kontynuowane po wyłączeniu Offline.';

  @override
  String get restoreUnfinishedFailed =>
      'Skanowanie zatrzymało się i zostanie automatycznie powtórzone. Odbieranie i wysyłanie pozostają niedostępne, dopóki się nie zakończy.';

  @override
  String get errorRestoreScanRequired =>
      'Przywracanie nieukończone. Odbieranie i wysyłanie będą dostępne, gdy skanowanie widoczne na ekranie Start się zakończy.';

  @override
  String get restoreScanStop => 'Zatrzymaj';

  @override
  String get restoreScanStopped =>
      'Zatrzymano. Odbieranie i wysyłanie będą dostępne dopiero po zakończeniu tego skanowania; będzie ono kontynuowane na ekranie Start.';

  @override
  String get restoreScanUnfinished =>
      'Skanowanie zatrzymało się przed końcem. Odbieranie i wysyłanie będą dostępne dopiero po jego zakończeniu: spróbuj ponownie tutaj albo otwórz portfel, a będzie kontynuowane na ekranie Start.';

  @override
  String get restoreFinishOnHome =>
      'Monety od wybranego początku zostały znalezione. Skanowanie od bloku 0 kończy teraz przywracanie na ekranie Start; odbieranie i wysyłanie będą dostępne, gdy się zakończy.';

  @override
  String get unlockDatabaseRebuilt =>
      'Utworzono nową bazę danych portfela; uszkodzona zostaje zachowana. „Sprawdź saldo” przywraca monety; szczegóły płatności, notatki i etykiety wracają tylko z pliku danych portfela.';

  @override
  String get dbDamagedWhat =>
      'Nie można odczytać bazy danych portfela. Została odłożona i zachowana.';

  @override
  String get dbDamagedStartOverText =>
      '„Zacznij od nowa” tworzy nową, pustą bazę danych tego portfela i sprawdza saldo od pierwszego bloku. Monety wracają z łańcucha.';

  @override
  String get dbDamagedNotInNew =>
      'Historii płatności, notatek, etykiet, kontaktów i płatności w toku nie ma w nowej bazie danych. Stary plik zostaje zachowany. Szczegóły płatności, notatki i etykiety wracają tylko z pliku danych portfela.';

  @override
  String get dbDamagedStartOver => 'Zacznij od nowa';

  @override
  String get errorDatabaseDamaged => 'Baza danych portfela jest uszkodzona.';

  @override
  String get restoreRebuiltImportText =>
      'Plik danych portfela przywraca historię płatności, kontakty, faktury i ustawienia.';

  @override
  String get restoreReplaceLead =>
      'Fraza przywraca portfel w miejsce portfela na tym urządzeniu. Nic się nie zmienia, zanim fraza nie zostanie sprawdzona, a zamiana potwierdzona.';

  @override
  String get restoreReplacePinReason =>
      'Wpisz PIN, aby zastąpić ten portfel. Przywrócony portfel zachowa ten PIN.';

  @override
  String restorePhraseUnknownWord(int position) {
    return 'Słowo $position nie występuje na liście słów.';
  }

  @override
  String restorePhraseUnknownWords(String positions) {
    return 'Słowa $positions nie występują na liście słów.';
  }

  @override
  String restorePhraseWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ta fraza ma $count słowa. Fraza odzyskiwania ma 12, 15, 18, 21 lub 24 słowa.',
      many:
          'Ta fraza ma $count słów. Fraza odzyskiwania ma 12, 15, 18, 21 lub 24 słowa.',
      few:
          'Ta fraza ma $count słowa. Fraza odzyskiwania ma 12, 15, 18, 21 lub 24 słowa.',
      one:
          'Ta fraza ma $count słowo. Fraza odzyskiwania ma 12, 15, 18, 21 lub 24 słowa.',
    );
    return '$_temp0';
  }

  @override
  String get restorePhraseChecksum =>
      'Każde słowo jest na liście słów, ale fraza się nie zgadza. Jedno słowo jest błędne albo w złym miejscu.';

  @override
  String deleteFailedNotice(String error) {
    return 'Portfel nie został usunięty. $error Odblokuj go i spróbuj ponownie w Ustawieniach.';
  }

  @override
  String get restoreDoneIconLabel => 'Gotowe';

  @override
  String get restoreDoneTitle => 'Portfel przywrócony';

  @override
  String get restoreImportButton => 'Importuj dane portfela';

  @override
  String get restoreImportNotNow => 'Nie teraz';

  @override
  String get restoreImportLater =>
      'Możesz je zaimportować później w Ustawieniach.';

  @override
  String get restoreScanProgressLabel => 'Postęp skanowania';

  @override
  String get firstRunTitle => 'Witaj';

  @override
  String get firstRunCreate => 'Utwórz nowy portfel';

  @override
  String get firstRunRestore => 'Przywróć z frazy';

  @override
  String get settingsRestoreReplaces =>
      'Ten portfel zostanie usunięty, a jego miejsce zajmie portfel z wpisanej frazy, z tym samym PIN-em.';

  @override
  String get firstRunSecuring => 'Zabezpieczanie portfela…';

  @override
  String get workStoppingRecheck => 'Zatrzymywanie sprawdzania salda…';

  @override
  String get workTellingDevices => 'Powiadamianie połączonych urządzeń…';

  @override
  String get workRemovingFiles => 'Usuwanie plików portfela…';

  @override
  String get workClearingKeys => 'Usuwanie kluczy…';

  @override
  String get workChecking => 'Sprawdzanie…';

  @override
  String get workOpening => 'Otwieranie portfela…';

  @override
  String get workCreating => 'Tworzenie portfela…';

  @override
  String get workRestoring => 'Przywracanie portfela…';

  @override
  String get workStarting => 'Uruchamianie…';

  @override
  String get firstRunTryAgain => 'Spróbuj ponownie';

  @override
  String get firstRunBiometricsNotSetUp =>
      'Nie skonfigurowano odblokowania biometrycznego. Możesz je włączyć w Ustawieniach.';

  @override
  String get backupTitle => 'Fraza odzyskiwania';

  @override
  String get backupPinReason => 'Wpisz PIN, aby wyświetlić frazę odzyskiwania.';

  @override
  String get backupCopyWarning =>
      'Te słowa otwierają twój portfel. Zachowaj je dla siebie.';

  @override
  String get backupConsentTitle => 'Zanim zobaczysz frazę';

  @override
  String get backupConsentWhat =>
      'Następny ekran pokazuje słowa, które przywracają ten portfel.';

  @override
  String get backupConsentReady => 'Przygotuj papier i długopis.';

  @override
  String get backupCopyAgree => 'Fraza pozostanie prywatna';

  @override
  String get backupShowPhrase => 'Pokaż frazę odzyskiwania';

  @override
  String backupWriteDown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zapisz te $count słowa na papierze w podanej kolejności.',
      many: 'Zapisz te $count słów na papierze w podanej kolejności.',
      few: 'Zapisz te $count słowa na papierze w podanej kolejności.',
    );
    return '$_temp0';
  }

  @override
  String backupWordSpoken(int number, String word) {
    return 'Słowo $number: $word';
  }

  @override
  String get backupCopyTitle => 'Skopiować frazę odzyskiwania?';

  @override
  String get backupCopyBody =>
      'Te słowa otwierają twój portfel. Trzymaj kopię w prywatnym miejscu.';

  @override
  String get backupCopied =>
      'Skopiowano. Schowek zostanie wyczyszczony za 60 sekund.';

  @override
  String get backupNotCopied => 'Nie skopiowano. Schowek nie przyjął tekstu.';

  @override
  String get unlockTitle => 'Odblokuj portfel';

  @override
  String get pinLabel => 'PIN';

  @override
  String get pinRepeatLabel => 'Powtórz PIN';

  @override
  String pinChooseTitle(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: 'Wybierz $digits-cyfrowy PIN',
      many: 'Wybierz $digits-cyfrowy PIN',
      few: 'Wybierz $digits-cyfrowy PIN',
    );
    return '$_temp0';
  }

  @override
  String get pinConfirmTitle => 'Wpisz PIN ponownie';

  @override
  String get pinChooseDifferent => 'Wybierz inny PIN';

  @override
  String get pinMismatch => 'Kody PIN nie są zgodne. Wybierz PIN ponownie.';

  @override
  String get pinBiometricsIconLabel => 'Biometria';

  @override
  String get pinBiometricsQuestion => 'Odblokowywać biometrią?';

  @override
  String get pinBiometricsEnable => 'Użyj biometrii';

  @override
  String get pinBiometricsNotNow => 'Nie teraz';

  @override
  String pinWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nieprawidłowy PIN. Pozostało $count próby do czasowej blokady.',
      many: 'Nieprawidłowy PIN. Pozostało $count prób do czasowej blokady.',
      few: 'Nieprawidłowy PIN. Pozostały $count próby do czasowej blokady.',
      one: 'Nieprawidłowy PIN. Pozostała $count próba do czasowej blokady.',
    );
    return '$_temp0';
  }

  @override
  String pinWrongWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Nieprawidłowy PIN. Następna próba zostanie sprawdzona po $count sekundy.',
      many:
          'Nieprawidłowy PIN. Następna próba zostanie sprawdzona po $count sekundach.',
      few:
          'Nieprawidłowy PIN. Następna próba zostanie sprawdzona po $count sekundach.',
      one:
          'Nieprawidłowy PIN. Następna próba zostanie sprawdzona po $count sekundzie.',
    );
    return '$_temp0';
  }

  @override
  String pinWrongWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Nieprawidłowy PIN. Następna próba zostanie sprawdzona po $count minuty.',
      many:
          'Nieprawidłowy PIN. Następna próba zostanie sprawdzona po $count minutach.',
      few:
          'Nieprawidłowy PIN. Następna próba zostanie sprawdzona po $count minutach.',
      one:
          'Nieprawidłowy PIN. Następna próba zostanie sprawdzona po $count minucie.',
    );
    return '$_temp0';
  }

  @override
  String pinCheckingSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sprawdzanie PIN-u za $count sekundy…',
      many: 'Sprawdzanie PIN-u za $count sekund…',
      few: 'Sprawdzanie PIN-u za $count sekundy…',
      one: 'Sprawdzanie PIN-u za $count sekundę…',
    );
    return '$_temp0';
  }

  @override
  String pinCheckingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sprawdzanie PIN-u za $count minuty…',
      many: 'Sprawdzanie PIN-u za $count minut…',
      few: 'Sprawdzanie PIN-u za $count minuty…',
      one: 'Sprawdzanie PIN-u za $count minutę…',
    );
    return '$_temp0';
  }

  @override
  String get pinChecking => 'Sprawdzanie PIN-u…';

  @override
  String get pinPromptTitle => 'Wpisz PIN';

  @override
  String get pinUseBiometrics => 'Użyj biometrii';

  @override
  String get pinForgot => 'Nie pamiętasz PIN-u?';

  @override
  String get pinResetTitle => 'Zapomniany PIN';

  @override
  String get pinResetConfirm => 'Fraza odzyskiwania jest zapisana';

  @override
  String get pinResetKeep => 'Zachowaj portfel';

  @override
  String get pinResetDelete => 'Usuń portfel';

  @override
  String get launchTryAgain => 'Spróbuj ponownie';

  @override
  String get sendAmountNegative => 'Kwota nie może być ujemna.';

  @override
  String sendAmountAmbiguous(String asWhole, String asDecimal) {
    return 'Wpisz $asWhole lub $asDecimal, aby kwota była jednoznaczna.';
  }

  @override
  String get sendAmountUnclear =>
      'Wpisz kwotę bez separatorów, np. 1234,5, aby była jednoznaczna.';

  @override
  String get sendAmountNoPrice => 'Brak aktualnej ceny. Wpisz kwotę w EPIC.';

  @override
  String get sendAmountEnterFiatExample => 'Wpisz kwotę, np. 10,50';

  @override
  String get sendAmountTooLarge =>
      'To więcej EPIC, niż kiedykolwiek będzie istnieć. Sprawdź kwotę.';

  @override
  String get sendAmountZero => 'Wpisz kwotę większą od zera.';

  @override
  String get scanQrTooltip => 'Zeskanuj kod';

  @override
  String get sendScanButton => 'Skanuj';

  @override
  String get sendChooseContactTooltip => 'Wybierz kontakt';

  @override
  String get sendContactsButton => 'Kontakty';

  @override
  String sendAmountLabel(String unit) {
    return 'Kwota ($unit)';
  }

  @override
  String get sendMax => 'Maks.';

  @override
  String sendMessageCounter(int used, int limit) {
    return '$used/$limit';
  }

  @override
  String get sendCopyPasteInstead => 'Albo skopiuj i wklej';

  @override
  String get sendSlateBoxTitle => 'Tekst płatności';

  @override
  String get sendPasteResponseLabel => 'Wklej odpowiedź odbiorcy';

  @override
  String get sendPasteResponseMissing => 'Wklej tekst odpowiedzi od odbiorcy.';

  @override
  String get slateFinishPayment => 'Sfinalizuj płatność';

  @override
  String sendResultAutoCancel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Jeśli po $days dnia płatność nadal nie będzie zakończona, anuluje się sama, a kwota zostanie odblokowana. Aby zatrzymać ją wcześniej, otwórz płatność i dotknij „Anuluj płatność”.',
      many:
          'Jeśli po $days dniach płatność nadal nie będzie zakończona, anuluje się sama, a kwota zostanie odblokowana. Aby zatrzymać ją wcześniej, otwórz płatność i dotknij „Anuluj płatność”.',
      few:
          'Jeśli po $days dniach płatność nadal nie będzie zakończona, anuluje się sama, a kwota zostanie odblokowana. Aby zatrzymać ją wcześniej, otwórz płatność i dotknij „Anuluj płatność”.',
      one:
          'Jeśli po $days dniu płatność nadal nie będzie zakończona, anuluje się sama, a kwota zostanie odblokowana. Aby zatrzymać ją wcześniej, otwórz płatność i dotknij „Anuluj płatność”.',
    );
    return '$_temp0';
  }

  @override
  String sendResultFeeChanged(String charged, String reviewed) {
    return 'Pobrano opłatę $charged zamiast wcześniej pokazanej $reviewed, ponieważ przy wysyłce portfel ponownie dobrał monety.';
  }

  @override
  String get sendResultNoteNotSaved =>
      'Nie udało się zapisać notatki. Możesz ją dodać, otwierając płatność.';

  @override
  String get sendHelp => 'Pomoc';

  @override
  String get sendReviewTotal => 'Razem';

  @override
  String sendReviewSendButton(String amount) {
    return 'Wyślij $amount';
  }

  @override
  String get sendReviewEdit => 'Edytuj';

  @override
  String get slateFileTitle => 'Plik płatności';

  @override
  String get slateWrongPayment =>
      'Ten plik odpowiedzi dotyczy innej płatności. Otwórz plik odpowiedzi do tej płatności.';

  @override
  String get slateNotTransactionFile => 'To nie jest plik płatności.';

  @override
  String get slateRefusedNotSent =>
      'Ten plik odpowiedzi dotyczy płatności, której ten portfel nie wysłał. Odeślij go nadawcy pliku płatności.';

  @override
  String get slateRefusedAlready =>
      'Ta płatność została już odebrana albo anulowana w tym portfelu. Poproś nadawcę o nowy plik płatności.';

  @override
  String get slateRefusedCancelled =>
      'Ta płatność została anulowana w tym portfelu, więc odpowiedź nie może jej dokończyć. Aby zapłacić, wyślij ją ponownie.';

  @override
  String get slateReading => 'Odczytywanie pliku';

  @override
  String get slateReadingQr => 'Odczytywanie płatności';

  @override
  String get slateFileTooLarge =>
      'Ten plik jest za duży, aby mógł być plikiem płatności.';

  @override
  String slatePostedHeadline(String amount) {
    return 'Płatność na kwotę $amount opublikowana w sieci.';
  }

  @override
  String slatePostedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pokaże się jako „Zakończona” po $count potwierdzenia.',
      many: 'Pokaże się jako „Zakończona” po $count potwierdzeniach.',
      few: 'Pokaże się jako „Zakończona” po $count potwierdzeniach.',
      one: 'Pokaże się jako „Zakończona” po $count potwierdzeniu.',
    );
    return '$_temp0';
  }

  @override
  String slateRepeatedBody(String amount) {
    return 'Ta płatność została już przyjęta, więc to ta sama odpowiedź, a nie druga płatność. Kwota $amount dotrze, gdy nadawca ją sfinalizuje i trafi ona do łańcucha.';
  }

  @override
  String slateIncomingResponse(String amount, String fee) {
    return 'Odpowiedź odbiorcy na płatność z tego portfela: $amount (opłata $fee).';
  }

  @override
  String get slateIncomingResponseHint =>
      'Sfinalizuj ją, aby wysłać płatność do sieci.';

  @override
  String slateHandOverFailed(String file) {
    return 'Nie udało się zapisać ani udostępnić pliku $file. Spróbuj ponownie.';
  }

  @override
  String get slateSaveToDevice => 'Zapisz na urządzeniu';

  @override
  String slateSaved(String file) {
    return 'Zapisano $file';
  }

  @override
  String get slateSaveDialogTitle => 'Zapisz plik płatności';

  @override
  String get slateOpenDialogTitle => 'Otwórz plik płatności';

  @override
  String get slateNotPostedTitle => 'Jeszcze nie w sieci';

  @override
  String get slateNotPostedBody =>
      'Płatność jest sfinalizowana, ale sieć jeszcze jej nie przyjęła. Opublikuj ją ponownie z ekranu płatności; nie wysyłaj jej drugi raz.';

  @override
  String get slateOpenPayment => 'Otwórz płatność';

  @override
  String get scanQrTitle => 'Zeskanuj kod';

  @override
  String get scanQrHint => 'Skieruj aparat na kod QR odbiorcy.';

  @override
  String get devicesScanHint =>
      'Skieruj aparat na kod QR na drugim urządzeniu.';

  @override
  String get scanPhraseFoundQr =>
      'Ten kod QR zawiera frazę odzyskiwania. Zachowaj ją w tajemnicy.';

  @override
  String get scanPhraseFoundPasted =>
      'To jest fraza odzyskiwania, więc nie została wklejona. Zachowaj ją w tajemnicy.';

  @override
  String get scanQrPhraseHint => 'Skieruj aparat na kod QR frazy odzyskiwania.';

  @override
  String get restoreScanNoPhrase =>
      'Ten kod QR nie zawiera frazy odzyskiwania.';

  @override
  String get scanQrCameraDenied =>
      'Dostęp do aparatu jest wyłączony. Zezwól na niego w ustawieniach urządzenia lub wklej adres.';

  @override
  String get scanQrCameraFailed =>
      'Nie udało się uruchomić aparatu. Wklej adres albo spróbuj ponownie.';

  @override
  String get scanQrTryAgain => 'Spróbuj ponownie';

  @override
  String get scanQrBack => 'Wstecz';

  @override
  String get qrShowReplyAsQr => 'Pokaż odpowiedź jako QR';

  @override
  String get qrShowTitlePayment => 'Kod QR płatności';

  @override
  String get qrShowTitleReply => 'Kod QR odpowiedzi';

  @override
  String get qrHiddenTitle => 'Ukryty, dopóki go nie pokażesz';

  @override
  String get qrHiddenBodyPayment =>
      'Kto zeskanuje go pierwszy, może przyjąć tę płatność. Pokaż go tylko osobie, której płacisz.';

  @override
  String get qrShow => 'Pokaż kod QR';

  @override
  String get qrShowAgain => 'Pokaż ponownie';

  @override
  String get qrHide => 'Ukryj';

  @override
  String qrCountdownLabel(int seconds) {
    return 'Kod pojawi się za $seconds';
  }

  @override
  String qrPartOf(int part, int count) {
    return 'Część $part z $count';
  }

  @override
  String qrSecondsLeft(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Zostało $seconds sekundy',
      many: 'Zostało $seconds sekund',
      few: 'Zostały $seconds sekundy',
      one: 'Została $seconds sekunda',
    );
    return '$_temp0';
  }

  @override
  String get qrHoldHint => 'Przyłóż aparat drugiego urządzenia do tego kodu.';

  @override
  String get qrSecureLine => 'Zrzuty ekranu są wyłączone na tym ekranie';

  @override
  String qrTimedOutTitle(int seconds) {
    return 'Ukryty po $seconds s';
  }

  @override
  String get qrTimedOutBody =>
      'Pokaż go ponownie, gdy drugie urządzenie będzie gotowe.';

  @override
  String get qrAwayTitle => 'Ukryty, gdy aplikacji nie było na ekranie';

  @override
  String get qrAwayBody => 'Kod ukrywa się, gdy aplikacja opuści ekran.';

  @override
  String qrSemanticsPayment(String state) {
    return 'Kod QR płatności, $state';
  }

  @override
  String qrSemanticsReply(String state) {
    return 'Kod QR odpowiedzi, $state';
  }

  @override
  String get qrStateHidden => 'ukryty';

  @override
  String get qrStateShowing => 'widoczny';

  @override
  String get qrScanPayment => 'Skanuj kod QR płatności';

  @override
  String get qrScanReply => 'Skanuj odpowiedź';

  @override
  String get qrScanAimPayment => 'Skieruj aparat na kod na drugim urządzeniu.';

  @override
  String get qrScanSteady => 'Trzymaj stabilnie albo podejdź trochę bliżej.';

  @override
  String get qrScanGot => 'Kod odczytany';

  @override
  String qrScanCount(int got, int count) {
    return '$got z $count';
  }

  @override
  String get qrScanCountLabel => 'Odczytane części';

  @override
  String get qrScanNotPayment =>
      'To nie jest kod płatności. Zeskanuj kod płatności na drugim urządzeniu.';

  @override
  String get qrScanNotReply =>
      'To nie jest kod odpowiedzi. Zeskanuj kod odpowiedzi na drugim urządzeniu.';

  @override
  String get qrScanOtherPayment =>
      'Ten kod należy do innej płatności. Skanowanie zaczyna się od nowa.';

  @override
  String get qrScanTorch => 'Latarka';

  @override
  String qrScanZoom(String factor) {
    return 'Powiększenie $factor×';
  }

  @override
  String get qrScanCameraDenied =>
      'Dostęp do aparatu jest wyłączony. Zezwól na niego w ustawieniach urządzenia lub otwórz plik.';

  @override
  String get qrScanCameraFailed =>
      'Nie udało się uruchomić aparatu. Spróbuj ponownie albo otwórz plik.';

  @override
  String get qrScanOpenSettings => 'Otwórz ustawienia';

  @override
  String get qrScanOpenFileInstead => 'Zamiast tego otwórz plik';

  @override
  String get qrScanAgain => 'Skanuj ponownie';

  @override
  String get slateWrongPaymentQr =>
      'Ta odpowiedź dotyczy innej płatności. Zeskanuj odpowiedź do tej płatności.';

  @override
  String get slateScannedReplyTitle => 'Zeskanowana odpowiedź';

  @override
  String get slateAcceptedHeadlineQr => 'Przyjęto. Pokaż odpowiedź nadawcy.';

  @override
  String get methodQr => 'Płatność QR';

  @override
  String get methodArtCaptionQr => 'Osobiście';

  @override
  String get methodSendQrTitle => 'Dla urządzenia obok ciebie.';

  @override
  String get methodSendQrLine =>
      'Pokaż kod na tym ekranie, potem zeskanuj aparatem kod odpowiedzi.';

  @override
  String get methodReceiveQrTitle => 'Zeskanuj ekran płacącego.';

  @override
  String get methodReceiveQrLine =>
      'Przyjmij płatność, potem w ten sam sposób pokaż kod odpowiedzi.';

  @override
  String get receiveQrTitle => 'Drugie urządzenie jest obok?';

  @override
  String get receiveQrBody =>
      'Albo poproś o kwotę i pokaż ją jako kod QR, który płacący zeskanuje.';

  @override
  String get advTransactionFiles => 'Bezpośrednio · Przesyłanie pliku';

  @override
  String get sendMakeQr => 'Utwórz kod QR płatności';

  @override
  String sendQrPinReason(String amount) {
    return 'Wpisz PIN, aby utworzyć kod QR płatności na $amount.';
  }

  @override
  String get sendQrHint =>
      'Pokaż kod urządzeniu odbiorcy, potem zeskanuj odpowiedź.';

  @override
  String get sendCancelRuleQr =>
      'Można anulować do chwili zeskanowania odpowiedzi.';

  @override
  String get qrStatusSendHidden => 'Pokaż to odbiorcy.';

  @override
  String get qrStatusSendShowing =>
      'Oczekiwanie, aż odbiorca zeskanuje kod. Potem zeskanuj odpowiedź.';

  @override
  String get qrStatusHiddenAgain => 'Ukryty';

  @override
  String get qrStatusReplyHidden => 'Ukryty';

  @override
  String get qrStatusReplyShowing => 'Oczekiwanie, aż nadawca zeskanuje kod.';

  @override
  String get qrStatusReceivedWaiting =>
      'Płatność odebrana. Oczekiwanie, aż nadawca zeskanuje kod i ją opublikuje.';

  @override
  String qrStatusPosted(int got, int target) {
    return 'Opublikowano. Potwierdzanie $got/$target';
  }

  @override
  String get qrStatusReceived => 'Odebrano.';

  @override
  String qrScanProgress(int got, int count) {
    return 'Zeskanowano $got z $count. Trzymaj kod w kadrze.';
  }

  @override
  String get qrScanReplyScanned => 'Odpowiedź zeskanowana.';

  @override
  String get qrScanPosting => 'Odpowiedź zeskanowana. Publikowanie…';

  @override
  String get qrScanPosted => 'Opublikowano.';

  @override
  String get contactsTitle => 'Kontakty';

  @override
  String get contactsPickTitle => 'Wybierz kontakt';

  @override
  String get contactsAdd => 'Dodaj kontakt';

  @override
  String get contactsNameMissing => 'Wpisz nazwę.';

  @override
  String contactsDeleteTitle(String name) {
    return 'Usunąć kontakt $name?';
  }

  @override
  String get contactsDeleteBody =>
      'Adres zostanie usunięty z Kontaktów. Nie wpłynie to na wcześniejsze płatności.';

  @override
  String get contactsKeep => 'Zachowaj';

  @override
  String get contactsEditTitle => 'Edytuj kontakt';

  @override
  String get contactsNewTitle => 'Nowy kontakt';

  @override
  String get contactsDeleteTooltip => 'Usuń kontakt';

  @override
  String get contactsNameLabel => 'Nazwa';

  @override
  String contactsDuplicate(String name) {
    return 'Ten adres jest już zapisany jako $name.';
  }

  @override
  String get contactsNoteLabel => 'Notatka (opcjonalnie)';

  @override
  String get contactsSave => 'Zapisz kontakt';

  @override
  String get contactsAddressMissing => 'Wpisz adres.';

  @override
  String contactsUrlIncomplete(String example) {
    return 'Wpisz pełny URL portfela, np. $example';
  }

  @override
  String get contactsAddressInvalidAny =>
      'To nie jest prawidłowy adres. Użyj adresu Epicbox (es5x…@serwer), adresu Link (https://…), adresu onion (….onion) lub linku epic1 (epic:epic1…).';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsSectionDisplay => 'Wygląd';

  @override
  String get settingsCurrency => 'Waluta';

  @override
  String settingsCurrencyWithCode(String name, String code) {
    return '$name ($code)';
  }

  @override
  String get settingsShowPrices => 'Pokazuj ceny';

  @override
  String get settingsTheme => 'Motyw';

  @override
  String get settingsThemeSystem => 'Systemowy';

  @override
  String get settingsThemeLight => 'Jasny';

  @override
  String get settingsThemeDark => 'Ciemny';

  @override
  String get settingsPricesOnNotice =>
      'Ceny pochodzą od BT Labs. Pobierana jest cała lista cen, więc wybrana waluta zostaje na tym urządzeniu.';

  @override
  String get settingsSectionSecurity => 'Bezpieczeństwo';

  @override
  String get settingsChangePin => 'Zmień PIN';

  @override
  String get settingsBiometricsOff => 'Wyłączono odblokowanie biometryczne';

  @override
  String get settingsBiometricsFailed =>
      'Nie skonfigurowano odblokowania biometrycznego';

  @override
  String get settingsBiometricsPinReason =>
      'Wpisz PIN, aby włączyć odblokowanie biometryczne.';

  @override
  String get settingsAutoLock => 'Automatyczna blokada';

  @override
  String get settingsBackupPhrase => 'Zabezpiecz frazę odzyskiwania';

  @override
  String get settingsPhraseConfirmed => 'Fraza odzyskiwania potwierdzona';

  @override
  String get settingsSectionHistory => 'Dane portfela';

  @override
  String get settingsExportHistory => 'Eksportuj dane portfela';

  @override
  String get settingsSectionWallet => 'Ten portfel';

  @override
  String get settingsContacts => 'Kontakty';

  @override
  String get settingsInvoices => 'Faktury';

  @override
  String get settingsRescan => 'Sprawdź saldo';

  @override
  String get settingsRescanFinished => 'Saldo sprawdzone';

  @override
  String get settingsRescanTitle => 'Sprawdź saldo';

  @override
  String get settingsRescanBody =>
      'Ponownie szuka w łańcuchu monet tego portfela.';

  @override
  String get settingsRescanButton => 'Sprawdź';

  @override
  String get settingsRescanMoreOptions => 'Więcej opcji';

  @override
  String get settingsDeleteWallet => 'Usuń portfel';

  @override
  String get settingsDeleteDuringScan =>
      'Przed usunięciem portfela poczekaj na zakończenie skanowania.';

  @override
  String get settingsDeletePinReason => 'Wpisz PIN, aby usunąć ten portfel.';

  @override
  String get settingsDeleteTitle => 'Usunąć ten portfel?';

  @override
  String get settingsDeleteBody =>
      'Portfel, jego historia i PIN zostaną usunięte z tego urządzenia. Przywrócisz go frazą odzyskiwania.';

  @override
  String get settingsDeleteHavePhrase => 'Fraza odzyskiwania jest zapisana';

  @override
  String get settingsDeleteConfirmWord => 'skasuj';

  @override
  String settingsDeleteTypeToConfirm(String word) {
    return 'Wpisz „$word”, aby potwierdzić';
  }

  @override
  String get settingsDeleteKeep => 'Zachowaj portfel';

  @override
  String get settingsDeleteConfirm => 'Usuń portfel';

  @override
  String get settingsSectionAbout => 'O aplikacji';

  @override
  String get settingsVersion => 'Wersja';

  @override
  String get settingsAboutNetwork => 'Sieć';

  @override
  String get settingsCheckUpdates => 'Sprawdź aktualizacje';

  @override
  String settingsUpdatesFrom(String store) {
    return 'Aktualizacje dostarcza $store.';
  }

  @override
  String get settingsHelp => 'Pomoc';

  @override
  String get settingsSendFeedback => 'Zgłoś problem';

  @override
  String get settingsSourceCode => 'Kod źródłowy';

  @override
  String get settingsPrivacyPolicy => 'Polityka prywatności';

  @override
  String get settingsLicences => 'Licencje';

  @override
  String get licencesFlutter =>
      'Flutter i jego pakiety Dart: BSD 3-Clause i podobne liberalne licencje.';

  @override
  String get licencesLepic =>
      'LEPIC, biblioteka portfela Epic Cash: Apache-2.0, z forkiem secp256k1-zkp Epic Cash (CC0) i pakietami Rust na licencjach MIT lub Apache-2.0, m.in. tokio, rustls, rusqlite i blake2.';

  @override
  String get licencesTor =>
      'Tor: GNU General Public License, wersja 3. Źródło podano poniżej.';

  @override
  String get licencesFonts =>
      'Czcionki Montserrat, JetBrains Mono, Geist, Geist Mono i Noto Sans Thai: SIL Open Font License 1.1.';

  @override
  String get licencesFull => 'Wszystkie teksty licencji';

  @override
  String licencesPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count licencji',
      many: '$count licencji',
      few: '$count licencje',
      one: '$count licencja',
    );
    return '$_temp0';
  }

  @override
  String get settingsCopyLink => 'Kopiuj link';

  @override
  String get settingsPinTitle => 'Zmień PIN';

  @override
  String get settingsPinEnterCurrent => 'Wpisz obecny PIN';

  @override
  String get settingsPinCurrentLabel => 'Obecny PIN';

  @override
  String settingsPinChooseNew(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: 'Wybierz nowy $digits-cyfrowy PIN',
      many: 'Wybierz nowy $digits-cyfrowy PIN',
      few: 'Wybierz nowy $digits-cyfrowy PIN',
    );
    return '$_temp0';
  }

  @override
  String get settingsPinChanged => 'Zmieniono PIN';

  @override
  String get settingsPinChangedBiometricsOff =>
      'Zmieniono PIN. Odblokowanie biometryczne jest wyłączone; włącz je ponownie poniżej.';

  @override
  String get helpTitle => 'Pomoc';

  @override
  String get feedbackTitle => 'Zgłoś problem';

  @override
  String get feedbackIntro => 'Opisz, co poszło nie tak lub co można poprawić.';

  @override
  String get feedbackMessageLabel => 'Co się stało';

  @override
  String get feedbackMessageMissing => 'Napisz kilka słów o tym, co się stało.';

  @override
  String get feedbackAttachLogs => 'Dołącz logi';

  @override
  String get feedbackAttachLogsHint =>
      'Najnowsza część logu aplikacji, bez frazy odzyskiwania, PIN-u i innych poufnych danych.';

  @override
  String get feedbackPreviewButton => 'Co zostanie wysłane';

  @override
  String get feedbackSend => 'Wyślij';

  @override
  String get feedbackShareOrSaveInstead => 'Udostępnij lub zapisz';

  @override
  String get feedbackFileExplanation =>
      'Z opinii powstanie plik tekstowy do udostępnienia lub zapisania.';

  @override
  String get feedbackShareOrSave => 'Udostępnij lub zapisz';

  @override
  String get feedbackShareHint => 'Przekaż plik innej aplikacji';

  @override
  String get feedbackSaveToDevice => 'Zapisz na urządzeniu';

  @override
  String get feedbackSaveDialogTitle => 'Zapisz opinię';

  @override
  String feedbackSavedFile(String name) {
    return 'Zapisano $name';
  }

  @override
  String get feedbackSent => 'Opinia wysłana. Dziękujemy.';

  @override
  String get feedbackThanks => 'Dziękujemy za opinię.';

  @override
  String feedbackServerAnswered(int status) {
    return 'Serwer opinii odpowiedział kodem $status.';
  }

  @override
  String get feedbackServerNoAnswer => 'Serwer opinii nie odpowiedział.';

  @override
  String get feedbackServerUnreachable =>
      'Nie można połączyć się z serwerem opinii.';

  @override
  String get feedbackPreviewTitle => 'Co zostanie wysłane';

  @override
  String get settingsSectionPrivacy => 'Prywatność';

  @override
  String get settingsSectionPrivacyNetwork => 'Prywatność i sieć';

  @override
  String get settingsSectionNetworkPrivacy => 'Sieć i prywatność';

  @override
  String get netPageServers => 'Serwery';

  @override
  String get settingsSectionHelpFeedback => 'Pomoc';

  @override
  String get settingsExperimentTag => 'Eksperyment';

  @override
  String get settingsStateBackUp => 'Zapisz frazę odzyskiwania';

  @override
  String get settingsStateNotBackedUp => 'Jeszcze nie zapisano';

  @override
  String settingsStateJoin(String a, String b) {
    return '$a · $b';
  }

  @override
  String get settingsUseStatusSiteSubtitle =>
      'Pokazuje, które węzły i serwery Epicbox są online, z publicznej listy na status.btlabs.uk.';

  @override
  String get txStepStarted => 'Rozpoczęto płatność';

  @override
  String get txStepAccepted => 'Odbiorca podpisał';

  @override
  String get txStepPosted => 'Opublikowano w sieci';

  @override
  String get txStepConfirming => 'Potwierdzanie';

  @override
  String get txStepConfirmed => 'Potwierdzona';

  @override
  String get txStepArrived => 'Płatność dotarła';

  @override
  String get txStepSenderFinished => 'Podpisana i odesłana';

  @override
  String get fileHelpTitle => 'Jak działa plik płatności';

  @override
  String get fileHelpYou => 'Ty';

  @override
  String get fileHelpFriend => 'Znajomy';

  @override
  String get fileHelpSendStep1 => 'Tworzysz plik płatności.';

  @override
  String get fileHelpSendStep2 =>
      'Wyślij go odbiorcy dowolną drogą, na przykład przez komunikator lub na pendrivie.';

  @override
  String get fileHelpSendStep3 =>
      'Odbiorca otwiera go i odsyła plik odpowiedzi.';

  @override
  String get fileHelpSendStep4 =>
      'Otwierasz plik odpowiedzi i płatność jest w drodze.';

  @override
  String get fileHelpReceiveStep1 => 'Nadawca tworzy plik płatności.';

  @override
  String get fileHelpReceiveStep2 =>
      'Plik dociera dowolną drogą, na przykład przez komunikator lub na pendrivie.';

  @override
  String get fileHelpReceiveStep3 =>
      'Otwórz go w tym portfelu i odeślij plik odpowiedzi.';

  @override
  String get fileHelpReceiveStep4 =>
      'Nadawca otwiera plik odpowiedzi i płatność jest w drodze.';

  @override
  String fileHelpStepOf(int step, int count) {
    return 'Krok $step z $count';
  }

  @override
  String get fileHelpPause => 'Wstrzymaj animację';

  @override
  String get fileHelpPlay => 'Odtwórz animację';

  @override
  String get postWayTitle => 'Publikowanie płatności';

  @override
  String get postWayStem => 'Najpierw po cichu';

  @override
  String get postWayFluff => 'Od razu';

  @override
  String get postWayStemText =>
      'Najpierw przekazywana od węzła do węzła, potem ogłaszana wszystkim węzłom. Ukrywa, od którego węzła wyszła. Potwierdzenie może potrwać nieco dłużej.';

  @override
  String get postWayFluffText =>
      'Od razu ogłaszana wszystkim węzłom. Może zostać potwierdzona nieco szybciej. Łatwiej ustalić, od którego węzła wyszła.';

  @override
  String get postWayLine => 'Jak gotowa płatność trafia do sieci.';

  @override
  String get postWayHint =>
      'Jak gotowa płatność trafia do sieci. „Najpierw po cichu” przekazuje ją od węzła do węzła, a potem ogłasza. „Od razu” ogłasza ją wszystkim węzłom natychmiast.';

  @override
  String get postWayHelpOpen => 'Jak działa publikowanie';

  @override
  String get postWayHelpTitle => 'Jak płatność trafia do sieci';

  @override
  String get postWayPicShow => 'Pokaż na obrazku';

  @override
  String get postWayPicStemHops => 'Przekazywana po cichu, węzeł po węźle';

  @override
  String get postWayPicStemSpread =>
      'Potem zakreślony węzeł ogłasza ją wszystkim węzłom';

  @override
  String get postWayPicFluffSpread =>
      'Węzeł portfela od razu ogłasza ją wszystkim węzłom';

  @override
  String get postWayPicStemStill =>
      'Przekazana po cichu, potem ogłoszona przez zakreślony węzeł';

  @override
  String get postWayPicWallet => 'Portfel';

  @override
  String get postWayPicStemA11y =>
      'Obrazek: płatność przechodzi z portfela do jego węzła, kolejno przez trzy węzły, a ostatni z nich ogłasza ją wszystkim węzłom.';

  @override
  String get postWayPicFluffA11y =>
      'Obrazek: płatność przechodzi z portfela do jego węzła, a ten węzeł od razu ogłasza ją wszystkim węzłom.';

  @override
  String get sendStepAmount => 'Kwota';

  @override
  String get sendStepReview => 'Sprawdź';

  @override
  String get sendHowItWorks => 'Jak to działa';

  @override
  String get sendAddressMissing => 'Wpisz adres.';

  @override
  String get sendAddressIncomplete => 'Ten adres wygląda na niepełny.';

  @override
  String get sendAddressNotEpic => 'To nie jest adres Epicbox.';

  @override
  String get sendNewRecipient => 'Nowy odbiorca';

  @override
  String get sendSaveContact => 'Zapisz jako kontakt';

  @override
  String get sendRecent => 'Ostatnio';

  @override
  String sendTo(String who) {
    return 'Do $who';
  }

  @override
  String get sendAddNote => 'Dodaj wiadomość';

  @override
  String get sendNoteLabel => 'Wiadomość';

  @override
  String get sendNoteHelper => 'Odbiorca ją zobaczy.';

  @override
  String get sendReviewMessageKept =>
      'Odbiorca ją zobaczy. Kopia zostaje jako prywatna notatka.';

  @override
  String get sendNetworkFee => 'Opłata sieciowa';

  @override
  String get sendChecking => 'Sprawdzanie…';

  @override
  String get sendReady => 'Gotowe do wysłania';

  @override
  String get sendNodeDown => 'Nie można teraz połączyć się z siecią.';

  @override
  String sendRelayDown(String relay) {
    return 'Serwer Epicbox odbiorcy ($relay) nie odpowiada.';
  }

  @override
  String get sendPayWithFile => 'Zapłać plikiem';

  @override
  String get sendAnyway => 'Wyślij mimo to';

  @override
  String sendTrackWaitingFor(String name) {
    return 'Oczekiwanie na portfel: $name';
  }

  @override
  String get sendTrackIfNot => 'A jeśli się nie zakończy?';

  @override
  String get sendTrackCancelled => 'Ta płatność została anulowana.';

  @override
  String get sendNoCoins => 'Jeszcze brak monet do wysłania.';

  @override
  String get sendFileTitle => 'Bezpośrednio · Przesyłanie pliku';

  @override
  String get sendMakeFile => 'Utwórz plik płatności';

  @override
  String sendFileOnHold(String amount) {
    return '$amount zablokowane';
  }

  @override
  String get sendFileWaitingReply => 'Oczekiwanie na plik odpowiedzi';

  @override
  String get sendOpenReply => 'Otwórz plik odpowiedzi';

  @override
  String get handshakeRequest => 'Faktura';

  @override
  String get handshakeYou => 'Ten portfel';

  @override
  String get handshakeThem => 'Drugi portfel';

  @override
  String get handshakeNetwork => 'Sieć';

  @override
  String get handshakePay1 =>
      'Ten portfel wysyła płatność na serwer Epicbox. Monety zostają zablokowane.';

  @override
  String get handshakePay2 =>
      'Serwer przekazuje ją dalej. Portfel odbiorcy dodaje swoją część i podpisuje.';

  @override
  String get handshakeFinish => 'Ten portfel kończy ją i publikuje w sieci.';

  @override
  String get handshakeConfirm => 'Sieć ją potwierdza.';

  @override
  String get handshakeReq1 => 'Ten portfel wysyła fakturę na serwer Epicbox.';

  @override
  String get handshakeReq2 =>
      'Serwer przekazuje ją dalej. Gdy płacący ją zatwierdzi, portfel płacącego dodaje monety i podpisuje.';

  @override
  String get handshakeRelay => 'Serwer Epicbox';

  @override
  String get handshakeFile => 'Przesyłanie pliku';

  @override
  String get handshakeBack => 'Drugi portfel odsyła ją na serwer Epicbox.';

  @override
  String get handshakeRelayBack =>
      'Serwer przekazuje ją z powrotem do tego portfela.';

  @override
  String get handshakeFile1 =>
      'Ten portfel zapisuje plik płatności. Wyślij go odbiorcy w dowolnej aplikacji.';

  @override
  String get handshakeFile2 =>
      'Portfel odbiorcy otwiera go, dodaje swoją część, podpisuje i zapisuje plik odpowiedzi.';

  @override
  String get handshakeFile3 => 'Odbiorca odsyła plik odpowiedzi.';

  @override
  String get handshakeFile4 => 'Otwórz plik odpowiedzi w tym portfelu.';

  @override
  String get handshakePrevious => 'Poprzedni krok';

  @override
  String get handshakeLink1 =>
      'Ten portfel wysyła płatność prosto do portfela odbiorcy, przez internet lub Tor. Monety zostają zablokowane.';

  @override
  String get handshakeLink2 =>
      'Portfel odbiorcy dodaje swoją część, podpisuje i odpowiada w tym samym połączeniu.';

  @override
  String get handshakeQr1 => 'Ten portfel pokazuje kod.';

  @override
  String get handshakeQr2 => 'Portfel odbiorcy go skanuje.';

  @override
  String get handshakeQr3 => 'Portfel odbiorcy pokazuje kod odpowiedzi.';

  @override
  String get handshakeQr4 => 'Skanujesz go.';

  @override
  String get handshakeQr5 => 'Ten portfel publikuje płatność w sieci.';

  @override
  String get handshakeQrR1 => 'Portfel płacącego pokazuje kod.';

  @override
  String get handshakeQrR2 => 'Ten portfel go skanuje.';

  @override
  String get handshakeQrR3 => 'Ten portfel pokazuje kod odpowiedzi.';

  @override
  String get handshakeQrR4 => 'Płacący go skanuje.';

  @override
  String get handshakeQrR5 => 'Portfel płacącego publikuje płatność w sieci.';

  @override
  String get handshakeNext => 'Następny krok';

  @override
  String sendRelayRefused(int days, String relay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Serwer Epicbox odbiorcy ($relay) jej nie przyjął. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dnia.',
      many:
          'Serwer Epicbox odbiorcy ($relay) jej nie przyjął. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dni.',
      few:
          'Serwer Epicbox odbiorcy ($relay) jej nie przyjął. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dni.',
      one:
          'Serwer Epicbox odbiorcy ($relay) jej nie przyjął. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dzień.',
    );
    return '$_temp0';
  }

  @override
  String sendRelayRefusedLost(String relay) {
    return 'Serwer Epicbox odbiorcy ($relay) jej nie przyjął. Sprawdź Portfel przed ponownym wysłaniem.';
  }

  @override
  String sendRelayRefusedNothing(String relay) {
    return 'Serwer Epicbox odbiorcy ($relay) jej nie przyjął. Nic nie zostało wysłane.';
  }

  @override
  String sendMailboxRefused(int days, String relay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Skrzynka $relay jej nie przyjęła. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dnia.',
      many:
          'Skrzynka $relay jej nie przyjęła. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dni.',
      few:
          'Skrzynka $relay jej nie przyjęła. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dni.',
      one:
          'Skrzynka $relay jej nie przyjęła. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dzień.',
    );
    return '$_temp0';
  }

  @override
  String sendMailboxRefusedLost(String relay) {
    return 'Skrzynka $relay jej nie przyjęła. Sprawdź Portfel przed ponownym wysłaniem.';
  }

  @override
  String sendMailboxRefusedNothing(String relay) {
    return 'Skrzynka $relay jej nie przyjęła. Nic nie zostało wysłane.';
  }

  @override
  String sendRefusedWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sekundy',
      many: '$count sekund',
      few: '$count sekund',
      one: '$count sekundy',
    );
    return 'Serwer poprosił o odczekanie $_temp0 przed następną próbą.';
  }

  @override
  String sendRefusedWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuty',
      many: '$count minut',
      few: '$count minut',
      one: '$count minuty',
    );
    return 'Serwer poprosił o odczekanie $_temp0 przed następną próbą.';
  }

  @override
  String get sendCancelAndFile => 'Anuluj i zapłać plikiem';

  @override
  String get sendLeaveIt => 'Zostaw na razie';

  @override
  String get sendSending => 'Wysyłanie…';

  @override
  String trackStepDone(String step) {
    return '$step, gotowe';
  }

  @override
  String trackStepNow(String step) {
    return '$step, teraz';
  }

  @override
  String trackStepLater(String step) {
    return '$step, później';
  }

  @override
  String balanceLineOnHold(String amount) {
    return '$amount zablokowane';
  }

  @override
  String balanceLineComingIn(String amount) {
    return '+$amount w drodze';
  }

  @override
  String get receiveTorAddressLabel => 'Adres Link · Tor';

  @override
  String get receiveTorQrLabel => 'Kod QR adresu Tor tego portfela';

  @override
  String get torStateOff => 'Odbieranie przez Tor wyłączone';

  @override
  String torStateStarting(int percent) {
    return 'Łączenie z Torem… $percent %';
  }

  @override
  String get torStatePublishing => 'Publikowanie adresu Tor tego portfela…';

  @override
  String get torStateReady => 'Odbieranie przez Tor włączone';

  @override
  String torStateNotReachable(String reason) {
    return 'Adres Tor tego portfela nie jest jeszcze osiągalny. $reason';
  }

  @override
  String get torFailureMissing => 'Ta aplikacja nie zawiera Tora.';

  @override
  String get torFailureStart => 'Tor się nie uruchomił.';

  @override
  String get torFailureNetwork =>
      'Tor nie mógł się połączyć. Ponów albo wyłącz Tor.';

  @override
  String get torFailureClock =>
      'Zegar urządzenia jest źle ustawiony. Tor potrzebuje właściwego czasu.';

  @override
  String get torFailureListener =>
      'Portfel nie mógł otworzyć swojego adresu Tor.';

  @override
  String get torFailureStopped => 'Tor się zatrzymał.';

  @override
  String get torFailurePublish => 'Nie udało się opublikować adresu Tor.';

  @override
  String get torFailureKeys => 'Tor nie przyjął klucza adresu portfela.';

  @override
  String get sendOnionIncomplete =>
      'To nie jest pełny adres Tor. Skopiuj go ponownie od odbiorcy.';

  @override
  String get sendTorUnavailable =>
      'Ta aplikacja nie wysyła przez Tor, więc nie da się tu zapłacić na adres Tor.';

  @override
  String get sendOverTor => 'Przez Tor';

  @override
  String get sendTorReady => 'Gotowe do wysłania przez Tor';

  @override
  String get sendTorReaching =>
      'Łączenie z portfelem odbiorcy przez Tor… Nie zamykaj aplikacji.';

  @override
  String sendTorNotReached(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Nie udało się połączyć z portfelem odbiorcy przez Tor. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dnia.',
      many:
          'Nie udało się połączyć z portfelem odbiorcy przez Tor. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dni.',
      few:
          'Nie udało się połączyć z portfelem odbiorcy przez Tor. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dni.',
      one:
          'Nie udało się połączyć z portfelem odbiorcy przez Tor. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dzień.',
    );
    return '$_temp0';
  }

  @override
  String get sendTorTryEpicbox =>
      'Epicbox dostarcza płatność także wtedy, gdy portfel odbiorcy jest offline.';

  @override
  String sendTorNothingSent(String reason) {
    return '$reason Nic nie zostało wysłane.';
  }

  @override
  String get sendTryAgain => 'Spróbuj ponownie';

  @override
  String get sendCancelPayment => 'Anuluj płatność';

  @override
  String get homeWalletBalance => 'Saldo';

  @override
  String get homeTileWaitingSender => 'Czeka na nadawcę';

  @override
  String get homeTileLocked => 'Zablokowane w wysyłkach';

  @override
  String get homeTileTotal => 'Razem';

  @override
  String get tourPhoneSemantics => 'Przewodnik po portfelu';

  @override
  String tourPhoneCounter(int current, int total) {
    return '$current z $total';
  }

  @override
  String get tourPhoneSkip => 'Pomiń przewodnik';

  @override
  String get tourPhoneBack => 'Wstecz';

  @override
  String get tourPhoneNext => 'Dalej';

  @override
  String get tourPhoneWalletTitle => 'Portfel';

  @override
  String get tourPhoneWalletText =>
      'Saldo z przyciskami Wyślij i Odbierz. Status w prawym górnym rogu pokazuje połączenie: dotknij go, by zobaczyć węzeł, skrzynki i Tor. Poniżej są ostatnie płatności.';

  @override
  String get tourPhoneSendTitle => 'Wyślij';

  @override
  String get tourPhoneSendText =>
      'Wklej lub zeskanuj adres lub link albo wybierz kontakt. Bez adresu zapłać osobiście kodem QR. Więcej metod: Ustawienia › Płatności. Najpierw jest podgląd.';

  @override
  String get tourPhoneReceiveTitle => 'Odbierz';

  @override
  String get tourPhoneReceiveText =>
      'Adres epic1 tego portfela do płatności przez Epicmail. Udostępnij go, aby dostać zapłatę. Stary adres Epicbox jest w wierszu poniżej; pliki płatności są pod pozycją Inne sposoby odbierania.';

  @override
  String get tourPhoneActivityTitle => 'Aktywność';

  @override
  String get tourPhoneActivityText =>
      'Każda płatność z postępem i szczegółami. Dotknij jednej, aby ją otworzyć.';

  @override
  String get tourPhoneInvoicesTitle => 'Faktury';

  @override
  String get tourPhoneInvoicesText =>
      'Zapłać fakturę, którą ktoś przysłał, albo poproś kogoś o płatność. Karty przełączają między jednym a drugim.';

  @override
  String get tourPhoneDevicesText =>
      'Używaj tego portfela na dwóch urządzeniach. Płać z dowolnego z nich; oba pokazują każdą płatność. Eksperyment.';

  @override
  String get tourPhoneNetworkText =>
      'Tryb połączenia, w tym Tylko Tor, i serwery, z których korzysta portfel. Dotknij serwera, aby go zmienić.';

  @override
  String get tourPhoneNetworkTextNoTor =>
      'Tryb połączenia i serwery, z których korzysta portfel. Dotknij serwera, aby go zmienić.';

  @override
  String get tourPhoneAdvancedTitle => 'Zaawansowane';

  @override
  String get tourAdvancedShowsText =>
      'Wyjścia i szczegóły techniczne są tutaj. Włącz to, czego potrzebujesz.';

  @override
  String get tourPhoneHelpTitle => 'Pomoc';

  @override
  String get tourPhoneHelpText =>
      'Tematy pomocy, Zgłoś problem i Pokaż przewodnik ponownie.';

  @override
  String get tourPhoneShowAgain => 'Pokaż przewodnik ponownie';

  @override
  String get homeDestActivity => 'Aktywność';

  @override
  String get homeDestOutputs => 'Wyjścia';

  @override
  String get txStatusReceived => 'Odebrano';

  @override
  String get txStatusSent => 'Wysłano';

  @override
  String sendFilePinReason(String amount) {
    return 'Wpisz PIN, aby utworzyć plik płatności na $amount.';
  }

  @override
  String get outputsTitle => 'Wyjścia';

  @override
  String get outputsSpendable => 'Do wydania';

  @override
  String get outputsConfirming => 'Potwierdzane';

  @override
  String get outputsLockedTile => 'Zablokowane w wysyłkach';

  @override
  String outputsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wyjścia',
      many: '$count wyjść',
      few: '$count wyjścia',
      one: '$count wyjście',
    );
    return '$_temp0';
  }

  @override
  String get outputsSplitButton => 'Podziel…';

  @override
  String get outputsConsolidateButton => 'Scal…';

  @override
  String get outputsSplitNeeds =>
      'Podział wymaga co najmniej 1 EPIC do wydania.';

  @override
  String get outputsConsolidateNeeds =>
      'Scalanie wymaga co najmniej 2 wyjść do wydania.';

  @override
  String outputsWaitLocked(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzenia',
      one: '$blocks potwierdzenie',
    );
    return 'Poczekaj, aż trwająca płatność będzie miała $_temp0.';
  }

  @override
  String get outputsStrategy => 'Strategia wysyłek';

  @override
  String get outputsSmallest => 'Najmniejsze';

  @override
  String get outputsAll => 'Wszystkie';

  @override
  String get outputsSmallestText =>
      'Wydaje najmniejsze wyjścia, które pokrywają kwotę; pozostałe zostają do wydania.';

  @override
  String get outputsAllText =>
      'Wydaje wszystkie wyjścia do wydania i zwraca jedno wyjście reszty. Wszystko jest zablokowane do potwierdzenia; potem jest mniej, ale większych wyjść.';

  @override
  String get outputsSplitChange => 'Podziel resztę';

  @override
  String outputsFilterAll(int count) {
    return 'Wszystkie $count';
  }

  @override
  String outputsFilterSpendable(int count) {
    return 'Do wydania $count';
  }

  @override
  String outputsFilterConfirming(int count) {
    return 'Potwierdzane $count';
  }

  @override
  String outputsFilterLocked(int count) {
    return 'Zablok. $count';
  }

  @override
  String get outputsShowSpent => 'Pokaż wydane';

  @override
  String get outputsHideSpent => 'Ukryj wydane';

  @override
  String get outputsWordSpendable => 'Do wydania';

  @override
  String get outputsWordConfirming => 'Potwierdzane';

  @override
  String get outputsWordFinalizing => 'Czeka na odpowiedź';

  @override
  String get outputsWordImmature => 'Dojrzewa';

  @override
  String get outputsWordMining => 'Kopanie';

  @override
  String get outputsWordLocked => 'Zablokowane';

  @override
  String get outputsWordSpent => 'Wydane';

  @override
  String get outputsMeanSpendable => 'Można wydać teraz.';

  @override
  String outputsMeanConfirming(int need) {
    return 'Potwierdzenia potrzebne do wydania: $need.';
  }

  @override
  String get outputsMeanFinalizing => 'Czeka, aż nadawca dokończy płatność.';

  @override
  String get outputsMeanImmature =>
      'Nagroda za kopanie. Można ją wydać po pewnym czasie.';

  @override
  String get outputsMeanMining =>
      'Nagroda za kopanie, jeszcze niepotwierdzona.';

  @override
  String get outputsMeanLocked => 'Jest wydawane przez trwającą płatność.';

  @override
  String get outputsMeanSpent => 'Już wydane.';

  @override
  String outputsNoteReceived(String date) {
    return 'Odebrano $date';
  }

  @override
  String outputsNoteSend(String who) {
    return 'Wysyłka do $who';
  }

  @override
  String get outputsNoteSendPlain => 'Wysyłka w toku';

  @override
  String get outputsFactHeight => 'Wysokość';

  @override
  String get outputsFactConfirmations => 'Potwierdzenia';

  @override
  String get outputsFactTransaction => 'Transakcja';

  @override
  String get outputsFactCommitment => 'Zobowiązanie';

  @override
  String get outputsCopy => 'Kopiuj';

  @override
  String get outputsEmpty => 'Brak wyjść';

  @override
  String get outputsEmptyHint => 'Pierwsza odebrana płatność utworzy jedno.';

  @override
  String get outputsNoMatch => 'Brak wyjść w tym widoku';

  @override
  String get outputsRetry => 'Ponów';

  @override
  String get outputsCancel => 'Anuluj';

  @override
  String get outputsSplitTitle => 'Podział wyjść';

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
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzenia',
      one: '$blocks potwierdzenie',
    );
    return 'Wydaje $spent ($amount) i tworzy $made po około $each. To zwykła transakcja do tego portfela: wszystko do wydania pozostaje zablokowane na $_temp0. Więcej wyjść pozwala wysłać kilka płatności bez czekania na resztę.';
  }

  @override
  String get outputsToMake => 'Liczba wyjść';

  @override
  String get outputsStepperHint => 'od 2 do 10';

  @override
  String get outputsFactFee => 'Opłata sieciowa';

  @override
  String get outputsFactEach => 'Każde wyjście';

  @override
  String outputsFactAbout(String amount) {
    return 'około $amount';
  }

  @override
  String get outputsFactLocked => 'Zablokowane';

  @override
  String outputsFactLockedValue(String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks bloku',
      many: '$blocks bloków',
      few: '$blocks bloków',
      one: '$blocks bloku',
    );
    return '$amount, około $_temp0';
  }

  @override
  String get outputsNothingSpendable =>
      'W tym czasie nic nie zostaje do wydania.';

  @override
  String get outputsMinEach => 'Każde wyjście musi mieć co najmniej 0,5 EPIC.';

  @override
  String outputsSplitInto(int count) {
    return 'Podziel na $count';
  }

  @override
  String get outputsConsolidateTitle => 'Scalanie wyjść';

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
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzenia',
      one: '$blocks potwierdzenie',
    );
    return 'Wydaje $spent ($amount) i tworzy jedno wyjście na $result. Wszystko do wydania jest zablokowane na $_temp0.';
  }

  @override
  String get outputsConsolidateAction => 'Scal';

  @override
  String get outputsSplitPin => 'Potwierdź PIN-em, aby podzielić wyjścia';

  @override
  String get outputsConsolidatePin => 'Potwierdź PIN-em, aby scalić wyjścia';

  @override
  String outputsSplitStarted(int count, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks bloku',
      many: '$blocks bloków',
      few: '$blocks bloków',
      one: '$blocks bloku',
    );
    return 'Podział rozpoczęty, nowe wyjścia: $count; potwierdzenie za około $_temp0';
  }

  @override
  String outputsConsolidateStarted(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks bloku',
      many: '$blocks bloków',
      few: '$blocks bloków',
      one: '$blocks bloku',
    );
    return 'Scalanie rozpoczęte: jedno wyjście, potwierdzenie za około $_temp0';
  }

  @override
  String get outputsAdvanced => 'Zarządzaj wyjściami';

  @override
  String get outputsColState => 'Stan';

  @override
  String get outputsColValue => 'Wartość';

  @override
  String get outputsColConfirmations => 'Potwierdzenia';

  @override
  String get contactsEmptyTitle => 'Brak kontaktów';

  @override
  String get contactsEmptyCaption => 'Kontakt to nazwa dla adresu.';

  @override
  String contactsNoMatchQuery(String query) {
    return 'Żaden kontakt nie pasuje do „$query”';
  }

  @override
  String get contactTakesNoPayments => 'Nie przyjmuje płatności';

  @override
  String get contactNoPayments => 'Bez płatności';

  @override
  String contactNoPaymentsNamed(String name) {
    return '$name nie przyjmuje płatności.';
  }

  @override
  String get contactsSendAction => 'Wyślij';

  @override
  String get contactsNoteHeading => 'Notatka';

  @override
  String get contactsShowCode => 'Pokaż kod';

  @override
  String contactsQrLabel(String name) {
    return 'Kod QR adresu: $name';
  }

  @override
  String get contactsDeleteConfirmBody =>
      'Płatności na ten adres pokażą potem adres zamiast nazwy.';

  @override
  String contactsDeleted(String name) {
    return 'Usunięto: $name.';
  }

  @override
  String get invoicesNewRequest => 'Nowa faktura';

  @override
  String get invoicesSegmentSent => 'Wysłane';

  @override
  String invoicesSegmentCount(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pozycji',
      many: '$count pozycji',
      few: '$count pozycje',
      one: '$count pozycja',
      zero: 'brak',
    );
    return '$label, $_temp0';
  }

  @override
  String get invoicesSentEmpty => 'Brak wysłanych faktur';

  @override
  String get invoicesSentEmptyCaption =>
      'Fakturą prosisz kogoś, by zapłacił ci określoną kwotę.';

  @override
  String get invoicesWaitingPayment => 'Czeka na płatność';

  @override
  String get invoicesExpires => 'Wygasa';

  @override
  String invoicesUntil(String time) {
    return 'do $time';
  }

  @override
  String get invoicesMessage => 'Wiadomość';

  @override
  String get invoicesFrom => 'Od';

  @override
  String get invoicesPaysFrom => 'Płaci z';

  @override
  String invoicesAvailable(String amount) {
    return 'Do wydania: $amount';
  }

  @override
  String invoicesShort(String amount) {
    return 'Za mało, by zapłacić. Brakuje $amount.';
  }

  @override
  String get invoicesCheckNode => 'Węzeł';

  @override
  String get invoicesCheckEpicbox => 'Epicbox';

  @override
  String get invoicesNodeOk => 'Zsynchronizowany';

  @override
  String get invoicesNodeDown => 'Nie odpowiada';

  @override
  String get invoicesEpicboxOk => 'Połączono';

  @override
  String get invoicesEpicboxDown => 'Brak połączenia';

  @override
  String get netStatusNode => 'Węzeł';

  @override
  String get netStatusEpicbox => 'Epicbox';

  @override
  String get netStatusLegacyEpicbox => 'Stary Epicbox';

  @override
  String get netStatusTor => 'Tor';

  @override
  String get netStatusSynced => 'Zsynchronizowany';

  @override
  String get netStatusSyncing => 'Synchronizacja';

  @override
  String netStatusSyncingPercent(int percent) {
    return 'Synchronizacja $percent %';
  }

  @override
  String get netStatusConnecting => 'Łączenie';

  @override
  String netStatusBehind(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Opóźniony o $countString',
      many: 'Opóźniony o $countString',
      few: 'Opóźniony o $countString',
      one: 'Opóźniony o $countString',
    );
    return '$_temp0';
  }

  @override
  String get netStatusOff => 'Wyłączony';

  @override
  String get netStatusConnected => 'Połączono';

  @override
  String get netStatusNotConnected => 'Brak połączenia';

  @override
  String get stateReceiving => 'Odbiera';

  @override
  String get stateUnchecked => 'Nie sprawdzono';

  @override
  String get serverUpNotConnected => 'Serwer działa · brak połączenia';

  @override
  String get netStatusOn => 'Włączony';

  @override
  String get netStatusTitle => 'Stan sieci';

  @override
  String get netStatusReachable => 'Osiągalny';

  @override
  String get netStatusPublishing => 'Publikowanie…';

  @override
  String get netStatusNotReachable => 'Nieosiągalny';

  @override
  String get netStatusTorOpenHint => 'Otwiera ustawienia prywatności';

  @override
  String get netStatusDirectOpenHint => 'Otwiera adres odbioru Link';

  @override
  String get netStatusOpenHint => 'Pokazuje serwery';

  @override
  String get serverNodeTitle => 'Węzeł';

  @override
  String get serverEpicboxTitle => 'Stare serwery Epicbox';

  @override
  String serverTestFailed(String error) {
    return 'Brak odpowiedzi. $error';
  }

  @override
  String serverHealthUnknown(String site) {
    return 'Serwis $site nieosiągalny; stan nieznany';
  }

  @override
  String get serverAtTip => 'zsynchronizowany';

  @override
  String serverBehindShort(String count) {
    return '$count w tyle';
  }

  @override
  String serverBehindLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bloku w tyle',
      many: '$count bloków w tyle',
      few: '$count bloki w tyle',
      one: '$count blok w tyle',
    );
    return '$_temp0';
  }

  @override
  String get serverNotResponding => 'Nie odpowiada';

  @override
  String get serverLocalNotReachable => 'Nieosiągalny z tego komputera';

  @override
  String get serverLocalNotReachablePhone => 'Nieosiągalny z tego urządzenia';

  @override
  String get serverHealthy => 'Sprawny';

  @override
  String get serverDegraded => 'Opóźniony';

  @override
  String get serverCurrent => 'W użyciu';

  @override
  String get serverDefault => 'Domyślny';

  @override
  String serverLatency(String ms) {
    return '$ms ms';
  }

  @override
  String serverUptime(String percent) {
    return '$percent % dostępności';
  }

  @override
  String get serverAdd => 'Dodaj';

  @override
  String get serverAlreadyInUse => 'Już używany.';

  @override
  String get serverFactHeight => 'Wysokość';

  @override
  String get serverFactVersion => 'Wersja';

  @override
  String get serverFactPeers => 'Peery';

  @override
  String get serverFactUptime => 'Dostępność 24 h';

  @override
  String serverHeightAtTip(String height) {
    return '$height · zsynchronizowany';
  }

  @override
  String serverNodesAgree(String height) {
    return 'Węzły zgodne co do $height';
  }

  @override
  String serverNodesUp(int up, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$up z $total węzła działa',
      many: '$up z $total węzłów działa',
      few: '$up z $total węzłów działa',
      one: '$up z $total węzła działa',
    );
    return '$_temp0';
  }

  @override
  String serverLastBlockSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'ostatni blok $seconds s temu',
      many: 'ostatni blok $seconds s temu',
      few: 'ostatni blok $seconds s temu',
      one: 'ostatni blok $seconds s temu',
    );
    return '$_temp0';
  }

  @override
  String serverLastBlockMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'ostatni blok $minutes min temu',
      many: 'ostatni blok $minutes min temu',
      few: 'ostatni blok $minutes min temu',
      one: 'ostatni blok $minutes min temu',
    );
    return '$_temp0';
  }

  @override
  String serverCheckedAt(String time, String site) {
    return '$site, sprawdzono $time';
  }

  @override
  String serverRowLabel(String host, String facts) {
    return '$host, $facts';
  }

  @override
  String get methodEpicbox => 'Epicbox';

  @override
  String get settingsLegacyEpicbox => 'Stary adres Epicbox';

  @override
  String get methodDirectHttp => 'Link · HTTP';

  @override
  String get methodDirectTor => 'Link · Tor';

  @override
  String get methodFile => 'Przesyłanie pliku';

  @override
  String get methodShortHttp => 'Link · HTTP';

  @override
  String get methodShortTor => 'Link · Tor';

  @override
  String get methodShortQr => 'Bezpośrednio · QR';

  @override
  String get methodShortFile => 'Bezpośrednio · Plik';

  @override
  String get methodGroupHttp => 'HTTP';

  @override
  String get methodGroupTor => 'Tor';

  @override
  String get methodDirectQr => 'Bezpośrednio · Płatność QR';

  @override
  String get methodDirectFile => 'Bezpośrednio · Przesyłanie pliku';

  @override
  String get methodDirectFamily => 'Bezpośrednio';

  @override
  String get methodArtCaptionEpicbox => 'Przechowuje ją serwer Epicbox';

  @override
  String get methodArtCaptionHttp => 'Prosto do portfela odbiorcy';

  @override
  String get methodArtCaptionFile => 'Plik tam, odpowiedź z powrotem';

  @override
  String get methodArtLabelEpicbox =>
      'Epicbox: płatność trafia na serwer Epicbox, który przechowuje ją, aż portfel odbiorcy wróci';

  @override
  String get methodSendEpicboxTitle => 'Odbiorca może być offline.';

  @override
  String get settingsShowTipsAgain => 'Pokaż wskazówki ponownie';

  @override
  String get settingsShowTipsAgainDone => 'Wskazówki znów będą widoczne';

  @override
  String get tipHide => 'Ukryj wskazówkę';

  @override
  String get methodSendEpicboxLine =>
      'Serwer Epicbox przechowuje płatność, aż portfel odbiorcy będzie online.';

  @override
  String get methodSendHttpTitle => 'Prosto do portfela odbiorcy.';

  @override
  String get methodSendFileTitle => 'Bez połączenia.';

  @override
  String get methodSendFileLine =>
      'Przekaż plik, odbierz plik odpowiedzi, potem otwórz go tutaj.';

  @override
  String get methodReceiveFileTitle => 'Wymiana pliku w obie strony.';

  @override
  String get methodReceiveFileLine =>
      'Działa bez połączenia między portfelami.';

  @override
  String get sendMethodLabel => 'Metoda';

  @override
  String get sendToLabel => 'Do';

  @override
  String get sendCancelRuleEpicbox =>
      'Można anulować, dopóki czeka na odbiorcę.';

  @override
  String get sendCancelRuleDirect =>
      'Nie można anulować, gdy portfel odbiorcy ją przyjmie.';

  @override
  String get sendCancelRuleFile =>
      'Można anulować, dopóki nie otworzysz pliku odpowiedzi.';

  @override
  String get sendHttpReaching =>
      'Łączenie z portfelem odbiorcy… Nie zamykaj aplikacji.';

  @override
  String get sendDeliveredWaitingBlock => 'Dostarczono · Czeka na blok';

  @override
  String get sendPlainHttpOffWithTor =>
      'Zwykłe http:// nie działa przy włączonym Torze.';

  @override
  String get receiveTorCaption =>
      'Niektóre portfele pokazują adres bez .onion; to ten sam adres.';

  @override
  String sendHttpNotReached(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Nie udało się połączyć z portfelem odbiorcy. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dnia.',
      many:
          'Nie udało się połączyć z portfelem odbiorcy. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dni.',
      few:
          'Nie udało się połączyć z portfelem odbiorcy. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dni.',
      one:
          'Nie udało się połączyć z portfelem odbiorcy. Kwota pozostaje zablokowana do anulowania, najwyżej przez $days dzień.',
    );
    return '$_temp0';
  }

  @override
  String deskInvActFrom(String label) {
    return 'Faktura od: $label';
  }

  @override
  String get deskInvActFilter => 'Faktury';

  @override
  String get deskInvActBlock => 'Faktura';

  @override
  String get deskInvActOpen => 'Otwórz w Fakturach';

  @override
  String get deskInvActBilledBy => 'Wystawca';

  @override
  String deskInvActOverviewToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faktury do zapłaty',
      many: '$count faktur do zapłaty',
      few: '$count faktury do zapłaty',
      one: '$count faktura do zapłaty',
      zero: 'Nic do zapłaty',
    );
    return '$_temp0';
  }

  @override
  String deskInvActOverviewWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wystawione faktury czekają na płacących',
      many: '$count wystawionych faktur czeka na płacących',
      few: '$count wystawione faktury czekają na płacących',
      one: '$count wystawiona faktura czeka na płacącego',
      zero: 'Żadna wystawiona faktura nie czeka',
    );
    return '$_temp0';
  }

  @override
  String deskInvActOverviewAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count płatności wymaga działania: ponów lub anuluj',
      many: '$count płatności wymaga działania: ponów lub anuluj',
      few: '$count płatności wymagają działania: ponów lub anuluj',
      one: '$count płatność wymaga działania: ponów lub anuluj',
    );
    return '$_temp0';
  }

  @override
  String get deskInvActReview => 'Sprawdź';

  @override
  String get deskInvActOpenInvoices => 'Otwórz Faktury';

  @override
  String get deskInvNav => 'Faktury';

  @override
  String get deskInvTitle => 'Faktury';

  @override
  String get deskInvTabPay => 'Zapłać';

  @override
  String get deskInvTabIssue => 'Wystaw';

  @override
  String get deskInvIssueAction => 'Wystaw fakturę';

  @override
  String get deskInvChecking => 'Sprawdzanie';

  @override
  String deskInvCheckedAt(String time) {
    return 'Sprawdzono o $time';
  }

  @override
  String get deskInvCheckFailedTitle => 'Serwer Epicbox nie odpowiada';

  @override
  String get deskInvCheckFailedBody =>
      'Listy pokazują to, co dotarło wcześniej; portfel ponawia próby.';

  @override
  String get deskInvReqWaiting => 'Czeka na płacącego';

  @override
  String get deskInvReqPaid => 'Zapłacono, finalizowanie';

  @override
  String get deskInvReqPosted => 'Opublikowano';

  @override
  String deskInvConfirming(int count, int total) {
    return 'Potwierdzanie $count z $total';
  }

  @override
  String get deskInvCompleted => 'Zakończono';

  @override
  String get deskInvReqNotPosted => 'Nie opublikowano';

  @override
  String get deskInvDeclined => 'Odrzucono';

  @override
  String get deskInvExpired => 'Wygasła';

  @override
  String get deskInvWithdrawn => 'Wycofano';

  @override
  String get deskInvPayWaiting => 'Do zapłaty';

  @override
  String get deskInvPayNotDelivered => 'Nie dostarczono';

  @override
  String get deskInvPayDelivered => 'Czeka na publikację';

  @override
  String get deskInvPayWithdrawnAfterPay => 'Wycofano po zapłacie';

  @override
  String get deskInvPayPastTtl => 'Brak w łańcuchu';

  @override
  String get deskInvPayCancelled => 'Anulowano';

  @override
  String get deskInvUnpaid => 'Nieopłacona';

  @override
  String get deskInvYouPay => 'Płacisz';

  @override
  String deskInvExpiresAt(String time) {
    return 'Wygasa $time';
  }

  @override
  String get deskInvSlateId => 'ID slate';

  @override
  String get deskInvAdvanced => 'Adres i termin ważności';

  @override
  String get deskInvFailed =>
      'To się nie udało. Nic się nie zmieniło; spróbuj ponownie.';

  @override
  String get deskInvHowItWorks => 'Jak działają faktury';

  @override
  String get deskInvIssuerAmount => 'Kwota';

  @override
  String get deskInvIssuerAmountMissing => 'Wpisz kwotę.';

  @override
  String get deskInvIssuerAmountZero => 'Kwota musi być większa niż 0.';

  @override
  String get deskInvIssuerAmountDecimals =>
      'EPIC ma najwyżej 8 miejsc po przecinku.';

  @override
  String get deskInvIssuerAmountCap =>
      'Więcej niż wszystkie EPIC, jakie kiedykolwiek powstaną.';

  @override
  String get deskInvIssuerAmountHelp =>
      'Nic nie opuszcza tego portfela: płacący płaci tę kwotę plus opłatę.';

  @override
  String get deskInvIssuerMessage => 'Wiadomość dla płacącego';

  @override
  String get deskInvIssuerMessageLong => 'Wiadomość jest za długa.';

  @override
  String deskInvIssuerExpiry(int hours) {
    return 'Płacący ma $hours godz. na zapłatę.';
  }

  @override
  String get deskInvIssuerRelayDown =>
      'Serwer Epicbox nie odpowiada, więc teraz nie można wysłać faktury.';

  @override
  String get deskInvIssuerNotDelivered =>
      'Faktura nie dotarła do serwera Epicbox. Nic nie wysłano. Spróbuj ponownie.';

  @override
  String get deskInvIssuerEmpty =>
      'Nie wystawiono jeszcze faktur. Faktura prosi kontakt lub serwis o zapłatę; niczego nie wydaje.';

  @override
  String deskInvIssuerTo(String payer) {
    return 'Faktura dla: $payer';
  }

  @override
  String deskInvIssuerIssued(String time) {
    return 'Wystawiono $time';
  }

  @override
  String get deskInvIssuerPayerFact => 'Płacący';

  @override
  String get deskInvIssuerMessageFact => 'Wiadomość';

  @override
  String get deskInvIssuerSentFact => 'Wystawiono';

  @override
  String get deskInvIssuerExpiresFact => 'Wygasa';

  @override
  String get deskInvIssuerAnsweredFact => 'Zakończono';

  @override
  String get deskInvIssuerStepPaid => 'Zapłacono';

  @override
  String get deskInvIssuerStepConfirming => 'Potwierdzanie';

  @override
  String get deskInvIssuerEnded =>
      'Ta faktura zakończyła się bez zapłaty. Nic nie dotarło.';

  @override
  String get deskInvIssuerWithdraw => 'Wycofaj';

  @override
  String get deskInvIssuerWithdrawTitle => 'Wycofać tę fakturę?';

  @override
  String deskInvIssuerWithdrawBody(String payer) {
    return '$payer nie może już jej zapłacić. Nic nie zapłacono, więc żadne monety nie są przesyłane.';
  }

  @override
  String get deskInvIssuerKeep => 'Zostaw';

  @override
  String get deskInvIssuerWithdrawn => 'Fakturę wycofano.';

  @override
  String get deskInvIssuerRepost => 'Opublikuj ponownie';

  @override
  String get deskInvIssuerReposted => 'Płatność opublikowano ponownie.';

  @override
  String get deskInvIssuerNodeDown =>
      'Węzeł nie odpowiada. Spróbuj ponownie, gdy będzie dostępny.';

  @override
  String get deskInvIssuerNotPostedText =>
      'Płatność jest dokończona, ale nie ma jej w sieci: węzeł jej nie przyjął albo był nieosiągalny.';

  @override
  String get deskInvIssuerCancel => 'Anuluj płatność';

  @override
  String get deskInvIssuerCancelTitle => 'Anulować tę płatność?';

  @override
  String deskInvIssuerCancelBody(String payer) {
    return 'Nie dotrze. Monety pozostają zablokowane w portfelu płacącego ($payer), dopóki nie zostanie tam anulowana.';
  }

  @override
  String get deskInvIssuerLate =>
      'Po zakończeniu tej faktury dotarła płatność. Nie została przyjęta; nic się nie zmieniło.';

  @override
  String deskInvIssuerPaidText(String payer) {
    return 'Zapłacono ($payer). Ten portfel dokończył płatność i opublikował ją.';
  }

  @override
  String deskInvIssuerWaitingText(String payer) {
    return 'Dostarczono przez Epicbox. Nic nie jest zapłacone, dopóki $payer tego nie zatwierdzi.';
  }

  @override
  String get deskInvIssuerCopySlate => 'Kopiuj ID slate';

  @override
  String get deskInvIssuerStepIssued => 'Wystawiono';

  @override
  String deskInvNoticePaid(String payer, String amount) {
    return 'Zapłacono $amount EPIC (płacący: $payer).';
  }

  @override
  String deskInvNoticeDeclined(String payer) {
    return 'Faktura odrzucona przez: $payer.';
  }

  @override
  String get deskInvNoticeIssuedExpired =>
      'Wystawiona przez ciebie faktura wygasła bez zapłaty.';

  @override
  String deskInvNoticeWithdrawn(String service) {
    return 'Serwis $service wycofał fakturę przed twoją odpowiedzią.';
  }

  @override
  String get deskInvNoticeExpired => 'Faktura wygasła przed twoją odpowiedzią.';

  @override
  String get deskInvNoticeUnknownPayment =>
      'Nadeszła płatność za fakturę, której to urządzenie nie wystawiło. Przez dobę pozostaje na serwerze Epicbox: otwórz ten portfel na drugim urządzeniu, aby ją dokończyć.';

  @override
  String get deskInvNoticeUnknownAnswer =>
      'Nadeszła odpowiedź na płatność, której to urządzenie nie wysłało. Przez dobę pozostaje na serwerze Epicbox: otwórz ten portfel na drugim urządzeniu, aby ją dokończyć.';

  @override
  String get deskInvPayerWaitingHead => 'Czeka na ciebie';

  @override
  String get deskInvPayerNeedsHead => 'Płatności do rozliczenia';

  @override
  String get deskInvPayerReview => 'Sprawdź';

  @override
  String get deskInvPayerPaidHead => 'Zapłacone';

  @override
  String get deskInvPayerView => 'Pokaż';

  @override
  String get deskInvPayerNoMessage => 'Brak wiadomości';

  @override
  String get deskInvPayerEmptyTitle => 'Żadna faktura nie czeka';

  @override
  String get deskInvPayerEmptyText =>
      'Tu pojawiają się faktury od dozwolonych sparowanych kontaktów; nic nie zostanie zapłacone bez zatwierdzenia.';

  @override
  String deskInvPayerNotDeliveredTitle(String service) {
    return 'Płatność dla serwisu $service nie została dostarczona';
  }

  @override
  String get deskInvPayerNotDeliveredText =>
      'Jest podpisana i zapisana na tym komputerze; EPIC pozostają zablokowane. „Ponów” wysyła ją jeszcze raz bez ponownego zatwierdzania.';

  @override
  String deskInvPayerWithdrawnTitle(String service) {
    return 'Serwis $service wycofał opłaconą fakturę';
  }

  @override
  String get deskInvPayerWithdrawnText =>
      'Płatność może nigdy nie trafić do łańcucha. Anuluj ją, aby odblokować monety.';

  @override
  String deskInvPayerPastTtlTitle(String service) {
    return 'Płatności dla serwisu $service nie ma w łańcuchu';
  }

  @override
  String get deskInvPayerPastTtlText =>
      'Jej czas minął, a sieć jej nie widziała. Anuluj ją, aby odblokować monety.';

  @override
  String get deskInvPayerSafetyTitle => 'Płać tylko spodziewane faktury';

  @override
  String get deskInvPayerSafetyText =>
      'Faktura nigdy nie dodaje monet do tego portfela. Zatwierdzenie jej wysyła monety z portfela.';

  @override
  String deskInvPayerSameBillTitle(String service, String ago) {
    return 'Tę samą kwotę zapłacono serwisowi $service $ago temu';
  }

  @override
  String get deskInvPayerSameBillText =>
      'Zanim zapłacisz, sprawdź, czy to nowa faktura.';

  @override
  String deskInvPayerAgoHours(int hours, int minutes) {
    return '$hours godz. $minutes min';
  }

  @override
  String deskInvPayerAgoMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get deskInvPayerFee => 'Opłata';

  @override
  String get deskInvPayerTotal => 'Razem';

  @override
  String get deskInvPayerBalanceAfter => 'Saldo po zapłacie';

  @override
  String deskInvPayerMessageCaption(String name) {
    return 'Autor: $name. Ten portfel jej nie sprawdza.';
  }

  @override
  String get deskInvPayerPaysTo => 'Płatność dla';

  @override
  String get deskInvPayerExpires => 'Wygasa';

  @override
  String get deskInvPayerLockHeight => 'Wysokość blokady';

  @override
  String get deskInvPayerLockNone => 'Brak';

  @override
  String get deskInvPayerReceived => 'Otrzymano';

  @override
  String get deskInvPayerShort => 'Za mało EPIC do wydania';

  @override
  String deskInvPayerShortText(
    String total,
    String spendable,
    int confirmations,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      confirmations,
      locale: localeName,
      other: 'po $confirmations potwierdzenia',
      many: 'po $confirmations potwierdzeniach',
      few: 'po $confirmations potwierdzeniach',
      one: 'po $confirmations potwierdzeniu',
    );
    return 'Potrzeba: $total EPIC do wydania; dostępne: $spendable EPIC. Monety w trakcie potwierdzania liczą się $_temp0.';
  }

  @override
  String get deskInvPayerNodeDownTitle => 'Węzeł nie odpowiada';

  @override
  String get deskInvPayerNodeDownText =>
      'Portfel nie może sprawdzić salda, więc nie może zapłacić. Zatwierdzanie zadziała znów, gdy węzeł odpowie; inny węzeł wybierzesz w sekcji Ustawienia › Węzeł.';

  @override
  String get deskInvPayerPaid =>
      'Ta faktura jest opłacona. Nic więcej nie można za nią zapłacić.';

  @override
  String get deskInvPayerDeclinedText =>
      'Ta faktura została odrzucona. Nic nie zapłacono.';

  @override
  String get deskInvPayerBack => 'Wróć do Faktur';

  @override
  String deskInvPayerApproveTitle(String amount, String fee, String service) {
    return 'Zapłacić $amount EPIC + $fee opłaty dla: $service?';
  }

  @override
  String deskInvPayerApproveText(String total) {
    return '$total EPIC opuszcza ten portfel. Wpisz hasło portfela, aby zatwierdzić.';
  }

  @override
  String get deskInvPayerPassword => 'Hasło portfela';

  @override
  String get deskInvPayerWrongPassword =>
      'Nieprawidłowe hasło. Nic nie zapłacono.';

  @override
  String get deskInvPayerEnterPassword => 'Wpisz hasło portfela.';

  @override
  String get deskInvPayerPay => 'Zapłać';

  @override
  String get deskInvPayerCancel => 'Anuluj';

  @override
  String get deskInvPayerClose => 'Zamknij';

  @override
  String get deskInvPayerNodeDownPay =>
      'Węzeł nie odpowiada. Nic nie zapłacono.';

  @override
  String get deskInvPayerAlreadyAnswered =>
      'Na tę fakturę już odpowiedziano. Nic więcej nie zapłacono.';

  @override
  String get deskInvPayerCannotPay =>
      'Tej faktury nie można zapłacić. Nic nie zapłacono.';

  @override
  String get deskInvPayerNotDeliveredToast => 'Podpisano, nie dostarczono';

  @override
  String get deskInvPayerNotDeliveredToastText =>
      'Serwer Epicbox nie odpowiada. Ponów w Faktury › Zapłać; bez ponownego zatwierdzania.';

  @override
  String get deskInvPayerRetryFailed => 'Nadal nie dostarczono';

  @override
  String get deskInvPayerRetryFailedText =>
      'Serwer Epicbox nie odpowiada. Płatność pozostaje podpisana na tym komputerze.';

  @override
  String get deskInvPayerOnItsWay => 'Już w drodze: nie można anulować.';

  @override
  String get deskInvPayerCannotCheck =>
      'Nie można teraz sprawdzić sieci; spróbuj ponownie, gdy węzeł będzie dostępny.';

  @override
  String get deskInvPayerCancelled => 'Płatność anulowana';

  @override
  String get deskInvPayerDeclined => 'Faktura odrzucona. Nic nie zapłacono.';

  @override
  String get deskInvPayerLocked =>
      'Tej faktury nie można zapłacić: jest zablokowana do późniejszego bloku. Nic nie zapłacono.';

  @override
  String get deskInvPayerRelayDownPay =>
      'Serwer Epicbox nie odpowiada. Nic nie zapłacono.';

  @override
  String get deskInvSetTitle => 'Faktury';

  @override
  String get deskInvSetExpiry => 'Czas na zapłatę';

  @override
  String get deskInvSetExpiryHint =>
      'Jak długo wystawiona faktura pozostaje do zapłaty i jak długo otrzymana na ciebie czeka. Najwyżej 48 godzin.';

  @override
  String deskInvSetHours(int hours) {
    return '$hours godz.';
  }

  @override
  String get deskInvSetReceiveHint =>
      'Poproś sparowany kontakt o zapłatę lub zapisz fakturę jako plik.';

  @override
  String get helpButton => 'Pomoc';

  @override
  String get helpSearchHint => 'Szukaj w pomocy';

  @override
  String get helpEnglishOnly => 'Pomoc jest na razie po angielsku.';

  @override
  String get helpLanguageLabel => 'Język pomocy';

  @override
  String helpNoMatch(String query) {
    return 'Brak pomocy dla „$query”';
  }

  @override
  String helpMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tematu',
      many: '$count tematów',
      few: '$count tematy',
      one: '$count temat',
    );
    return '$_temp0';
  }

  @override
  String get helpShowHandshake => 'Pokaż, jak to działa';

  @override
  String get helpMoreInSection => 'Więcej w tej sekcji';

  @override
  String get sendBalanceAfter => 'Saldo po wysłaniu';

  @override
  String get sendAvailableWhileConfirms => 'Dostępne w trakcie potwierdzania';

  @override
  String get sendSpendableUntilChangeHint =>
      'Reszta wraca, gdy płatność zostanie potwierdzona.';

  @override
  String serverSwitched(String host) {
    return 'Przełączono na $host';
  }

  @override
  String get methodDirect => 'Link';

  @override
  String get methodSendDirectLine =>
      'Portfel odbiorcy musi być otwarty. Adres onion działa przez Tor.';

  @override
  String methodArtSpokenLink(String method) {
    return '$method: płatność trafia prosto do portfela odbiorcy, który musi być otwarty';
  }

  @override
  String methodArtSpokenQr(String method) {
    return '$method: kod przechodzi z jednego urządzenia na drugie, obok';
  }

  @override
  String methodArtSpokenFile(String method) {
    return '$method: plik płatności jest przekazywany, wraca plik odpowiedzi, potem nadawca finalizuje';
  }

  @override
  String get methodReceiveEpicboxShort =>
      'Udostępnij adres, aby dostać zapłatę.';

  @override
  String get methodReceiveEpicboxMore =>
      'Serwer Epicbox przechowuje płatność, dopóki ten portfel nie zostanie otwarty.';

  @override
  String get methodReceiveDirectTitle => 'Prosto do tego portfela.';

  @override
  String get methodReceiveDirectLine => 'Działa, gdy aplikacja jest otwarta.';

  @override
  String methodLineOverTor(String line) {
    return '$line Przez Tor.';
  }

  @override
  String get torNeeds => 'Link · Tor wymaga Tora.';

  @override
  String get torTurnOff => 'Wyłącz Tor';

  @override
  String get torTurnOffCaption =>
      'Dotyczy każdego połączenia, nie tylko tej płatności.';

  @override
  String get torNotConnectedNotice => 'Tor nie jest połączony.';

  @override
  String get torWaiting => 'Oczekiwanie na Tor';

  @override
  String get torWordNotConnected => 'Brak połączenia';

  @override
  String get torSettingsLink => 'Ustawienia Tora';

  @override
  String get torNetworkLabel => 'Sieć Tor';

  @override
  String get torNetworkHint =>
      'Ruch sieciowy przechodzi przez sieć Tor. Aby odbierać płatności pod adresem Tor, włącz Link · Tor w sekcji Ustawienia › Płatności.';

  @override
  String get receiveTabDirect => 'Link';

  @override
  String get receiveDirectNeedsTor => 'Link · Tor wymaga Tora.';

  @override
  String get walletDefaultName => 'Portfel';

  @override
  String walletDefaultNameNumbered(int number) {
    return 'Portfel $number';
  }

  @override
  String get netStatusOverTor => 'przez Tor';

  @override
  String get torWayOver => 'Przez Tor';

  @override
  String get torWayWaiting => 'Oczekiwanie na Tor';

  @override
  String get torWayNotConnected => 'Tor nie jest połączony.';

  @override
  String sendUsesAllOutputs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Używa wszystkich wyjść: $count · reszta: 1 wyjście',
      many: 'Używa wszystkich wyjść: $count · reszta: 1 wyjście',
      few: 'Używa wszystkich wyjść: $count · reszta: 1 wyjście',
      one: 'Używa wszystkich wyjść: $count · reszta: 1 wyjście',
    );
    return '$_temp0';
  }

  @override
  String get deskErrSomethingWrong => 'Coś poszło nie tak';

  @override
  String get deskErrWrongPassword => 'Nieprawidłowe hasło';

  @override
  String get deskErrPhraseInvalid => 'Nieprawidłowa fraza odzyskiwania';

  @override
  String get deskErrWalletExists => 'Portfel już istnieje';

  @override
  String get deskErrWalletNotFound => 'Nie znaleziono portfela';

  @override
  String get deskErrNodeNotAnswering => 'Węzeł nie odpowiada';

  @override
  String get deskErrNotEnoughFunds => 'Za mało EPIC';

  @override
  String get deskErrNotTxFile => 'To nie jest plik płatności dla tego portfela';

  @override
  String get deskErrEpicboxUnreachable => 'Serwer Epicbox jest nieosiągalny';

  @override
  String get deskErrNotHttpAddress => 'To nie jest adres http(s)';

  @override
  String get deskErrPlainHttp => 'Nie potwierdzono zwykłego HTTP';

  @override
  String get deskErrNotOnion => 'To nie jest adres onion';

  @override
  String get deskErrTorNotConnected => 'Tor nie jest połączony';

  @override
  String get deskErrOnionUnreachable =>
      'Portfel odbiorcy jest nieosiągalny przez Tor. Epicbox dostarcza płatność także wtedy, gdy portfel jest offline';

  @override
  String get deskErrWalletBusy =>
      'Portfel jest zajęty. Spróbuj ponownie za chwilę.';

  @override
  String get deskErrDbDamaged => 'Baza danych portfela uszkodzona';

  @override
  String get deskErrPaymentExpired => 'Płatność wygasła';

  @override
  String get deskErrInvoiceNotFound => 'Nie znaleziono faktury';

  @override
  String get deskErrAmountMismatch => 'Kwota inna niż na fakturze';

  @override
  String get deskErrInvoicePaid => 'Faktura jest już opłacona';

  @override
  String get deskErrInvoiceLocked =>
      'Faktura zablokowana do późniejszego bloku';

  @override
  String get deskErrInvoiceChanged => 'Faktura się zmieniła';

  @override
  String get deskErrNotAccepted => 'Nie przyjęto';

  @override
  String deskErrNotAcceptedDetail(String detail) {
    return 'Nie przyjęto: $detail';
  }

  @override
  String get deskErrDisk => 'Błąd dysku';

  @override
  String deskErrDiskDetail(String detail) {
    return 'Błąd dysku: $detail';
  }

  @override
  String get deskErrTorMissing => 'Ta wersja nie zawiera Tora';

  @override
  String get deskErrTorNetwork => 'Brak połączenia z siecią Tor';

  @override
  String get deskErrTorClock => 'Zegar komputera jest źle ustawiony';

  @override
  String get deskErrOnionNotPublished => 'Adres onion nie jest opublikowany';

  @override
  String get deskErrTorStart => 'Tor się nie uruchomił';

  @override
  String get deskErrTorStopped => 'Tor się zatrzymał';

  @override
  String get deskErrScanRunning => 'Skanowanie już trwa.';

  @override
  String get deskErrCancelRefused => 'Nie anulowano: węzeł ma już tę płatność.';

  @override
  String get deskErrWalletLocked => 'Portfel jest zablokowany';

  @override
  String get deskErrWalletLocking => 'Portfel się blokuje';

  @override
  String deskErrDbDamagedDetail(String detail) {
    return 'Baza danych portfela jest uszkodzona. $detail';
  }

  @override
  String deskErrWalletClosed(String detail) {
    return 'Portfel zamknięty: $detail. Odblokuj go ponownie.';
  }

  @override
  String deskErrNotChanged(String detail) {
    return 'Nie zmieniono: $detail';
  }

  @override
  String deskErrPasswordShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Użyj co najmniej $count znaku',
      many: 'Użyj co najmniej $count znaków',
      few: 'Użyj co najmniej $count znaków',
      one: 'Użyj co najmniej $count znaku',
    );
    return '$_temp0';
  }

  @override
  String get deskErrWalletNotListed => 'Portfela nie ma na liście';

  @override
  String get deskErrUpdateApp => 'Zaktualizuj aplikację, aby zmienić listę';

  @override
  String get deskErrListNotChanged => 'Nie zmieniono listy portfeli';

  @override
  String get deskErrOpenToDelete => 'Otwórz portfel, aby go usunąć';

  @override
  String get deskErrEnterPassword => 'Wpisz hasło';

  @override
  String get deskErrFolderNotFound => 'Nie znaleziono folderu portfela';

  @override
  String deskErrAlreadyHere(String name) {
    return 'Ten portfel już tu jest: $name';
  }

  @override
  String get deskErrTestNet =>
      'To portfel testowy i nie można go zaimportować.';

  @override
  String get deskErrWalletInApp => 'Ten portfel już jest w aplikacji.';

  @override
  String get deskErrWalletNotFoundSearch =>
      'Nie znaleziono portfela. Wyszukaj ponownie.';

  @override
  String get deskErrEnterOldPassword => 'Wpisz stare hasło';

  @override
  String deskErrOldPasswordShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Stare hasło jest za krótkie. Wybierz nowe, co najmniej $count znaku.',
      many:
          'Stare hasło jest za krótkie. Wybierz nowe, co najmniej $count znaków.',
      few:
          'Stare hasło jest za krótkie. Wybierz nowe, co najmniej $count znaki.',
      one:
          'Stare hasło jest za krótkie. Wybierz nowe, co najmniej $count znak.',
    );
    return '$_temp0';
  }

  @override
  String get deskErrSeedUnreadable =>
      'Nie udało się odczytać pliku wallet.seed';

  @override
  String get deskErrNotSeedFile => 'To nie jest plik wallet.seed';

  @override
  String deskErrAlreadyInApp(String name) {
    return 'Już jest w aplikacji jako $name';
  }

  @override
  String get deskErrWrongOldPassword => 'Nieprawidłowe stare hasło';

  @override
  String get deskErrListNotSaved => 'Nie zapisano listy portfeli';

  @override
  String get deskErrProofSeedRead => 'Odczytano frazę odzyskiwania';

  @override
  String get deskErrProofWalletCreated => 'Utworzono portfel';

  @override
  String deskErrProofContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodano $count kontaktu',
      many: 'Dodano $count kontaktów',
      few: 'Dodano $count kontakty',
      one: 'Dodano $count kontakt',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofNode(String name) {
    return 'Dodano węzeł $name do listy węzłów';
  }

  @override
  String get deskErrProofFolderUnchanged => 'Stary folder bez zmian';

  @override
  String get deskErrProofFolderChanged =>
      'Stary folder zmieniony przez inny program';

  @override
  String deskErrProofHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Historia: $count transakcji',
      many: 'Historia: $count transakcji',
      few: 'Historia: $count transakcje',
      one: 'Historia: $count transakcja',
    );
    return '$_temp0';
  }

  @override
  String get deskErrProofHistoryAlready => 'Historia już zaimportowana';

  @override
  String get deskErrProofHistoryNone =>
      'Brak historii w starym folderze; skanowanie przywróci saldo';

  @override
  String get deskErrProofHistoryOld =>
      'Historia jest w starszym formacie bazy danych i nie da się jej odczytać; skanowanie przywróci saldo';

  @override
  String get deskErrProofHistoryBusy =>
      'Nie zaimportowano historii: starszy portfel jest uruchomiony. Zostanie zaimportowana przy następnym odblokowaniu';

  @override
  String get deskErrProofHistoryOther =>
      'Nie zaimportowano historii: należy do innego portfela';

  @override
  String get deskErrProofHistoryUnreadable =>
      'Nie zaimportowano historii: nie udało się odczytać starej bazy danych; skanowanie przywróci saldo';

  @override
  String get deskErrNodeNoAnswer => 'Węzeł nie odpowiedział';

  @override
  String get deskErrNotPosted => 'Nie opublikowano';

  @override
  String get deskErrNotEpicboxAddress => 'To nie jest adres Epicbox';

  @override
  String get deskErrFileNotSaved =>
      'Nie zapisano pliku. Płatność czeka w Aktywności; anuluj ją tam, aby odblokować monety.';

  @override
  String get deskErrTorOffSend =>
      'Tor jest wyłączony. Włącz Tor, aby wysłać na adres onion.';

  @override
  String get deskErrTorConnecting =>
      'Tor wciąż się łączy. Spróbuj ponownie za chwilę.';

  @override
  String get deskErrRecipientNoAnswer =>
      'Portfel odbiorcy nie odpowiedział albo odmówił.';

  @override
  String get deskErrRecipientNoAnswerWaits =>
      'Portfel odbiorcy nie odpowiedział albo odmówił. Płatność czeka w Aktywności; anuluj ją tam, aby odblokować monety.';

  @override
  String get deskErrNotDelivered =>
      'Nie dostarczono. Płatność czeka w Aktywności; anuluj ją tam, aby odblokować monety.';

  @override
  String get deskErrInterruptedLock =>
      'Przerwano przez zablokowanie. Płatność mogła wyjść: po odblokowaniu sprawdź Aktywność.';

  @override
  String deskErrStoredWaits(String detail) {
    return '$detail. Płatność czeka w Aktywności; anuluj ją tam, aby odblokować monety.';
  }

  @override
  String get deskErrNodeRefused =>
      'Podpisana przez oba portfele, ale węzeł jej nie przyjął. Anuluj ją w Aktywności, aby odblokować monety.';

  @override
  String get deskErrFileNotReadable => 'Nie można odczytać pliku';

  @override
  String get deskErrNotTxFile2 => 'To nie jest plik płatności';

  @override
  String get deskErrResponseNotSaved => 'Nie zapisano pliku odpowiedzi';

  @override
  String get deskErrCannotCancel => 'Tej płatności nie można anulować';

  @override
  String get deskErrNoLocalNode => 'Ta wersja nie zawiera węzła lokalnego';

  @override
  String get deskErrLocalNodeStopped => 'Węzeł lokalny zatrzymany';

  @override
  String get deskErrNotChangedLocked =>
      'Nie zmieniono: portfel został zablokowany';

  @override
  String deskErrLocalNodeNotStarted(String detail) {
    return 'Nie uruchomiono węzła lokalnego: $detail';
  }

  @override
  String get deskErrUnknown => 'nieznany błąd';

  @override
  String get deskErrNotServerName => 'To nie jest nazwa serwera';

  @override
  String deskErrPortInUse(int port) {
    return 'Port $port jest zajęty';
  }

  @override
  String deskErrPortUnavailable(int port) {
    return 'Port $port jest niedostępny';
  }

  @override
  String get deskErrStoppedWithError => 'Zatrzymano z błędem';

  @override
  String get deskErrPasswordNotChanged =>
      'Nie zmieniono hasła. Obecne hasło nadal otwiera portfel.';

  @override
  String get deskErrHistOtherWallet => 'Dane innego portfela';

  @override
  String get deskErrHistOtherChain => 'Niewłaściwa sieć';

  @override
  String get deskErrHistNotOurs => 'To nie jest plik danych portfela';

  @override
  String get deskErrHistNewer => 'Nowszy plik';

  @override
  String get deskErrHistDamaged => 'Plik uszkodzony';

  @override
  String get deskErrOldGui => 'Starszy Epic Wallet';

  @override
  String get deskErrOldCli => 'Program epic';

  @override
  String get deskErrOldPicked => 'Wybrane foldery';

  @override
  String get deskErrHistTooLarge =>
      'Plik jest za duży jak na plik danych portfela.';

  @override
  String get deskErrHistChains => 'Plik pochodzi z innej sieci.';

  @override
  String get deskErrHistOtherWalletText =>
      'Plik wyeksportowano z portfela o innej frazie odzyskiwania.';

  @override
  String get deskErrHistNewerText =>
      'Ten plik utworzyła nowsza wersja aplikacji. Zaktualizuj aplikację, a potem go zaimportuj.';

  @override
  String get deskErrHistDamagedText =>
      'Plik jest niekompletny albo został zmieniony.';

  @override
  String get deskErrHistNotOursText => 'Tego pliku nie utworzył BT Wallet.';

  @override
  String get deskDataHttpEnter => 'Wpisz adres odbiorcy';

  @override
  String get deskDataHttpScheme => 'Zacznij od https:// lub http://';

  @override
  String get deskDataHttpOnion => 'Adresy onion wymagają Tora';

  @override
  String get deskDataHttpNot => 'To nie jest adres http(s)';

  @override
  String get deskDataHttpPort => 'Port musi być od 1 do 65535';

  @override
  String get deskDataUpdTimeout => 'Serwer aktualizacji nie odpowiedział.';

  @override
  String get deskDataUpdUnreachable =>
      'Nie udało się połączyć z serwerem aktualizacji.';

  @override
  String deskDataUpdStatus(int status) {
    return 'Błąd serwera aktualizacji ($status).';
  }

  @override
  String get deskDataUpdNone =>
      'Nie opublikowano jeszcze informacji o aktualizacjach wersji desktopowej.';

  @override
  String get deskNodeBehind => 'Opóźniony';

  @override
  String get deskNodeNotAnswering => 'Nie odpowiada';

  @override
  String get deskNodeChecking => 'Sprawdzanie';

  @override
  String get deskNodeStarting => 'Uruchamianie';

  @override
  String get deskNodeStalled => 'Utknął';

  @override
  String get deskNodeFailed => 'Błąd';

  @override
  String get deskNodeStopped => 'Zatrzymany';

  @override
  String get deskNodeMarkerNoAnswer => 'brak odpowiedzi';

  @override
  String deskNodeMarkerBehind(String count) {
    return '$count w tyle';
  }

  @override
  String get deskNodeMarkerStarting => 'uruchamianie';

  @override
  String get deskNodeMarkerStalled => 'utknął';

  @override
  String get deskNodeMarkerFailed => 'błąd';

  @override
  String get deskNodeMarkerStopped => 'zatrzymany';

  @override
  String deskNodeHostSince(String host, String time) {
    return '$host · od $time';
  }

  @override
  String get deskNodeNotAnsweringLine => 'Węzeł nie odpowiada.';

  @override
  String deskNodeLatency(String ms) {
    return '$ms ms';
  }

  @override
  String deskNodeLatencyOverTor(String ms) {
    return '$ms ms przez Tor';
  }

  @override
  String deskNodeNewerOut(String version) {
    return 'Dostępna wersja $version';
  }

  @override
  String get deskNodeBehindLine => 'Opóźniony względem sieci; nadrabia.';

  @override
  String deskNodeHeightOf(String height, String total) {
    return '$height z $total';
  }

  @override
  String get deskNodeAtTip => 'zsynchronizowany';

  @override
  String get deskNodeLocal => 'Węzeł lokalny';

  @override
  String get deskNodeConnectingPeers => 'Łączenie z peerami';

  @override
  String deskNodeUsingUntilSynced(String host) {
    return 'Do czasu synchronizacji używany jest $host.';
  }

  @override
  String get deskNodeNothingUntilSynced =>
      'Do czasu synchronizacji nie można nic wysłać.';

  @override
  String deskNodePeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peera',
      many: '$count peerów',
      few: '$count peery',
      one: '$count peer',
    );
    return '$_temp0';
  }

  @override
  String deskNodeRunning(String duration) {
    return 'działa $duration';
  }

  @override
  String deskNodeStillUsing(String host) {
    return 'Nadal używany jest $host; węzeł lokalny wkrótce go zastąpi.';
  }

  @override
  String get deskNodeNoProgress =>
      'Brak postępu od 5 min. Raz już uruchomiono ponownie.';

  @override
  String deskNodeUsingMeanwhile(String host) {
    return 'Na razie w użyciu $host.';
  }

  @override
  String get deskNodeStartIt => 'Uruchom go w sekcji Ustawienia › Węzeł.';

  @override
  String deskNodeFailPort(String port) {
    return 'port $port zajmuje inny program';
  }

  @override
  String get deskNodeFailDisk => 'za mało miejsca na dysku';

  @override
  String get deskNodeFailMissing => 'brak programu węzła';

  @override
  String get deskNodeFailExited => 'program węzła się zatrzymał';

  @override
  String deskNodeFailExitedCode(String code) {
    return 'program węzła się zatrzymał (kod wyjścia $code)';
  }

  @override
  String get deskNodeFailDefault => 'węzeł się nie uruchomił';

  @override
  String get deskNodeStageWaiting => 'łączenie z peerami';

  @override
  String get deskNodeStageHeaders => 'nagłówki';

  @override
  String get deskNodeStageChainDownload => 'pobieranie stanu łańcucha';

  @override
  String get deskNodeStageKernels => 'sprawdzanie łańcucha';

  @override
  String get deskNodeStageRangeProofs => 'sprawdzanie dowodów zakresu';

  @override
  String get deskNodeStageProcessing => 'przetwarzanie stanu łańcucha';

  @override
  String get deskNodeStageBlocks => 'bloki';

  @override
  String get deskNodeStageCompacting => 'kompaktowanie';

  @override
  String get deskNodeStageStopping => 'zatrzymywanie';

  @override
  String get deskNodeStageSyncing => 'synchronizacja';

  @override
  String get deskNodeLineWaiting => 'Łączenie z peerami';

  @override
  String deskNodeLineHeaders(String done, String total) {
    return 'Nagłówki · $done z $total';
  }

  @override
  String get deskNodeLineHeadersBare => 'Nagłówki';

  @override
  String deskNodeLineChain(String done, String total) {
    return 'Stan łańcucha · $done z $total GB';
  }

  @override
  String get deskNodeLineChainBare => 'Stan łańcucha';

  @override
  String deskNodeLineKernels(String done, String total) {
    return 'Sprawdzanie łańcucha · $done z $total mln';
  }

  @override
  String get deskNodeLineKernelsBare => 'Sprawdzanie łańcucha';

  @override
  String deskNodeLineRangeProofs(String done, String total) {
    return 'Sprawdzanie dowodów zakresu · $done z $total mln';
  }

  @override
  String get deskNodeLineRangeProofsBare => 'Sprawdzanie dowodów zakresu';

  @override
  String get deskNodeLineProcessing => 'Przetwarzanie stanu łańcucha';

  @override
  String deskNodeLineBlocks(String done, String total) {
    return 'Bloki · $done z $total';
  }

  @override
  String get deskNodeLineBlocksBare => 'Bloki';

  @override
  String get deskNodeLineCompacting => 'Kompaktowanie danych łańcucha';

  @override
  String get deskNodeLineStopping => 'Zatrzymywanie…';

  @override
  String get deskNodeLineSyncing => 'Synchronizacja';

  @override
  String deskNodeDurationHm(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String deskNodeDurationM(int minutes) {
    return '$minutes min';
  }

  @override
  String get deskTorNetworkLabel => 'Sieć Tor';

  @override
  String get deskTorNetworkHint => 'Ruch sieciowy przechodzi przez sieć Tor.';

  @override
  String get deskTorNodeOver => 'Przez Tor';

  @override
  String get deskTorNodeNotEncrypted => 'Za Torem bez szyfrowania';

  @override
  String get deskTorNodeWaits => 'Czeka na połączenie z Torem.';

  @override
  String get deskRecvTitle => 'Odbierz';

  @override
  String get deskRecvReceiving => 'Odbieranie';

  @override
  String deskRecvTurnOnFailed(String method) {
    return 'Nie włączono: $method';
  }

  @override
  String deskRecvTurnOffFailed(String method) {
    return 'Nie wyłączono: $method';
  }

  @override
  String get deskRecvOtherWays => 'Inne sposoby odbierania';

  @override
  String get deskRecvSettings => 'Ustawienia';

  @override
  String get deskRecvTorNotConnected => 'Tor nie jest połączony.';

  @override
  String get deskRecvTorStarting => 'Tor się uruchamia.';

  @override
  String get deskRecvTorDownText =>
      'Tor nie mógł się połączyć. Ponów albo wyłącz Tor.';

  @override
  String get deskRecvTorStartingText =>
      'Adresy będą osiągalne, gdy Tor się połączy.';

  @override
  String get deskRecvTryAgain => 'Spróbuj ponownie';

  @override
  String get deskRecvTagPaused => 'Wstrzymane';

  @override
  String get deskRecvTagStarting => 'Uruchamianie';

  @override
  String get deskRecvTagNotReachable => 'Nieosiągalny';

  @override
  String get deskRecvAddressUnreadable =>
      'Nie udało się odczytać adresu. Za chwilę otwórz Odbierz ponownie.';

  @override
  String get deskRecvEpicboxAddress => 'Stary adres Epicbox';

  @override
  String get deskRecvCopyEpicbox => 'Kopiuj adres Epicbox';

  @override
  String get deskRecvEpicboxIntro => 'Udostępnij go, aby dostać zapłatę.';

  @override
  String get deskRecvCheckSix =>
      'Czytając go na głos, sprawdź pierwsze sześć i ostatnie sześć znaków.';

  @override
  String get deskRecvHttpAddress => 'Adres Link · HTTP';

  @override
  String get deskRecvCopyHttp => 'Kopiuj adres Link · HTTP';

  @override
  String get deskRecvHttpIntro =>
      'Dla portfeli w tej samej sieci lokalnej, gdy ten portfel jest otwarty.';

  @override
  String get deskRecvDirectTor => 'Adres Link · Tor';

  @override
  String get deskRecvTorAddress => 'Adres Link · Tor';

  @override
  String get deskRecvCopyTor => 'Kopiuj adres Tor';

  @override
  String get deskRecvTorOnion =>
      'Niektóre portfele pokazują adres bez .onion; to ten sam adres.';

  @override
  String get deskRecvFiles => 'Pliki płatności';

  @override
  String get deskRecvSignTitle => 'Podpisz plik płatności';

  @override
  String get deskRecvOpen => 'Otwórz';

  @override
  String get deskRecvFinalizeTitle => 'Sfinalizuj plik odpowiedzi';

  @override
  String deskRecvSwitchLabel(String title) {
    return '$title, odbieranie';
  }

  @override
  String get deskSendStrategySmallest => 'Najmniejsze';

  @override
  String get deskSendStrategyAll => 'Wszystkie';

  @override
  String get deskSendBalanceAfter => 'Saldo po wysłaniu';

  @override
  String get deskSendSpendableWhile => 'Dostępne w trakcie potwierdzania';

  @override
  String deskSendSplitLine(int outputs, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      outputs,
      locale: localeName,
      other: 'Reszta podzielona na $outputs wyjścia (+$fee EPIC opłaty)',
      many: 'Reszta podzielona na $outputs wyjść (+$fee EPIC opłaty)',
      few: 'Reszta podzielona na $outputs wyjścia (+$fee EPIC opłaty)',
      one: 'Reszta podzielona na $outputs wyjście (+$fee EPIC opłaty)',
    );
    return '$_temp0';
  }

  @override
  String deskSendSplitWhy(int outputs, String each) {
    String _temp0 = intl.Intl.pluralLogic(
      outputs,
      locale: localeName,
      other:
          'Aby następna płatność nie czekała na potwierdzenie tej. Reszta wraca jako $outputs wyjścia po około $each EPIC zamiast jednego.',
      many:
          'Aby następna płatność nie czekała na potwierdzenie tej. Reszta wraca jako $outputs wyjść po około $each EPIC zamiast jednego.',
      few:
          'Aby następna płatność nie czekała na potwierdzenie tej. Reszta wraca jako $outputs wyjścia po około $each EPIC zamiast jednego.',
      one:
          'Aby następna płatność nie czekała na potwierdzenie tej. Reszta wraca jako $outputs wyjście po około $each EPIC zamiast jednego.',
    );
    return '$_temp0';
  }

  @override
  String get deskSendSplitWhyLabel => 'Dlaczego reszta jest dzielona';

  @override
  String deskSendLockNoChange(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bez reszty: $count wyjścia wydane co do grosza, nic nie czeka.',
      many: 'Bez reszty: $count wyjść wydanych co do grosza, nic nie czeka.',
      few: 'Bez reszty: $count wyjścia wydane co do grosza, nic nie czeka.',
      one: 'Bez reszty: $count wyjście wydane co do grosza, nic nie czeka.',
    );
    return '$_temp0';
  }

  @override
  String deskSendLockAll(int count, String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzeń',
      one: '$blocks potwierdzenia',
    );
    String _temp1 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzeń',
      one: '$blocks potwierdzenia',
    );
    String _temp2 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzeń',
      one: '$blocks potwierdzenia',
    );
    String _temp3 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzeń',
      one: '$blocks potwierdzenia',
    );
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Wszystko jest zablokowane: $count wyjścia, $amount EPIC, do $_temp0.',
      many:
          'Wszystko jest zablokowane: $count wyjść, $amount EPIC, do $_temp1.',
      few:
          'Wszystko jest zablokowane: $count wyjścia, $amount EPIC, do $_temp2.',
      one:
          'Wszystko jest zablokowane: $count wyjście, $amount EPIC, do $_temp3.',
    );
    return '$_temp4';
  }

  @override
  String deskSendLockSome(int count, String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzeń',
      one: '$blocks potwierdzenia',
    );
    String _temp1 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzeń',
      one: '$blocks potwierdzenia',
    );
    String _temp2 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzeń',
      one: '$blocks potwierdzenia',
    );
    String _temp3 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzeń',
      one: '$blocks potwierdzenia',
    );
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wyjścia zablokowane, $amount EPIC, do $_temp0.',
      many: '$count wyjść zablokowanych, $amount EPIC, do $_temp1.',
      few: '$count wyjścia zablokowane, $amount EPIC, do $_temp2.',
      one: '$count wyjście zablokowane, $amount EPIC, do $_temp3.',
    );
    return '$_temp4';
  }

  @override
  String deskSendStrategyLine(int count, String strategy) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Strategia tej płatności: $strategy · $count wyjścia.',
      many: 'Strategia tej płatności: $strategy · $count wyjść.',
      few: 'Strategia tej płatności: $strategy · $count wyjścia.',
      one: 'Strategia tej płatności: $strategy · $count wyjście.',
    );
    return '$_temp0';
  }

  @override
  String deskSendReviewSplit(int outputs, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      outputs,
      locale: localeName,
      other: 'Reszta podzielona na $outputs wyjścia (+$fee EPIC).',
      many: 'Reszta podzielona na $outputs wyjść (+$fee EPIC).',
      few: 'Reszta podzielona na $outputs wyjścia (+$fee EPIC).',
      one: 'Reszta podzielona na $outputs wyjście (+$fee EPIC).',
    );
    return '$_temp0';
  }

  @override
  String deskSendReviewSetAsideNone(String locked) {
    return '$locked EPIC wychodzi w całości; nic nie jest odkładane.';
  }

  @override
  String deskSendReviewSetAsideAll(String locked, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '($blocks bloku)',
      many: '($blocks bloków)',
      few: '($blocks bloki)',
      one: '($blocks blok)',
    );
    return 'Wszystko: $locked EPIC jest odłożone do potwierdzenia tej płatności $_temp0. Nic nie zostaje do wydania.';
  }

  @override
  String deskSendReviewSetAsideEverything(String locked, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '($blocks bloku)',
      many: '($blocks bloków)',
      few: '($blocks bloki)',
      one: '($blocks blok)',
    );
    return '$locked EPIC jest odłożone do potwierdzenia tej płatności $_temp0. Do tego czasu nie można wydać nic innego.';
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
      other: '($blocks bloku)',
      many: '($blocks bloków)',
      few: '($blocks bloki)',
      one: '($blocks blok)',
    );
    return '$locked EPIC jest odłożone do potwierdzenia tej płatności $_temp0. $spendable EPIC pozostaje do wydania.';
  }

  @override
  String get deskSendFactLocks => 'Blokuje';

  @override
  String get deskSendFactStrategy => 'Strategia';

  @override
  String deskSendFactStrategyValue(String strategy) {
    return '$strategy wyjścia, dla tej płatności';
  }

  @override
  String get deskSendAdvSmallest => '· Najmniejsze wyjścia';

  @override
  String get deskSendAdvSmallestNoSplit =>
      '· Najmniejsze wyjścia, reszta niedzielona';

  @override
  String get deskSendAdvAll => '· Wszystkie wyjścia';

  @override
  String get deskSendAdvAllNoSplit => '· Wszystkie wyjścia, reszta niedzielona';

  @override
  String get deskSendAdvanced => 'Opcje wysyłki';

  @override
  String get deskSendAdvStrategy => 'Strategia tej płatności';

  @override
  String get deskSendAdvSmallestText =>
      'Wydaje najmniejsze wyjścia, które pokrywają kwotę; pozostałe zostają do wydania.';

  @override
  String get deskSendAdvAllText =>
      'Wydaje wszystkie wyjścia do wydania i zwraca jedno wyjście reszty. Wszystko jest zablokowane do potwierdzenia; potem jest mniej, ale większych wyjść.';

  @override
  String get deskSendDefaultTag => 'domyślna';

  @override
  String get deskSendAdvAllNote =>
      'Wysłanie wszystkiego wydaje wszystkie wyjścia.';

  @override
  String get deskSendAdvSplit => 'Podziel resztę';

  @override
  String get deskSendAdvSplitText =>
      'Zwraca resztę jako kilka wyjść, gdy zostałoby ich mało, aby następna płatność nie musiała czekać.';

  @override
  String get deskSendAdvDefaults => 'Tylko dla tej płatności. Domyślne: ';

  @override
  String get deskSendAdvOutputsLink => 'Wyjścia';

  @override
  String get deskSendPickNone => 'Brak kontaktów';

  @override
  String get deskSendPickNoneText =>
      'Zapisz odbiorców w Kontaktach, a potem wybierz jednego tutaj.';

  @override
  String get deskSendPickOpen => 'Otwórz kontakty';

  @override
  String deskSendPickNoMatch(String query) {
    return 'Żaden kontakt nie pasuje do „$query”.';
  }

  @override
  String get deskSendPickTitle => 'Wybierz kontakt';

  @override
  String get deskSendPickDesc => 'Adres trafi do pola odbiorcy.';

  @override
  String get deskSendPickSearch => 'Szukaj w kontaktach';

  @override
  String get deskSendTitle => 'Wyślij';

  @override
  String get deskSendErrNoAddress => 'Dodaj adres, na który chcesz wysłać.';

  @override
  String get deskSendErrEpicbox => 'To nie jest prawidłowy adres Epicbox.';

  @override
  String get deskSendErrOwn => 'To własny adres tego portfela.';

  @override
  String get deskSendNoAnswer =>
      'Odbiorca nie odpowiedział. Nic nie zostało wysłane.';

  @override
  String get deskSendTorOnFailed => 'Nie włączono Tora';

  @override
  String get deskSendTorOffFailed => 'Nie wyłączono Tora';

  @override
  String get deskSendEpicboxOnFailed => 'Nie włączono Epicbox';

  @override
  String get deskSendNothingSpendable => 'Nie ma nic do wydania.';

  @override
  String get deskSendAllFailed =>
      'Nie udało się ustalić, ile można wysłać. Spróbuj ponownie za chwilę.';

  @override
  String get deskSendErrAmountEnter => 'Wpisz kwotę.';

  @override
  String get deskSendErrAmountDecimals =>
      'EPIC ma najwyżej 8 miejsc po przecinku.';

  @override
  String get deskSendErrAmountZero => 'Kwota musi być większa od 0.';

  @override
  String get deskSendErrAmountMore => 'Więcej niż dostępne saldo.';

  @override
  String get deskSendFileReadyTitle => 'Plik płatności gotowy';

  @override
  String get deskSendFileReadyText =>
      'Przekaż ten plik odbiorcy, a potem dokończ płatność plikiem odpowiedzi, który wróci.';

  @override
  String get deskSendFinalize => 'Sfinalizuj';

  @override
  String get deskSendNewSend => 'Wyślij kolejną';

  @override
  String get deskSendNodeNotSynced => 'Węzeł niezsynchronizowany';

  @override
  String get deskSendNodeSyncing =>
      'Wysyłanie będzie możliwe po synchronizacji węzła.';

  @override
  String get deskSendTorBlocked => 'Tor nie jest połączony';

  @override
  String get deskSendTorBlockedText =>
      'Nic nie zostanie wysłane, dopóki Tor się nie połączy albo nie zostanie wyłączony.';

  @override
  String get deskSendTorStarting => 'Tor się uruchamia';

  @override
  String get deskSendTorStartingText => 'Wysyłanie czeka na Tor.';

  @override
  String get deskSendEpicboxOff => 'Epicbox jest wyłączony';

  @override
  String deskSendEpicboxOffTab(String method) {
    return 'Włącz Stary adres Epicbox, aby wysyłać przez Epicbox, albo użyj: $method.';
  }

  @override
  String get deskSendEpicboxTurnOn => 'Włącz Stary adres Epicbox';

  @override
  String get deskSendDoneViaEpicbox =>
      'Przekazano do Epicbox. Zakończy się, gdy odbiorca odpowie.';

  @override
  String get deskSendViewTx => 'Pokaż w Aktywności';

  @override
  String get deskSendFailedTitle => 'Wysyłka nie powiodła się';

  @override
  String get deskSendReviewAgain => 'Sprawdź ponownie';

  @override
  String get deskSendTo => 'Do';

  @override
  String get deskSendToHelp =>
      'Wklej adres lub link płatności albo wpisz nazwę kontaktu.';

  @override
  String get deskSendToHint => 'Adres, link płatności lub kontakt';

  @override
  String get deskSendToSem => 'Odbiorca';

  @override
  String get deskSendClearTo => 'Wyczyść odbiorcę';

  @override
  String get deskSendContacts => 'Kontakty';

  @override
  String get deskSendNeedsTor => 'Link · Tor wymaga Tora';

  @override
  String get deskSendNeedsTorText =>
      'Adres onion jest osiągalny tylko przez Tor.';

  @override
  String get deskSendNoTorBuild => 'Ta wersja nie zawiera Tora.';

  @override
  String get deskSendTurnOnTor => 'Włącz Tor';

  @override
  String get deskSendHttpClearnet =>
      'Link · HTTP idzie bezpośrednio, bez Tora.';

  @override
  String get deskSendClear => 'Wyczyść';

  @override
  String get deskSendAmount => 'Kwota';

  @override
  String get deskSendAvailableNone => 'Dostępne —';

  @override
  String deskSendAvailable(String amount) {
    return 'Dostępne $amount EPIC';
  }

  @override
  String get deskSendAmountSem => 'Kwota w EPIC';

  @override
  String get deskSendAllButton => 'Maks.';

  @override
  String get deskSendConfirmingHidden =>
      'Część salda wciąż się potwierdza i nie można jej jeszcze wysłać.';

  @override
  String deskSendConfirming(String amount) {
    return '$amount EPIC wciąż się potwierdza i nie można ich jeszcze wysłać.';
  }

  @override
  String get deskSendMessage => 'Wiadomość';

  @override
  String get deskSendMessageHelp => 'Odbiorca ją zobaczy.';

  @override
  String get deskSendHintSent => 'Wysłano.';

  @override
  String get deskSendHintNode => 'Oczekiwanie na synchronizację węzła.';

  @override
  String get deskSendHintEpicbox => 'Oczekiwanie na połączenie z Epicbox.';

  @override
  String get deskSendHintTorWait => 'Oczekiwanie na połączenie z Torem.';

  @override
  String get deskSendHintTorBlocked => 'Ponów próbę z Torem albo go wyłącz.';

  @override
  String get deskSendHintNeedsTor => 'Włącz Tor, aby wysłać na adres onion.';

  @override
  String get deskSendHintFix => 'Popraw zaznaczone pola.';

  @override
  String get deskSendHintChecking => 'Sprawdzanie opłaty dla tej kwoty.';

  @override
  String get deskSendHintDefault =>
      'Przed sprawdzeniem nic nie zostanie wysłane.';

  @override
  String get deskSendReviewWaitTor => 'Oczekiwanie na Tor';

  @override
  String get deskSendReviewTorOff => 'Tor niepołączony';

  @override
  String get deskSendReview => 'Sprawdź';

  @override
  String get deskSendSummary => 'Podsumowanie';

  @override
  String get deskSendNetworkFee => 'Opłata sieciowa';

  @override
  String get deskSendTotal => 'Razem';

  @override
  String get deskSendUpdating =>
      'Saldo aktualizuje się podczas skanowania portfela.';

  @override
  String get deskSendFileLine1 => 'Bez połączenia.';

  @override
  String get deskSendMatching => 'Pasujące kontakty';

  @override
  String deskSendMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pasuje $count kontaktu',
      many: 'Pasuje $count kontaktów',
      few: 'Pasują $count kontakty',
      one: 'Pasuje $count kontakt',
    );
    return '$_temp0';
  }

  @override
  String get deskSendWrongPassword => 'Nieprawidłowe hasło.';

  @override
  String get deskSendNotConfirmed =>
      'Niepotwierdzone. Sprawdź Aktywność przed ponownym wysłaniem.';

  @override
  String get deskSendViaEpicbox => 'Epicbox (odbiorca może być offline)';

  @override
  String get deskSendViaDirect =>
      'Link · HTTP (portfel odbiorcy musi być otwarty)';

  @override
  String get deskSendViaTor => 'Link · Tor (portfel odbiorcy musi być otwarty)';

  @override
  String get deskSendViaFile => 'Plik płatności';

  @override
  String deskSendUsesAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Używa wszystkich wyjść: $count · reszta: 1 wyjście',
      many: 'Używa wszystkich wyjść: $count · reszta: 1 wyjście',
      few: 'Używa wszystkich wyjść: $count · reszta: 1 wyjście',
      one: 'Używa wszystkich wyjść: $count · reszta: 1 wyjście',
    );
    return '$_temp0';
  }

  @override
  String get deskSendReviewTitle => 'Sprawdź i wyślij';

  @override
  String get deskSendReviewDesc => 'Opublikowanej płatności nie można cofnąć.';

  @override
  String get deskSendFactTo => 'Do';

  @override
  String get deskSendCheckChars =>
      'Porównaj wyróżnione znaki z adresem od odbiorcy.';

  @override
  String get deskSendFactMessage => 'Wiadomość';

  @override
  String get deskSendPassword => 'Hasło';

  @override
  String get deskSendBusyFile => 'Tworzenie pliku.';

  @override
  String get deskSendBusyTor =>
      'Łączenie z portfelem odbiorcy przez Tor… To może potrwać. Nie zamykaj aplikacji.';

  @override
  String get deskSendBusy =>
      'Wysyłanie. Może to potrwać kilka sekund; nie zamykaj tego okna.';

  @override
  String get deskSendBack => 'Wstecz';

  @override
  String get deskSendSending => 'Wysyłanie';

  @override
  String deskSendConfirm(String amount) {
    return 'Wyślij $amount EPIC';
  }

  @override
  String deskSendEpicboxSwitched(String domain) {
    return 'Przełączono na $domain';
  }

  @override
  String get deskFinOpenFolder => 'Otwórz folder';

  @override
  String get deskFinFolderNotOpened => 'Nie otwarto folderu';

  @override
  String get deskFinWrongType => 'To nie plik odpowiedzi';

  @override
  String get deskFinWrongTypeText =>
      'Ten plik nie jest plikiem odpowiedzi. Wybierz plik odesłany przez odbiorcę.';

  @override
  String get deskFinUnreadable => 'Nie można odczytać pliku';

  @override
  String get deskFinUnreadableText =>
      'Nie udało się odczytać pliku. Może być uszkodzony albo wciąż kopiowany.';

  @override
  String get deskFinFailed => 'Finalizacja nie powiodła się';

  @override
  String get deskFinFailedText =>
      'Portfel nie mógł sfinalizować tego pliku. Może należy do innej transakcji albo jest już sfinalizowany.';

  @override
  String get deskFinNotPosted => 'Nie opublikowano';

  @override
  String get deskFinNotPostedText =>
      'Transakcja została sfinalizowana, ale węzeł jej nie przyjął. Sprawdź węzeł i spróbuj ponownie.';

  @override
  String get deskFinPickTitle => 'Plik odpowiedzi';

  @override
  String get deskFinPosted => 'Płatność opublikowana';

  @override
  String get deskFinTitle => 'Sfinalizuj plik odpowiedzi';

  @override
  String get deskFinTryAgain => 'Spróbuj ponownie';

  @override
  String get deskFinPostedText =>
      'Płatność została sfinalizowana i opublikowana w sieci. Śledź ją w Aktywności.';

  @override
  String get deskFinAnother => 'Sfinalizuj kolejny plik';

  @override
  String get deskFinViewActivity => 'Pokaż w Aktywności';

  @override
  String get deskFinBusy => 'Finalizowanie i publikowanie';

  @override
  String get deskFinChoose => 'Wybierz plik odpowiedzi';

  @override
  String get deskFinChooseFile => 'Wybierz plik';

  @override
  String get deskImpWrongType => 'To nie plik płatności';

  @override
  String get deskImpWrongTypeText =>
      'To nie jest plik płatności. Wybierz plik .tx od nadawcy.';

  @override
  String get deskImpUnreadable => 'Nie można odczytać pliku';

  @override
  String get deskImpUnreadableText =>
      'Nie udało się odczytać pliku. Może być uszkodzony albo wciąż kopiowany.';

  @override
  String get deskImpNoPlace => 'Nic nie podpisano';

  @override
  String get deskImpNoPlaceText =>
      'Nie wybrano miejsca na plik odpowiedzi, więc nic nie zostało podpisane.';

  @override
  String get deskImpFailed => 'Podpisanie nie powiodło się';

  @override
  String get deskImpFailedText =>
      'Portfel nie mógł podpisać tego pliku. Może być przeznaczony dla innego portfela albo już użyty.';

  @override
  String deskImpFailedDetail(String detail) {
    return 'Portfel nie mógł podpisać tego pliku. Może być przeznaczony dla innego portfela albo już użyty. $detail.';
  }

  @override
  String get deskImpPickTitle => 'Plik płatności';

  @override
  String get deskImpTitle => 'Podpisz plik płatności';

  @override
  String get deskImpNoticeTitle => 'Podpisanie niczego nie wydaje';

  @override
  String get deskImpNoticeText =>
      'Odeślij plik odpowiedzi nadawcy tą samą drogą, którą przyszedł plik.';

  @override
  String get deskImpSaved => 'Zapisano odpowiedź';

  @override
  String get deskImpSavedText =>
      'Odeślij plik odpowiedzi nadawcy. EPIC dotrą, gdy nadawca go sfinalizuje.';

  @override
  String get deskImpAmount => 'Kwota ';

  @override
  String get deskImpAnother => 'Podpisz kolejny plik';

  @override
  String get deskImpBusy => 'Podpisywanie pliku';

  @override
  String get deskImpChoose => 'Wybierz plik płatności';

  @override
  String get deskImpChooseText =>
      'Portfel go podpisze i zapisze odpowiedź dla nadawcy.';

  @override
  String get deskActNotUpdated => 'Nie zaktualizowano';

  @override
  String get deskActSearchHint => 'Szukaj płatności';

  @override
  String get deskActSearchLabel => 'Szukaj płatności';

  @override
  String get deskActClearSearch => 'Wyczyść wyszukiwanie';

  @override
  String get deskActRefresh => 'Odśwież';

  @override
  String get deskActTitle => 'Aktywność';

  @override
  String get deskActDetailReceived => 'Płatność przychodząca';

  @override
  String get deskActDetailSent => 'Płatność wychodząca';

  @override
  String get deskActLoading => 'Wczytywanie płatności';

  @override
  String get deskActWaitingNode => 'Oczekiwanie na synchronizację węzła.';

  @override
  String get deskActFilterAll => 'Wszystkie';

  @override
  String get deskActFilterReceived => 'Odebrane';

  @override
  String get deskActFilterSent => 'Wysłane';

  @override
  String deskActNoMatchTitle(String query) {
    return 'Brak wyników dla „$query”.';
  }

  @override
  String deskActPageOf(int page, int pages) {
    return 'Strona $page z $pages';
  }

  @override
  String get deskActPrevPage => 'Poprzednia strona';

  @override
  String get deskActNextPage => 'Następna strona';

  @override
  String get deskActPages => 'Strony';

  @override
  String get deskActColFromTo => 'Od / do';

  @override
  String get deskActColStatus => 'Stan';

  @override
  String get deskActColTime => 'Godzina';

  @override
  String get deskActColAmount => 'Kwota';

  @override
  String get deskActEmptyTitle => 'Brak płatności';

  @override
  String get deskActEmptyText => 'Wysłane i odebrane płatności, od najnowszej.';

  @override
  String get deskActShowAddress => 'Pokaż adres';

  @override
  String get deskActReceiveFile => 'Odbierz plik';

  @override
  String get deskConTitle => 'Kontakty';

  @override
  String get deskConLoading => 'Wczytywanie kontaktów';

  @override
  String get deskConNewTitle => 'Nowy kontakt';

  @override
  String get deskConEditTitle => 'Edytuj kontakt';

  @override
  String get deskConDetailsTitle => 'Szczegóły';

  @override
  String get deskConSearchHint => 'Nazwa lub adres';

  @override
  String get deskConSearchLabel => 'Szukaj w kontaktach';

  @override
  String get deskConClearSearch => 'Wyczyść wyszukiwanie';

  @override
  String deskConCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kontaktu',
      many: '$count kontaktów',
      few: '$count kontakty',
      one: '$count kontakt',
    );
    return '$_temp0';
  }

  @override
  String get deskConNoMatches => 'Brak wyników';

  @override
  String deskConMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wyniku',
      many: '$count wyników',
      few: '$count wyniki',
      one: '$count wynik',
    );
    return '$_temp0';
  }

  @override
  String get deskConSortName => 'Nazwa';

  @override
  String get deskConSortRecent => 'Ostatnie';

  @override
  String get deskConNone => 'Brak kontaktów';

  @override
  String get deskConNoMatchList => 'Brak pasujących kontaktów';

  @override
  String get deskConAdd => 'Dodaj kontakt';

  @override
  String get deskConIdle => 'Wybierz kontakt.';

  @override
  String get deskConEmptyTitle => 'Brak kontaktów';

  @override
  String get deskConEmptyText => 'Kontakt to nazwa dla adresu.';

  @override
  String get deskConSendToAddress => 'Wyślij na adres';

  @override
  String deskConLastTx(String when) {
    return 'Ostatnia płatność: $when';
  }

  @override
  String get deskConSend => 'Wyślij';

  @override
  String get deskConEdit => 'Edytuj';

  @override
  String get deskConStar => 'Oznacz gwiazdką';

  @override
  String get deskConUnstar => 'Usuń gwiazdkę';

  @override
  String get deskConDelete => 'Usuń';

  @override
  String get deskConNotDeleted => 'Nie usunięto';

  @override
  String deskConDeleted(String name) {
    return 'Usunięto: $name';
  }

  @override
  String get deskConNote => 'Notatka';

  @override
  String deskConTxWith(String name) {
    return 'Płatności z: $name';
  }

  @override
  String get deskConAllTx => 'Wszystkie płatności';

  @override
  String get deskConTxNone =>
      'Brak płatności z tym kontaktem. Płatności z ekranu Wyślij pojawią się tutaj.';

  @override
  String get deskConTxReceived => 'Odebrana';

  @override
  String get deskConTxSent => 'Wysłana';

  @override
  String get deskConErrName => 'Nadaj kontaktowi nazwę.';

  @override
  String get deskConErrAddressEmpty => 'Dodaj adres.';

  @override
  String get deskConErrAddressInvalid =>
      'To nie jest prawidłowy adres. Użyj adresu Epicbox (es5x…@serwer), adresu Link (https://…), adresu onion (….onion) lub linku epic1 (epic:epic1…).';

  @override
  String get deskConAddPicture => 'Dodaj zdjęcie';

  @override
  String get deskConChangePicture => 'Zmień zdjęcie';

  @override
  String get deskConRemovePicture => 'Usuń';

  @override
  String get deskConPictureHelp =>
      'PNG, JPEG, WebP lub GIF, do 10 MB. Aplikacja przechowuje małą kopię.';

  @override
  String get deskConFieldName => 'Nazwa';

  @override
  String get deskConFieldAddress => 'Adres';

  @override
  String get deskConSaveFailed => 'Nie zapisano kontaktu';

  @override
  String get deskConSave => 'Zapisz kontakt';

  @override
  String deskConDeleteTitle(String name) {
    return 'Usunąć kontakt $name?';
  }

  @override
  String get deskConDeleteBody =>
      'Usuwa kontakt; wcześniejsze płatności zostają w Aktywności. Tego nie można cofnąć.';

  @override
  String get deskConKeep => 'Zachowaj kontakt';

  @override
  String get deskConDeleteAction => 'Usuń kontakt';

  @override
  String get deskOutNotUpdated => 'Nie zaktualizowano';

  @override
  String get deskOutTitle => 'Wyjścia';

  @override
  String get deskOutRefresh => 'Odśwież';

  @override
  String get deskOutLockedNote =>
      'Zablokowane wyjścia są wydawane przez trwającą transakcję. Reszta jest widoczna w polu „Zablokowane w wysyłkach” i nie wlicza się do sumy Razem, dopóki transakcja się nie zakończy, więc Razem liczy monety tylko raz.';

  @override
  String get deskOutIntro =>
      'Wyjścia to części, z których składa się saldo. Płatność wydaje całe wyjścia i zwraca resztę jako nowe wyjście.';

  @override
  String deskOutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wyjścia',
      many: '$count wyjść',
      few: '$count wyjścia',
      one: '$count wyjście',
    );
    return '$_temp0';
  }

  @override
  String deskOutCardWait(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzenia',
      one: '$blocks potwierdzenie',
    );
    return 'Poczekaj, aż trwająca transakcja będzie mieć $_temp0.';
  }

  @override
  String get deskOutSplitNothing => 'Na razie nie ma czego dzielić.';

  @override
  String deskOutSplitSpends(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wydaje $count wyjścia.',
      many: 'Wydaje $count wyjść.',
      few: 'Wydaje $count wyjścia.',
      one: 'Wydaje $count wyjście.',
    );
    return '$_temp0';
  }

  @override
  String deskOutSplitSpendsFee(int count, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wydaje $count wyjścia. Opłata co najmniej $fee EPIC.',
      many: 'Wydaje $count wyjść. Opłata co najmniej $fee EPIC.',
      few: 'Wydaje $count wyjścia. Opłata co najmniej $fee EPIC.',
      one: 'Wydaje $count wyjście. Opłata co najmniej $fee EPIC.',
    );
    return '$_temp0';
  }

  @override
  String get deskOutConsNothing => 'Na razie nie ma czego scalać.';

  @override
  String get deskOutConsOne => 'Nie ma czego scalać: jedno wyjście do wydania.';

  @override
  String deskOutConsInto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wyjścia w 1.',
      many: '$count wyjść w 1.',
      few: '$count wyjścia w 1.',
      one: '$count wyjście w 1.',
    );
    return '$_temp0';
  }

  @override
  String deskOutConsIntoFee(int count, String fee) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wyjścia w 1. Opłata $fee EPIC.',
      many: '$count wyjść w 1. Opłata $fee EPIC.',
      few: '$count wyjścia w 1. Opłata $fee EPIC.',
      one: '$count wyjście w 1. Opłata $fee EPIC.',
    );
    return '$_temp0';
  }

  @override
  String get deskOutSplitCardTitle => 'Podziel';

  @override
  String get deskOutSplitCardText =>
      'Tworzy więcej wyjść z salda do wydania, aby kilka płatności mogło iść jedna po drugiej bez czekania.';

  @override
  String get deskOutSplitCardButton => 'Podziel…';

  @override
  String get deskOutConsCardTitle => 'Scal';

  @override
  String get deskOutConsCardText =>
      'Łączy wszystkie wyjścia do wydania w jedno. Niższe opłaty przy następnej płatności; wszystko jest zablokowane do potwierdzenia.';

  @override
  String get deskOutConsCardButton => 'Scal…';

  @override
  String get deskOutNotLoadedTitle => 'Nie wczytano wyjść';

  @override
  String get deskOutNotLoadedText => 'Odśwież, aby spróbować ponownie.';

  @override
  String get deskOutLoading => 'Wczytywanie danych portfela';

  @override
  String get deskOutNoneTitle => 'Brak wyjść';

  @override
  String get deskOutNoneText => 'Pierwsza odebrana płatność utworzy jedno.';

  @override
  String get deskOutFilterAll => 'Wszystkie';

  @override
  String get deskOutFilterSpendable => 'Do wydania';

  @override
  String get deskOutFilterConfirming => 'Potwierdzane';

  @override
  String get deskOutFilterLocked => 'Zablokowane';

  @override
  String get deskOutSearchHint => 'Zobowiązanie';

  @override
  String get deskOutSearchLabel => 'Szukaj wyjść';

  @override
  String get deskOutClearSearch => 'Wyczyść wyszukiwanie';

  @override
  String get deskOutShowSpent => 'Pokaż wydane';

  @override
  String get deskOutNoMatchTitle => 'Brak pasujących wyjść';

  @override
  String get deskOutNoMatchText =>
      'Spróbuj innego zobowiązania albo wyczyść filtr.';

  @override
  String get deskOutClearFilter => 'Wyczyść filtr';

  @override
  String get deskOutTileSpendable => 'Do wydania';

  @override
  String get deskOutTileConfirming => 'Potwierdzane';

  @override
  String get deskOutTileImmature => 'Nagrody za kopanie';

  @override
  String get deskOutTileLocked => 'Zablokowane w wysyłkach';

  @override
  String get deskOutTileTotal => 'Razem';

  @override
  String get deskOutStrategyTitle => 'Strategia wysyłek';

  @override
  String get deskOutStrategySmallest => 'Najmniejsze';

  @override
  String get deskOutStrategyAll => 'Wszystkie';

  @override
  String get deskOutStrategyHelpTitle => 'Najmniejsze czy Wszystkie';

  @override
  String get deskOutSplitChangeTitle => 'Podziel resztę';

  @override
  String get deskOutSplitChangeText =>
      'Gdy po płatności zostałyby mniej niż 3 wyjścia do wydania, a jej reszta wynosi co najmniej 1 EPIC, reszta wraca jako najwyżej 4 wyjścia po co najmniej 0,5 EPIC. Każde dodatkowe wyjście kosztuje 0,004 EPIC.';

  @override
  String get deskOutColValue => 'Wartość';

  @override
  String get deskOutColStatus => 'Stan';

  @override
  String get deskOutColConfirmations => 'Potwierdzenia';

  @override
  String get deskOutColHeight => 'Wysokość';

  @override
  String get deskOutColTransaction => 'Transakcja';

  @override
  String get deskOutColCommitment => 'Zobowiązanie';

  @override
  String get deskOutStatusSpendable => 'Do wydania';

  @override
  String get deskOutStatusConfirming => 'Potwierdzane';

  @override
  String deskOutConfirmations(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number potwierdzenia',
      many: '$number potwierdzeń',
      few: '$number potwierdzenia',
      one: '$number potwierdzenie',
    );
    return '$_temp0';
  }

  @override
  String get deskOutStatusAwaiting => 'Czeka na odpowiedź';

  @override
  String get deskOutNoteWaitingSender => 'czeka na nadawcę';

  @override
  String get deskOutStatusUnpaid => 'Niezapłacona faktura';

  @override
  String get deskOutNoteNotInBalance => 'poza saldem';

  @override
  String get deskOutStatusImmature => 'Dojrzewa';

  @override
  String deskOutNoteBlocksToGo(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jeszcze $number potwierdzenia',
      many: 'jeszcze $number potwierdzeń',
      few: 'jeszcze $number potwierdzenia',
      one: 'jeszcze $number potwierdzenie',
    );
    return '$_temp0';
  }

  @override
  String get deskOutStatusMining => 'Kopanie';

  @override
  String get deskOutStatusLocked => 'Zablokowane';

  @override
  String deskOutNoteBySend(int id) {
    return 'przez wysyłkę #$id';
  }

  @override
  String deskOutNoteByPendingSend(String date) {
    return 'przez trwającą wysyłkę · $date';
  }

  @override
  String get deskOutStatusSpent => 'Wydane';

  @override
  String deskOutTxReceived(String date) {
    return 'Odebrano $date';
  }

  @override
  String deskOutTxSent(String date) {
    return 'Wysłano $date';
  }

  @override
  String deskOutCopyCommitment(String short) {
    return 'Kopiuj zobowiązanie $short';
  }

  @override
  String deskOutSplitSpentPart(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wyjścia ($amount EPIC)',
      many: '$count wyjść ($amount EPIC)',
      few: '$count wyjścia ($amount EPIC)',
      one: '$count wyjście ($amount EPIC)',
    );
    return '$_temp0';
  }

  @override
  String deskOutSplitMadePart(int count, String amount) {
    return 'nowe wyjścia ($count) po około $amount EPIC';
  }

  @override
  String deskOutConsMadePart(String amount) {
    return 'jedno wyjście na $amount EPIC';
  }

  @override
  String deskOutSplitDialogText(String spent, String made, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzenia',
      one: '$blocks potwierdzenie',
    );
    return 'Wydaje $spent i tworzy $made. Wszystko do wydania jest zablokowane na $_temp0.';
  }

  @override
  String deskOutConsDialogText(String spent, String made, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzenia',
      one: '$blocks potwierdzenie',
    );
    return 'Wydaje $spent i tworzy $made. Wszystko do wydania jest zablokowane na $_temp0.';
  }

  @override
  String get deskOutFactFee => 'Opłata sieciowa';

  @override
  String get deskOutFactEach => 'Każde wyjście';

  @override
  String deskOutFactAbout(String amount) {
    return 'około $amount EPIC';
  }

  @override
  String get deskOutFactLocked => 'Zablokowane';

  @override
  String deskOutFactLockedValue(String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzenia',
      one: '$blocks potwierdzenie',
    );
    return '$amount EPIC, $_temp0. Nic nie zostaje do wydania.';
  }

  @override
  String get deskOutMakeLabel => 'Liczba wyjść';

  @override
  String get deskOutMakeRange => 'Od 2 do 10.';

  @override
  String get deskOutStepperFewer => 'Mniej';

  @override
  String get deskOutStepperMore => 'Więcej';

  @override
  String get deskOutFeeWorking => 'Obliczanie opłaty';

  @override
  String get deskOutNoEstimate => 'Brak oszacowania';

  @override
  String get deskOutEachMin => 'Każde wyjście musi mieć co najmniej 0,5 EPIC.';

  @override
  String get deskOutNotEnoughFee => 'Za mało, by pokryć opłatę.';

  @override
  String deskOutSplitInto(int count) {
    return 'Podziel na $count';
  }

  @override
  String get deskOutConsolidateButton => 'Scal';

  @override
  String get deskOutPostingSplit =>
      'Tworzenie i publikowanie podziału. Nie zamykaj aplikacji.';

  @override
  String get deskOutPostingCons =>
      'Tworzenie i publikowanie scalenia. Nie zamykaj aplikacji.';

  @override
  String get deskOutSplitPosted => 'Podział opublikowany';

  @override
  String get deskOutConsPosted => 'Scalenie opublikowane';

  @override
  String deskOutSplitDoneText(int count, String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzenia',
      one: '$blocks potwierdzenie',
    );
    String _temp1 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzenia',
      one: '$blocks potwierdzenie',
    );
    String _temp2 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzenia',
      one: '$blocks potwierdzenie',
    );
    String _temp3 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzenia',
      one: '$blocks potwierdzenie',
    );
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count wyjścia po około $amount EPIC, w trakcie potwierdzania. Zablokowane na $_temp0.',
      many:
          '$count wyjść po około $amount EPIC, w trakcie potwierdzania. Zablokowane na $_temp1.',
      few:
          '$count wyjścia po około $amount EPIC, w trakcie potwierdzania. Zablokowane na $_temp2.',
      one:
          '$count wyjście po około $amount EPIC, w trakcie potwierdzania. Zablokowane na $_temp3.',
    );
    return '$_temp4';
  }

  @override
  String deskOutConsDoneText(String amount, int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other: '$blocks potwierdzenia',
      many: '$blocks potwierdzeń',
      few: '$blocks potwierdzenia',
      one: '$blocks potwierdzenie',
    );
    return 'Jedno wyjście na $amount EPIC, w trakcie potwierdzania. Zablokowane na $_temp0.';
  }

  @override
  String get deskOutNotPostedTitle => 'Nie opublikowano';

  @override
  String get deskOutNotPostedSplit =>
      'Podział został utworzony i zapisany, ale węzeł go nie przyjął. Opublikuj go ponownie albo anuluj, aby odblokować wyjścia.';

  @override
  String get deskOutNotPostedCons =>
      'Scalenie zostało utworzone i zapisane, ale węzeł go nie przyjął. Opublikuj je ponownie albo anuluj, aby odblokować wyjścia.';

  @override
  String get deskOutCancelSplit => 'Anuluj podział';

  @override
  String get deskOutCancelCons => 'Anuluj scalenie';

  @override
  String get deskOutPostAgain => 'Opublikuj ponownie';

  @override
  String get deskOutNotDoneTitle => 'Nie wykonano';

  @override
  String deskOutNotDoneText(String error) {
    return '$error. Wyjścia są bez zmian.';
  }

  @override
  String get deskOutSomethingWrong => 'Coś poszło nie tak';

  @override
  String get deskOutTryAgain => 'Spróbuj ponownie';

  @override
  String get deskOutToastNotPosted => 'Nie opublikowano';

  @override
  String get deskOutToastNotCancelled => 'Nie anulowano';

  @override
  String get deskOutSplitDialogTitle => 'Podział wyjść';

  @override
  String get deskOutConsDialogTitle => 'Scalanie wyjść';

  @override
  String get deskOutPostingDesc => 'Publikowanie';

  @override
  String get deskOutDoneDesc => 'Gotowe';

  @override
  String get deskOutSplitDesc =>
      'Więcej wyjść, aby kilka płatności mogło iść jedna po drugiej.';

  @override
  String get deskOutConsDesc => 'Jedno wyjście zamiast wielu.';

  @override
  String deskOutNothingText(String what) {
    return 'Nie ma czego scalać: portfel ma $what.';
  }

  @override
  String get deskOutWhatFewer => 'mniej niż dwa wyjścia do wydania';

  @override
  String get deskOutWhatOne => 'jedno wyjście do wydania';

  @override
  String get deskOvNotUpdated => 'Nie zaktualizowano';

  @override
  String get deskOvNodeNotStarted => 'Nie uruchomiono węzła';

  @override
  String get deskOvNodeAddrTitle => 'Zaktualizowano adres węzła';

  @override
  String deskOvNodeAddrText(String node) {
    return 'Zapisano jako $node.';
  }

  @override
  String get deskOvNodeIncompatTitle => 'Niezgodna wersja węzła';

  @override
  String deskOvNodeUrl(String url) {
    return 'Węzeł: $url';
  }

  @override
  String get deskOvUsePublicNode => 'Użyj węzła publicznego';

  @override
  String get deskOvUseLocalNode => 'Użyj węzła lokalnego';

  @override
  String get deskOvHide => 'Ukryj';

  @override
  String deskOvCantReachNode(String url) {
    return 'Brak połączenia z węzłem $url';
  }

  @override
  String get deskOvCantReachNodeText =>
      'Salda mogą być nieaktualne. Sprawdź węzeł albo wybierz inny w ustawieniach węzła.';

  @override
  String get deskOvStartNode => 'Uruchom węzeł';

  @override
  String get deskOvNodeSettings => 'Ustawienia węzła';

  @override
  String get deskOvTitle => 'Start';

  @override
  String get deskOvShowAmounts => 'Pokaż kwoty';

  @override
  String get deskOvHideAmounts => 'Ukryj kwoty';

  @override
  String get deskOvRefresh => 'Odśwież';

  @override
  String get deskOvStepDone => 'gotowe';

  @override
  String get deskOvStepNow => 'w toku';

  @override
  String get deskOvStepWait => 'oczekuje';

  @override
  String deskOvStepSemantics(String text, String state) {
    return '$text, $state';
  }

  @override
  String get deskOvStartingUp => 'Uruchamianie';

  @override
  String get deskOvStepUnlocked => 'Portfel odblokowany';

  @override
  String get deskOvStepConnected => 'Połączono z węzłem';

  @override
  String get deskOvStepUpdating => 'Aktualizowanie sald';

  @override
  String get deskOvStepEpicbox => 'Uruchamianie odbioru przez Epicbox';

  @override
  String deskOvSyncTitle(int percent) {
    return 'Synchronizacja węzła: $percent %';
  }

  @override
  String get deskOvSyncText => 'Pobieranie bloków.';

  @override
  String get deskOvSyncProgress => 'Postęp synchronizacji węzła';

  @override
  String deskOvSyncOfChain(int percent) {
    return '$percent % łańcucha';
  }

  @override
  String get deskOvReceiveEpic => 'Odbierz EPIC';

  @override
  String get deskOvSend => 'Wyślij';

  @override
  String get deskOvReceive => 'Odbierz';

  @override
  String get deskOvSendWaits => 'Wysyłanie wróci po synchronizacji węzła.';

  @override
  String deskOvAsOfBlock(String block) {
    return 'Stan na blok $block';
  }

  @override
  String get deskOvEmptyHint => 'Udostępnij adres, aby odebrać pierwsze EPIC.';

  @override
  String get deskOvFiatNote => '  całe saldo';

  @override
  String get deskOvBreakTotal => 'Razem';

  @override
  String get deskOvUpdating => 'Aktualizacja';

  @override
  String get deskOvHiddenAmount => 'Ukryta kwota';

  @override
  String get deskOvLoading => 'Wczytywanie płatności';

  @override
  String get deskOvEmptyTitle => 'Brak płatności';

  @override
  String deskOvEmptyText(int blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      blocks,
      locale: localeName,
      other:
          'Odebrane EPIC są najpierw potwierdzane, a po $blocks potwierdzenia do wydania.',
      many:
          'Odebrane EPIC są najpierw potwierdzane, a po $blocks potwierdzeniach do wydania.',
      few:
          'Odebrane EPIC są najpierw potwierdzane, a po $blocks potwierdzeniach do wydania.',
      one:
          'Odebrane EPIC są najpierw potwierdzane, a po $blocks potwierdzeniu do wydania.',
    );
    return '$_temp0';
  }

  @override
  String get deskOvShowAddress => 'Pokaż adres';

  @override
  String get deskOvReceiveFile => 'Odbierz plik';

  @override
  String get deskOvRecent => 'Ostatnia aktywność';

  @override
  String deskOvViewAll(int count) {
    return 'Zobacz wszystkie: $count';
  }

  @override
  String deskOvPendingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count płatności plikiem do sfinalizowania',
      many: '$count płatności plikiem do sfinalizowania',
      few: '$count płatności plikiem do sfinalizowania',
      one: '$count płatność plikiem do sfinalizowania',
    );
    return '$_temp0';
  }

  @override
  String get deskOvPendingText => 'Sfinalizuj plikiem odpowiedzi od odbiorcy.';

  @override
  String get deskOvFinalize => 'Sfinalizuj';

  @override
  String get deskTxMiningReward => 'Nagroda za kopanie';

  @override
  String get deskTxReceived => 'Odebrana';

  @override
  String get deskTxSent => 'Wysłana';

  @override
  String get deskTxUnknownSender => 'Nieznany nadawca';

  @override
  String get deskTxUnknownRecipient => 'Nieznany odbiorca';

  @override
  String get deskTxNoteBlock => 'Czas bloku. Nadawca jest nieznany.';

  @override
  String get deskTxNoteScanTime =>
      'Czas skanowania; nie udało się odczytać czasu bloku. Nadawca nie jest zapisany.';

  @override
  String get deskTxNoteUnknown => 'Nadawca nie jest zapisany.';

  @override
  String get deskTxFoundRestoredLabel => 'Przywrócona';

  @override
  String get deskTxFoundRestoredLine => 'Znaleziona w łańcuchu';

  @override
  String get deskTxFoundRestoredStep => 'Znaleziona w łańcuchu';

  @override
  String get deskTxFoundRestoredTip =>
      'Znaleziona w łańcuchu przy przywracaniu tego portfela. Nadawca nie jest zapisany.';

  @override
  String get deskTxFoundRescanLabel => 'Ze sprawdzenia salda';

  @override
  String get deskTxFoundRescanLine => 'Znaleziona przy sprawdzaniu salda';

  @override
  String get deskTxFoundRescanStep => 'Znaleziona przy sprawdzaniu salda';

  @override
  String get deskTxFoundRescanTip =>
      'Znaleziona w łańcuchu przy sprawdzaniu salda. Nadawca nie jest zapisany.';

  @override
  String get deskTxFoundScanLine => 'Znaleziona przy skanowaniu';

  @override
  String get deskTxFoundScanStep => 'Znaleziona przy skanowaniu';

  @override
  String get deskTxFoundScanTip =>
      'Znaleziona w łańcuchu przy skanowaniu. Nadawca nie jest zapisany.';

  @override
  String get deskTxBackupTip => 'Zaimportowano z pliku danych portfela.';

  @override
  String get deskTxFromBackup => 'Zaimportowana';

  @override
  String get deskTxStatusImmature => 'Dojrzewa';

  @override
  String get deskTxStatusWaitingSender => 'Czeka na nadawcę';

  @override
  String get deskTxStatusWaitingResponseFile => 'Czeka na plik odpowiedzi';

  @override
  String get deskTxStatusWaitingRecipient => 'Czeka na odbiorcę';

  @override
  String get deskTxStatusWaitingBlock => 'Czeka na blok';

  @override
  String deskTxStatusConfirming(int confirmations, int needed) {
    return 'Potwierdzanie $confirmations/$needed';
  }

  @override
  String get deskTxStatusCancelled => 'Anulowana';

  @override
  String get deskTxToday => 'dzisiaj';

  @override
  String get deskTxYesterday => 'wczoraj';

  @override
  String deskTxDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia temu',
      many: '$count dni temu',
      few: '$count dni temu',
      one: '$count dzień temu',
    );
    return '$_temp0';
  }

  @override
  String deskTxTodayAt(String time) {
    return 'Dzisiaj $time';
  }

  @override
  String deskTxDayToday(String date) {
    return 'Dzisiaj · $date';
  }

  @override
  String deskTxDayYesterday(String date) {
    return 'Wczoraj · $date';
  }

  @override
  String deskTxFee(String amount) {
    return 'Opłata $amount';
  }

  @override
  String get deskTxFinalize => 'Sfinalizuj';

  @override
  String deskTxSemReceived(String amount, String who, String status) {
    return 'Odebrano $amount, $who, $status';
  }

  @override
  String deskTxSemSent(String amount, String who, String status) {
    return 'Wysłano $amount, $who, $status';
  }

  @override
  String deskTxSemKind(String kind, String amount, String who, String status) {
    return '$kind $amount, $who, $status';
  }

  @override
  String get deskTxHiddenAmount => 'ukryta kwota';

  @override
  String get deskTxNowBackup =>
      'Zaimportowano z pliku danych portfela. Status nie został sprawdzony w łańcuchu.';

  @override
  String deskTxNowImmature(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Dojrzewa. Można wydać po $countString potwierdzenia. Nagroda może przepaść, jeśli jej blok zostanie wcześniej zastąpiony.',
      many:
          'Dojrzewa. Można wydać po $countString potwierdzeniach. Nagroda może przepaść, jeśli jej blok zostanie wcześniej zastąpiony.',
      few:
          'Dojrzewa. Można wydać po $countString potwierdzeniach. Nagroda może przepaść, jeśli jej blok zostanie wcześniej zastąpiony.',
      one:
          'Dojrzewa. Można wydać po $countString potwierdzeniu. Nagroda może przepaść, jeśli jej blok zostanie wcześniej zastąpiony.',
    );
    return '$_temp0';
  }

  @override
  String get deskTxNowWaitingSender => 'Czeka, aż nadawca ją opublikuje.';

  @override
  String get deskTxNowWaitingResponseFile =>
      'Czeka na plik odpowiedzi. Sfinalizuj, gdy dotrze.';

  @override
  String get deskTxNowWaitingRecipient =>
      'Czeka na podpis odbiorcy. Nic nie opuści portfela przed finalizacją.';

  @override
  String get deskTxNowPosted => 'Opublikowana w sieci, czeka na blok.';

  @override
  String deskTxNowConfirming(int confirmations, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      needed,
      locale: localeName,
      other: 'W bloku, $confirmations z $needed potwierdzenia.',
      many: 'W bloku, $confirmations z $needed potwierdzeń.',
      few: 'W bloku, $confirmations z $needed potwierdzeń.',
      one: 'W bloku, $confirmations z $needed potwierdzenia.',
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
      other: 'Potwierdzona, $confirmationsString potwierdzenia.',
      many: 'Potwierdzona, $confirmationsString potwierdzeń.',
      few: 'Potwierdzona, $confirmationsString potwierdzenia.',
      one: 'Potwierdzona, $confirmationsString potwierdzenie.',
    );
    return '$_temp0';
  }

  @override
  String get deskTxNowCancelled => 'Anulowana';

  @override
  String get deskTxNotCancelled => 'Nie anulowano';

  @override
  String get deskTxCancelled => 'Transakcja anulowana';

  @override
  String get deskTxCancelling => 'Anulowanie';

  @override
  String get deskTxHeadRestored => 'przywrócona';

  @override
  String get deskTxHeadFoundOnChain => 'Znaleziona w łańcuchu';

  @override
  String get deskTxHeadBackup => 'zaimportowana z pliku danych portfela';

  @override
  String deskTxHeadFrom(String who) {
    return 'nadawca: $who';
  }

  @override
  String deskTxHeadTo(String who) {
    return 'odbiorca: $who';
  }

  @override
  String get deskTxSubProgress => 'Postęp';

  @override
  String get deskTxSubDetails => 'Szczegóły';

  @override
  String get deskTxFactDate => 'Data';

  @override
  String get deskTxFactFrom => 'Od';

  @override
  String get deskTxFactTo => 'Do';

  @override
  String get deskTxCopyAddress => 'Kopiuj adres';

  @override
  String get deskTxFactMethod => 'Metoda';

  @override
  String get deskTxFactAmount => 'Kwota';

  @override
  String get deskTxFactFee => 'Opłata';

  @override
  String get deskTxFactTotal => 'Razem';

  @override
  String get deskTxFactMessage => 'Wiadomość';

  @override
  String get deskTxTechTitle => 'Szczegóły techniczne';

  @override
  String get deskTxStepMined => 'Wykopana w bloku';

  @override
  String get deskTxStepSpendable => 'Zakończona';

  @override
  String deskTxStepBlocksToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jeszcze $count potwierdzenia',
      many: 'jeszcze $count potwierdzeń',
      few: 'jeszcze $count potwierdzenia',
      one: 'jeszcze $count potwierdzenie',
    );
    return '$_temp0';
  }

  @override
  String get deskTxStepWaitingFile => 'Czeka na plik odpowiedzi';

  @override
  String get deskTxCancelIncomingTitle => 'Anulować tę płatność?';

  @override
  String get deskTxCancelOutgoingTitle => 'Anulować tę płatność?';

  @override
  String deskTxCancelOutgoingBody(String amount, String who) {
    return '$amount EPIC, odbiorca: $who. Nic jeszcze nie zapłacono: anulowanie jest bezpłatne i pewne.';
  }

  @override
  String get deskTxCancelKeep => 'Zostaw';

  @override
  String get deskTxCancelIncomingAction => 'Anuluj płatność';

  @override
  String get deskTxCancelOutgoingAction => 'Anuluj płatność';

  @override
  String get deskOnbWelcomeAdd => 'Dodaj portfel';

  @override
  String get deskOnbWelcomeTagline =>
      'Klucze i monety zostają na tym komputerze, chronione hasłem.';

  @override
  String get deskOnbWelcomeCreate => 'Utwórz nowy portfel';

  @override
  String get deskOnbWelcomeImport => 'Importuj portfele';

  @override
  String get deskOnbWelcomeImportSub =>
      'Ze starszego Epic Wallet lub z folderu';

  @override
  String get deskOnbWelcomeCreateSub => 'Z nową frazą odzyskiwania';

  @override
  String get deskOnbWelcomeRestoreSub => 'Także ze Stack Wallet lub Epic Pay';

  @override
  String get deskOnbWelcomeRestore => 'Przywróć z frazy';

  @override
  String get deskOnbWelcomeTestNote =>
      'Nowe portfele powstają w tej sieci testowej.';

  @override
  String get deskOnbWelcomeBack => 'Wróć do odblokowania';

  @override
  String get deskOnbWelcomeAdvanced => 'Sieć i folder';

  @override
  String get deskOnbWelcomeNetwork => 'Sieć';

  @override
  String get deskOnbWelcomeFolder => 'Folder danych aplikacji';

  @override
  String get deskOnbWelcomeHideDetails => 'Ukryj szczegóły';

  @override
  String get deskOnbWelcomeMoreAbout => 'Więcej o tym';

  @override
  String get deskOnbWelcomeFolderWhere =>
      'Tu aplikacja przechowuje portfele i ustawienia.';

  @override
  String get deskOnbWelcomeFolderDetail =>
      'Przy węźle lokalnym jest tu też przechowywany łańcuch. Nowy folder musi być pusty: aplikacja utworzy w nim swoje foldery i będzie go dalej używać.';

  @override
  String deskOnbWelcomeUsing(String folder) {
    return 'Używany folder: $folder. Aplikacja uruchomi się ponownie, aby go użyć.';
  }

  @override
  String get deskOnbWelcomeLocked =>
      'Można go zmienić tylko przed dodaniem pierwszego portfela.';

  @override
  String get deskOnbWelcomeChooseFolder => 'Wybierz folder';

  @override
  String get deskOnbWelcomeDefaultFolder => 'Folder domyślny';

  @override
  String get deskOnbWelcomeFolderNotEmpty =>
      'Ten folder nie jest pusty. Wybierz nowy, pusty folder.';

  @override
  String get deskOnbWelcomeFolderIsWallet =>
      'To folder portfela. Wybierz nowy, pusty folder.';

  @override
  String get deskOnbWelcomeChoose => 'Wybierz';

  @override
  String get deskOnbStepPassword => 'Hasło';

  @override
  String get deskOnbStepPhrase => 'Fraza odzyskiwania';

  @override
  String get deskOnbCreateStageCreate => 'Tworzenie frazy odzyskiwania';

  @override
  String get deskOnbCreateStageSave => 'Zapisywanie portfela';

  @override
  String get deskOnbCreateNotCreated => 'Nie utworzono portfela';

  @override
  String get deskOnbCreateCreating => 'Tworzenie portfela';

  @override
  String deskOnbCreateTestLead(String network) {
    return 'Portfel w sieci: $network.';
  }

  @override
  String get deskOnbCreateDiskFull =>
      'Nie zapisano portfela: dysk jest pełny. Zwolnij trochę miejsca i spróbuj ponownie.';

  @override
  String get deskOnbCreateWait => 'Nie zamykaj aplikacji.';

  @override
  String get deskOnbCreateLocking => 'Blokowanie otwartego portfela';

  @override
  String get deskOnbCreateSide => 'Nowy portfel';

  @override
  String get deskOnbCreateTitle => 'Utwórz portfel';

  @override
  String get deskOnbCreateLead =>
      'Hasło odblokowuje ten portfel na tym komputerze; tylko fraza odzyskiwania przywraca monety.';

  @override
  String get deskOnbCreateTestNote =>
      'Portfel w sieci testowej, nie na prawdziwe EPIC';

  @override
  String get deskOnbCreatePhraseLead =>
      'Zapisz te słowa na papierze w podanej kolejności. Tylko za ich pomocą można przywrócić ten portfel.';

  @override
  String get deskOnbCreateRevealFirst => 'Najpierw odkryj frazę';

  @override
  String get deskOnbCreateWarn =>
      'Każdy, kto zna te słowa, może zabrać monety.';

  @override
  String get deskOnbCreateReveal => 'Odkryj frazę';

  @override
  String get deskOnbCreateCheckScreen =>
      'Upewnij się, że nikt nie widzi ekranu.';

  @override
  String get deskOnbCreateHide => 'Ukryj';

  @override
  String get deskOnbCreateShowQr => 'Pokaż kod QR';

  @override
  String get deskOnbCreateQrWarn =>
      'Każdy, kto zeskanuje ten kod, może zabrać monety';

  @override
  String get deskOnbCreateQrWarnText =>
      'Skanuj go tylko do innego portfela, któremu ufasz.';

  @override
  String get deskOnbCreateQrLabel => 'Fraza odzyskiwania jako kod QR';

  @override
  String deskOnbCreateWritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zapisano wszystkie $count słowa',
      many: 'Zapisano wszystkie $count słów',
      few: 'Zapisano wszystkie $count słowa',
      one: 'Zapisano $count słowo',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbRestoreDone => 'Portfel przywrócony.';

  @override
  String get deskOnbRestoreNotRestored => 'Nie przywrócono portfela';

  @override
  String get deskOnbRestoreRestoring => 'Przywracanie portfela';

  @override
  String deskOnbRestorePermission(String folder) {
    return 'Nie zapisano plików portfela: brak uprawnień do $folder. Zezwól na zapis w tym folderze i spróbuj ponownie.';
  }

  @override
  String get deskOnbRestoreWait =>
      'Nie zamykaj aplikacji. Saldo pojawi się po pierwszym skanowaniu.';

  @override
  String get deskOnbRestoreSide => 'Przywróć portfel';

  @override
  String get deskOnbRestorePasswordLead =>
      'Odblokowuje ten portfel na tym komputerze.';

  @override
  String get deskOnbRestoreNothingToPaste =>
      'Nie ma czego wkleić: w schowku nie ma słów.';

  @override
  String deskOnbRestoreBadWord(int position) {
    return 'Słowo $position nie występuje na liście słów.';
  }

  @override
  String deskOnbRestoreAllOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wszystkie $count słowa są poprawne.',
      many: 'Wszystkie $count słów jest poprawnych.',
      few: 'Wszystkie $count słowa są poprawne.',
      one: '$count słowo jest poprawne.',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbRestoreChecksumFirm =>
      'Suma kontrolna tej frazy się nie zgadza. Porównaj każde słowo z kartką.';

  @override
  String deskOnbRestoreChecksumSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Na razie $count słowa; suma kontrolna się nie zgadza. Pisz dalej albo porównaj każde słowo z kartką.',
      many:
          'Na razie $count słów; suma kontrolna się nie zgadza. Pisz dalej albo porównaj każde słowo z kartką.',
      few:
          'Na razie $count słowa; suma kontrolna się nie zgadza. Pisz dalej albo porównaj każde słowo z kartką.',
      one:
          'Na razie $count słowo; suma kontrolna się nie zgadza. Pisz dalej albo porównaj każde słowo z kartką.',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbRestoreWordsLead =>
      'Wpisz słowa po kolei albo wklej całą frazę do dowolnego pola.';

  @override
  String get deskOnbRestoreClear => 'Wyczyść';

  @override
  String get deskOnbRestoreWords => 'Słowa';

  @override
  String deskOnbRestoreFilledOf(int filled, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total słowa',
      many: '$total słów',
      few: '$total słów',
      one: '$total słowa',
    );
    return '$filled z $_temp0';
  }

  @override
  String get deskOnbSameTitle => 'Ten portfel już tu jest';

  @override
  String get deskOnbSameBody =>
      'Fraza należy do portfela z listy. Nic nie dodano.';

  @override
  String get deskOnbSameWallet => 'Portfel';

  @override
  String get deskOnbSameNote =>
      'Otwórz go jego hasłem albo ustaw nowe hasło za pomocą tej frazy.';

  @override
  String get deskOnbSameOpen => 'Otwórz';

  @override
  String get deskOnbUnlockWhoWindows =>
      'Każdy, kto korzysta z tego komputera na twoim koncie, może otworzyć ten portfel.';

  @override
  String get deskOnbUnlockWho =>
      'Każdy, kto korzysta z tego komputera na twoim koncie, może otworzyć ten portfel.';

  @override
  String get deskOnbUnlockWrong =>
      'Nieprawidłowe hasło. Sprawdź Caps Lock i układ klawiatury.';

  @override
  String deskOnbUnlockPortInUse(String port) {
    return 'Port $port zajmuje inny program. Zamknij go i spróbuj ponownie.';
  }

  @override
  String get deskOnbUnlockStageCheck => 'Sprawdzanie plików portfela';

  @override
  String get deskOnbUnlockStageWallet => 'Uruchamianie usługi portfela';

  @override
  String get deskOnbUnlockStageUnlock => 'Odblokowywanie portfela';

  @override
  String get deskOnbUnlockEnter => 'Wpisz hasło';

  @override
  String get deskOnbUnlockRememberedUnavailable =>
      'Zapamiętane hasło jest niedostępne. Wpisz hasło.';

  @override
  String get deskOnbUnlockRememberedForgotten =>
      'Zapamiętane hasło zostało usunięte. Wpisz hasło.';

  @override
  String get deskOnbUnlockNotRemembered => 'Nie zapamiętano';

  @override
  String get deskOnbUnlockKeyStore =>
      'Magazyn kluczy tego komputera jest niedostępny.';

  @override
  String get deskOnbUnlockThisWallet => 'ten portfel';

  @override
  String get deskOnbUnlockFailed => 'Odblokowanie nie powiodło się';

  @override
  String deskOnbUnlockUnlocking(String name) {
    return 'Odblokowywanie: $name';
  }

  @override
  String get deskOnbUnlockNote =>
      'Potem węzeł, salda i odbieranie kończą się ładować w tle.';

  @override
  String get deskOnbUnlockTitle => 'Witaj ponownie';

  @override
  String get deskOnbUnlockRemember => 'Zapamiętaj na tym komputerze';

  @override
  String deskOnbUnlockRememberFor(String who) {
    return 'Na 30 dni. $who';
  }

  @override
  String get deskOnbUnlockMissingTitle => 'Brak folderu tego portfela';

  @override
  String deskOnbUnlockMissingText(String folder) {
    return 'Był w $folder. Usuń portfel z listy albo przywróć go z frazy odzyskiwania.';
  }

  @override
  String get deskOnbUnlockRemove => 'Usuń';

  @override
  String get deskOnbUnlockTryAgain => 'Spróbuj ponownie';

  @override
  String get deskOnbUnlockButton => 'Odblokuj';

  @override
  String get deskOnbNodeFreeUnknown => 'wolne miejsce nieznane';

  @override
  String deskOnbNodeFreeHere(String size) {
    return 'wolne: $size';
  }

  @override
  String deskOnbNodeDiskAbout(String size) {
    return 'Teraz około $size,';
  }

  @override
  String deskOnbNodeDisk(String size) {
    return 'Teraz $size,';
  }

  @override
  String get deskOnbNodeFirewall => 'Windows zapyta raz';

  @override
  String get deskOnbNodeFirewallText =>
      'o przepuszczenie go przez zaporę. Zezwól w sieciach prywatnych.';

  @override
  String deskOnbNodeGrowing(String free) {
    return 'powoli przybywa · $free';
  }

  @override
  String get deskOnbNodeFound => 'Znaleziono';

  @override
  String deskOnbNodeFoundAt(String version, String address) {
    return 'Epic $version pod adresem $address';
  }

  @override
  String deskOnbNodeHeight(String height) {
    return 'wysokość $height';
  }

  @override
  String get deskOnbNodeSynced => 'zsynchronizowany';

  @override
  String get deskOnbNodeNoAnswer => 'Żaden węzeł nie odpowiada';

  @override
  String deskOnbNodeNoAnswerAt(String address) {
    return 'pod adresem $address. Uruchom go albo sprawdź adres i port.';
  }

  @override
  String get deskOnbNodeExisting =>
      'Użyj węzła, który już działa na tym komputerze';

  @override
  String get deskOnbNodeExistingText =>
      'Łączy się z węzłem Epic GUI lub CLI, który już tu działa.';

  @override
  String get deskOnbNodeAddress => 'Adres węzła na tym komputerze';

  @override
  String get deskOnbNodeCheck => 'Sprawdź';

  @override
  String get deskOnbNodeBundled => 'Uruchom węzeł lokalny';

  @override
  String get deskOnbNodeBundledText =>
      'Po kliknięciu Zapisz pobiera łańcuch do folderu portfela.';

  @override
  String deskOnbNodeFallback(String host) {
    return 'Używaj węzła $host, dopóki węzeł lokalny się nie zsynchronizuje';
  }

  @override
  String get deskOnbNodeDialogTitle => 'Węzeł lokalny';

  @override
  String get deskOnbNodeDialogBody =>
      'Co oznacza uruchomienie węzła tutaj i którego węzła używać.';

  @override
  String get deskOnbNodeUseThis => 'Użyj tego węzła';

  @override
  String get deskOnbNodeStart => 'Uruchom węzeł lokalny';

  @override
  String deskOnbRestorePasteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wklejono $count słowa; fraza ma 12, 15, 18, 21 lub 24 słowa.',
      many: 'Wklejono $count słów; fraza ma 12, 15, 18, 21 lub 24 słowa.',
      few: 'Wklejono $count słowa; fraza ma 12, 15, 18, 21 lub 24 słowa.',
      one: 'Wklejono $count słowo; fraza ma 12, 15, 18, 21 lub 24 słowa.',
    );
    return '$_temp0';
  }

  @override
  String deskOnbWordN(int number) {
    return 'Słowo $number';
  }

  @override
  String get deskOnbImportEnterOld => 'Wpisz stare hasło';

  @override
  String deskOnbImportNewShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count znaku',
      many: '$count znaków',
      few: '$count znaki',
      one: '$count znak',
    );
    return 'Nowe hasło: co najmniej $_temp0';
  }

  @override
  String get deskOnbImportNewDiffer => 'Nowe hasła się różnią';

  @override
  String deskOnbImportWalletsN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portfela',
      many: '$count portfeli',
      few: '$count portfele',
      one: '$count portfel',
    );
    return '$_temp0';
  }

  @override
  String deskOnbImportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zaimportowano $count portfela.',
      many: 'Zaimportowano $count portfeli.',
      few: 'Zaimportowano $count portfele.',
      one: 'Zaimportowano portfel.',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbImportFindingTitle => 'Szukanie portfeli';

  @override
  String get deskOnbImportFindingLead =>
      'Przeszukiwanie folderów starszych wersji Epic Wallet i programu epic.';

  @override
  String deskOnbImportFoundTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Znaleziono $count portfela',
      many: 'Znaleziono $count portfeli',
      few: 'Znaleziono $count portfele',
      one: 'Znaleziono $count portfel',
    );
    return '$_temp0';
  }

  @override
  String get deskOnbImportNoneTitle => 'Nie znaleziono portfeli';

  @override
  String get deskOnbImportNoneLead =>
      'Wybierz folder portfela albo przywróć go z frazy odzyskiwania.';

  @override
  String get deskOnbImportChooseTitle => 'Wybierz portfele';

  @override
  String get deskOnbImportChooseLead =>
      'Zaznaczone portfele zostaną dodane do aplikacji. Historię odtworzy skanowanie.';

  @override
  String get deskOnbImportCheckTitle => 'Sprawdzanie portfeli';

  @override
  String get deskOnbImportCheckLead =>
      'Portfel używany przez inny program nie zostanie zaimportowany.';

  @override
  String get deskOnbImportTitle => 'Import';

  @override
  String get deskOnbImportLead =>
      'Każdy portfel raz poprosi o swoje stare hasło.';

  @override
  String get deskOnbImportDoneTitle => 'Portfele zaimportowane';

  @override
  String get deskOnbImportDoneLead =>
      'Przy pierwszym odblokowaniu każdy portfel przeskanuje łańcuch w poszukiwaniu swojej historii.';

  @override
  String deskOnbImportSelected(int selected, int total) {
    return 'Wybrano $selected z $total';
  }

  @override
  String get deskOnbImportChecking => 'Sprawdzanie…';

  @override
  String get deskOnbImportCloseOther =>
      'Zamknij inny program albo pomiń portfel';

  @override
  String deskOnbImportImportedOf(int done, int total) {
    return 'Zaimportowano $done z $total';
  }

  @override
  String get deskOnbImportOpen => 'Otwórz portfel';

  @override
  String get deskOnbImportStepFind => 'Szukanie';

  @override
  String get deskOnbImportStepChoose => 'Wybór';

  @override
  String get deskOnbImportStepCheck => 'Kontrola';

  @override
  String get deskOnbImportBack => 'Wstecz';

  @override
  String get deskOnbImportSkip => 'Pomiń';

  @override
  String get deskOnbImportOlder => 'Starszy Epic Wallet';

  @override
  String get deskOnbImportOlderSub => 'Portfele i foldery';

  @override
  String get deskOnbImportEpicProgram => 'Program epic';

  @override
  String get deskOnbImportSearching => 'Szukanie…';

  @override
  String get deskOnbImportRestore => 'Przywróć z frazy';

  @override
  String deskOnbImportLastUsed(String date) {
    return 'Ostatnio używany $date';
  }

  @override
  String deskOnbImportSecondCopy(String reason) {
    return '$reason. Zaznacz, aby dodać drugą kopię.';
  }

  @override
  String deskOnbImportCannot(String name) {
    return '$name: nie można zaimportować';
  }

  @override
  String get deskOnbImportInApp => 'W aplikacji';

  @override
  String get deskOnbImportSameWallet => 'Ten sam portfel';

  @override
  String get deskOnbImportNotInUse => 'Nieużywany';

  @override
  String get deskOnbImportNotChecked => 'Niesprawdzony';

  @override
  String get deskOnbImportSkipped => 'Pominięty';

  @override
  String get deskOnbImportInUse => 'W użyciu';

  @override
  String get deskOnbImportInUseText =>
      'Używany przez inny program. Zamknij starszy Epic Wallet lub program epic, a potem sprawdź ponownie.';

  @override
  String get deskOnbImportCheckAgain => 'Sprawdź ponownie';

  @override
  String get deskOnbImportImported => 'Zaimportowany';

  @override
  String get deskOnbImportImporting => 'Importowanie…';

  @override
  String get deskOnbImportWaiting => 'Czeka';

  @override
  String get deskOnbImportOldPassword => 'Stare hasło';

  @override
  String deskOnbImportOldHelp(String name) {
    return 'Hasło portfela $name w starszej aplikacji';
  }

  @override
  String deskOnbImportOldOf(String name) {
    return 'Stare hasło portfela $name';
  }

  @override
  String deskOnbImportOldShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'co najmniej $count znaku.',
      many: 'co najmniej $count znaków.',
      few: 'co najmniej $count znaki.',
      one: 'co najmniej $count znak.',
    );
    return 'Stare hasło jest za krótkie. Wybierz nowe, $_temp0';
  }

  @override
  String get deskOnbImportNewPassword => 'Nowe hasło';

  @override
  String get deskOnbImportRepeat => 'Powtórz';

  @override
  String get deskOnbImportRepeatNew => 'Powtórz nowe hasło';

  @override
  String get deskOnbImportUnchanged =>
      'Stare foldery są bez zmian. Starsza aplikacja nadal może je otworzyć.';

  @override
  String get deskOnbImportStopTitle => 'Przerwać import?';

  @override
  String get deskOnbImportStopBody =>
      'Zaimportowane do tej pory portfele zostaną usunięte. Stare foldery są bez zmian.';

  @override
  String get deskOnbImportGoBack => 'Wróć';

  @override
  String get deskOnbImportStop => 'Przerwij import';

  @override
  String get deskRailWaitingTor => 'Czeka na Tor';

  @override
  String get deskRailConnecting => 'Łączenie';

  @override
  String get deskRailOverTor => 'Przez Tor';

  @override
  String get deskRailWaitsForTor => 'Czeka na połączenie z Torem.';

  @override
  String deskRailOpenEpicbox(String name) {
    return 'Otwórz $name';
  }

  @override
  String get deskRailStarting => 'Uruchamianie';

  @override
  String get deskRailPortInUse => 'Port zajęty';

  @override
  String get deskRailStopped => 'Zatrzymany';

  @override
  String deskRailPortInternet(String port) {
    return 'Port $port · z internetu';
  }

  @override
  String deskRailPortLocal(String port) {
    return 'Port $port · tylko ten komputer';
  }

  @override
  String get deskRailOpenHttp => 'Otwórz odbieranie: Link · HTTP';

  @override
  String get deskRailTorNotInBuild => 'Brak w tej wersji';

  @override
  String get deskRailStartingDots => 'Uruchamianie…';

  @override
  String deskRailTorSlow(String problem) {
    return '$problem. Wysyłanie działa.';
  }

  @override
  String get deskRailTorNoAddress => 'Adres Tor nieopublikowany';

  @override
  String get deskRailNode => 'Węzeł';

  @override
  String get deskRailOpenNode => 'Otwórz ustawienia węzła';

  @override
  String get deskAppNodeSyncedTitle => 'Węzeł lokalny zsynchronizowany';

  @override
  String get deskAppNodeSyncedBody =>
      'Węzeł lokalny ma cały łańcuch i można go już używać. Aplikacja uruchomi się ponownie, aby się na niego przełączyć.';

  @override
  String get deskAppNotNow => 'Nie teraz';

  @override
  String get deskAppRestartNow => 'Uruchom ponownie';

  @override
  String get deskAppFirstScanTitle => 'Pierwsze skanowanie';

  @override
  String get deskAppFirstScanBody =>
      'Portfel skanuje łańcuch w poszukiwaniu swoich monet i w tym czasie można go używać.';

  @override
  String get deskAppScanOutput => 'Przebieg skanowania';

  @override
  String get deskAppWaitingOutput => 'Oczekiwanie na pierwsze wyniki…';

  @override
  String get deskShellNavOverview => 'Start';

  @override
  String get deskShellNavActivity => 'Aktywność';

  @override
  String get deskShellNavSend => 'Wyślij';

  @override
  String get deskShellNavReceive => 'Odbierz';

  @override
  String get deskShellNavOutputs => 'Wyjścia';

  @override
  String get deskShellNavContacts => 'Kontakty';

  @override
  String get deskShellNavSettings => 'Ustawienia';

  @override
  String get deskShellTitleImportTx => 'Import transakcji';

  @override
  String get deskShellTitleFinalizeTx => 'Finalizacja transakcji';

  @override
  String get deskShellLocksAfterSend => 'Zablokuje się po wysłaniu płatności';

  @override
  String get deskShellNotQuitTitle => 'Nie zamknięto';

  @override
  String get deskShellNotQuitBody =>
      'Trwa płatność. Zamknij aplikację ponownie, gdy się zakończy.';

  @override
  String get deskShellLockedTitle => 'Portfel zablokowany';

  @override
  String get deskShellLockedBody =>
      'Polecenie Zakończ zamyka aplikację, gdy rdzeń portfela jest połączony.';

  @override
  String deskShellLockWallet(String keys) {
    return 'Zablokuj portfel ($keys)';
  }

  @override
  String get deskShellMainNav => 'Główna nawigacja';

  @override
  String deskShellOpenWalletSettingsNamed(String name) {
    return 'Otwórz ustawienia portfela: $name';
  }

  @override
  String get deskShellSwitchWallet => 'Zmień portfel';

  @override
  String get deskTourOverviewTitle => 'Start';

  @override
  String get deskTourOverviewText =>
      'Saldo i to, co jeszcze się potwierdza, a pod nim ostatnie płatności. Wyślij i Odbierz są tutaj; wszystko inne jest na kartach u góry.';

  @override
  String get deskTourSendTitle => 'Wyślij';

  @override
  String get deskTourSendText =>
      'Zapłać na adres, z linku płatności lub kontaktowi albo utwórz plik płatności do podpisania przez kogoś. Przed wysłaniem jest podgląd.';

  @override
  String get deskTourReceiveTitle => 'Odbierz';

  @override
  String get deskTourReceiveText =>
      'Adres epic1 tego portfela do płatności przez Epicmail: udostępnij go, aby dostać zapłatę. Stary adres Epicbox i pliki płatności są w sekcji Inne sposoby odbierania.';

  @override
  String get deskTourInvoicesTitle => 'Faktury';

  @override
  String get deskTourInvoicesText =>
      'Zapłać fakturę, którą ktoś przysłał, albo wystaw ją komuś, kto jest ci winien. Karty przełączają między nimi.';

  @override
  String get deskTourActivityTitle => 'Aktywność';

  @override
  String get deskTourActivityText =>
      'Każda płatność z postępem i szczegółami. Liczba na tej karcie oznacza, że coś wymaga działania.';

  @override
  String get deskTourContactsTitle => 'Kontakty';

  @override
  String get deskTourContactsText =>
      'Zapisane adresy z nazwami. Wyślij wybiera z tej listy.';

  @override
  String get deskTourNodeTitle => 'Ustawienia › Węzeł';

  @override
  String get deskTourNodeText =>
      'Z którego węzła portfel czyta łańcuch. Pozostałe strony ustawień są wymienione po lewej.';

  @override
  String get deskTourHelpTitle => 'Pomoc';

  @override
  String get deskTourHelpText =>
      'Tematy pomocy, Zgłoś problem i Pokaż przewodnik ponownie.';

  @override
  String deskTourCounter(int current, int total) {
    return '$current z $total';
  }

  @override
  String get deskTourSemantics => 'Przewodnik po portfelu';

  @override
  String get deskTourSkip => 'Pomiń przewodnik';

  @override
  String get deskTourBack => 'Wstecz';

  @override
  String get deskTourNext => 'Dalej';

  @override
  String get deskKitUnknown => 'Nieznany';

  @override
  String get deskKitRingCancelled => 'Anulowana';

  @override
  String get deskKitRingConfirmed => 'Potwierdzona';

  @override
  String deskKitRingProgress(int confirmations, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      confirmations,
      locale: localeName,
      other: '$confirmations z $needed potwierdzeń',
      many: '$confirmations z $needed potwierdzeń',
      few: '$confirmations z $needed potwierdzeń',
      one: '$confirmations z $needed potwierdzeń',
    );
    return '$_temp0';
  }

  @override
  String get deskKitHiddenAmount => 'Ukryta kwota';

  @override
  String get deskKitChooseFile => 'Wybierz plik';

  @override
  String deskKitNeedAction(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wymaga działania',
      many: '$count wymaga działania',
      few: '$count wymagają działania',
      one: '$count wymaga działania',
    );
    return '$label, $_temp0';
  }

  @override
  String get deskKitCloseEsc => 'Zamknij (Esc)';

  @override
  String get deskKitOptional => 'Opcjonalne';

  @override
  String get deskKitBackAlt => 'Wstecz (Alt+Lewo)';

  @override
  String deskKitStepOf(int current, int total) {
    return 'Krok $current z $total';
  }

  @override
  String get deskKitReachCheck => 'Sprawdź';

  @override
  String get deskKitReachChecking => 'Sprawdzanie z internetu…';

  @override
  String get deskKitReachNoIpTitle => 'Nie znaleziono publicznego IP';

  @override
  String get deskKitReachNoIpText =>
      'Nie udało się go ustalić przez internet. Spróbuj później.';

  @override
  String deskKitReachNoIpTextLan(String address) {
    return 'Nie udało się go ustalić przez internet. Spróbuj później. W sieci lokalnej: $address.';
  }

  @override
  String get deskKitReachClosedTitle => 'Nieosiągalny z internetu';

  @override
  String deskKitReachClosedText(String port) {
    return 'Przekieruj port TCP $port na routerze do tego komputera, a potem sprawdź ponownie.';
  }

  @override
  String deskKitReachClosedTextLan(String port, String address) {
    return 'Przekieruj port TCP $port na routerze do tego komputera ($address), a potem sprawdź ponownie.';
  }

  @override
  String get deskKitReachUnknownTitle => 'Osiągalność nieznana';

  @override
  String get deskKitReachUnknownText =>
      'Usługa sprawdzania portu nie odpowiedziała. Spróbuj później.';

  @override
  String deskKitReachUnknownTextLan(String address) {
    return 'Usługa sprawdzania portu nie odpowiedziała. Spróbuj później. W sieci lokalnej: $address.';
  }

  @override
  String get deskKitReachOpenTitle => 'Osiągalny z internetu';

  @override
  String deskKitReachOpenText(String port) {
    return 'Port $port jest przekierowany.';
  }

  @override
  String deskKitReachOpenTextLan(String port, String address) {
    return 'Port $port jest przekierowany. W sieci lokalnej: $address.';
  }

  @override
  String deskKitAgeSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count s temu',
      many: '$count s temu',
      few: '$count s temu',
      one: '$count s temu',
    );
    return '$_temp0';
  }

  @override
  String deskKitAgeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min temu',
      many: '$count min temu',
      few: '$count min temu',
      one: '$count min temu',
    );
    return '$_temp0';
  }

  @override
  String deskKitAgeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h temu',
      many: '$count h temu',
      few: '$count h temu',
      one: '$count h temu',
    );
    return '$_temp0';
  }

  @override
  String deskKitAgeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count d temu',
      many: '$count d temu',
      few: '$count d temu',
      one: '$count d temu',
    );
    return '$_temp0';
  }

  @override
  String get deskKitNodeBefore410 => 'węzeł starszy niż 4.1.0';

  @override
  String get deskKitNodeNoAnswer => 'brak odpowiedzi';

  @override
  String get deskKitNodesDisagree => 'Węzły nie zgadzają się co do szczytu';

  @override
  String deskKitNodesAgree(String height) {
    return 'Węzły zgodne co do $height';
  }

  @override
  String deskKitNodesUp(int up, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      up,
      locale: localeName,
      other: '$up z $total węzłów działa',
      many: '$up z $total węzłów działa',
      few: '$up z $total węzłów działają',
      one: '$up z $total węzłów działa',
    );
    return '$_temp0';
  }

  @override
  String deskKitEpicboxUp(int up, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      up,
      locale: localeName,
      other: '$up z $total serwerów Epicbox działa',
      many: '$up z $total serwerów Epicbox działa',
      few: '$up z $total serwerów Epicbox działają',
      one: '$up z $total serwerów Epicbox działa',
    );
    return '$_temp0';
  }

  @override
  String deskKitLastBlock(String age) {
    return 'ostatni blok $age';
  }

  @override
  String deskKitLimitedNetwork(String site) {
    return 'Strona $site jest nieosiągalna; dane pochodzą tylko z węzła.';
  }

  @override
  String get deskKitFactHeight => 'Wysokość';

  @override
  String get deskKitFactVersion => 'Wersja';

  @override
  String get deskKitFactAccepts => 'Przyjmuje transakcje';

  @override
  String get deskKitFactYes => 'Tak';

  @override
  String get deskKitFactNotYet => 'Jeszcze nie';

  @override
  String get deskKitFactUnknown => 'Nieznane';

  @override
  String get deskKitFactLatency => 'Opóźnienie';

  @override
  String get deskKitFactUptime => 'Dostępność';

  @override
  String get deskKitFactPeers => 'Peery';

  @override
  String get deskKitFactOperator => 'Operator';

  @override
  String get deskKitAtTip => 'zsynchronizowany';

  @override
  String deskKitBehind(int count, String blocks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$blocks w tyle',
      many: '$blocks w tyle',
      few: '$blocks w tyle',
      one: '$blocks w tyle',
    );
    return '$_temp0';
  }

  @override
  String deskKitVersionOut(String version) {
    return 'dostępna $version';
  }

  @override
  String get deskKitVersionLatest => 'najnowsza';

  @override
  String get deskKitUptimeWindow => 'ostatnie 24 h';

  @override
  String deskKitAtTime(String time) {
    return 'o $time';
  }

  @override
  String get deskKitListedOfficial => 'na liście oficjalnych';

  @override
  String deskKitSourceChecked(String time, String site) {
    return '$site, sprawdzono o $time';
  }

  @override
  String deskKitLatencyMeasured(String where) {
    return 'opóźnienie mierzone $where';
  }

  @override
  String deskKitSiteLastReached(String time, String site) {
    return '$site, ostatni kontakt o $time';
  }

  @override
  String deskKitSince(String time) {
    return 'od $time';
  }

  @override
  String deskKitNodeSemantics(String status, String host) {
    return 'Węzeł $status: $host';
  }

  @override
  String get deskKitNodeDownHead => 'Węzeł nie odpowiada';

  @override
  String deskKitNodeDownText(String host) {
    return 'Przełączyć na węzeł $host, najsprawniejszy z pozostałych?';
  }

  @override
  String get deskKitSwitch => 'Przełącz';

  @override
  String get deskKitLimitedInfo => 'Niepełne dane';

  @override
  String deskKitFromStatusSite(String site) {
    return 'ze strony $site';
  }

  @override
  String get deskKitOverTor => 'przez Tor';

  @override
  String get deskKitFromThisComputer => 'z tego komputera';

  @override
  String deskKitNodeUse(String host) {
    return 'Użyj węzła $host';
  }

  @override
  String deskKitNodeUseOperator(String host, String operator) {
    return 'Użyj węzła $host, $operator';
  }

  @override
  String deskKitNodeUseDown(String host) {
    return 'Użyj węzła $host, nie odpowiada';
  }

  @override
  String deskKitNodeUseOperatorDown(String host, String operator) {
    return 'Użyj węzła $host, $operator, nie odpowiada';
  }

  @override
  String deskKitLocalNodeUse(String state) {
    return 'Użyj węzła lokalnego, $state';
  }

  @override
  String get deskKitMethodWaitingTor => 'Czeka na Tor';

  @override
  String deskKitMethodOverTor(String host) {
    return '$host, przez Tor';
  }

  @override
  String get deskKitMethodOff => 'Wyłączony';

  @override
  String get deskKitMethodEpicboxOffDetail =>
      'Płatności na ten adres czekają na serwerze Epicbox.';

  @override
  String get deskKitMethodSlow => 'Wolno';

  @override
  String deskKitMethodEpicboxDown(String host) {
    return '$host. Portfel próbuje dalej.';
  }

  @override
  String get deskKitMethodHttpOffDetail =>
      'Prosto z innego portfela, gdy ten jest otwarty.';

  @override
  String deskKitMethodHttpInternet(String port) {
    return 'z internetu, port $port';
  }

  @override
  String get deskKitMethodHttpLocal => 'tylko ten komputer (127.0.0.1)';

  @override
  String get deskKitMethodNotReceiving => 'Nie odbiera';

  @override
  String deskKitMethodPortInUse(String port) {
    return 'Port $port zajmuje inny program. Zamknij go albo zmień port poniżej.';
  }

  @override
  String get deskKitMethodNotInBuild => 'Brak w tej wersji';

  @override
  String get deskKitMethodTorOffDetail =>
      'Wolniej i bardziej prywatnie. W niektórych krajach blokowany lub niedozwolony.';

  @override
  String get deskKitMethodTorNotPublished => 'Nieopublikowany';

  @override
  String deskKitMethodTorSendsWork(String reason) {
    return '$reason. Wysyłanie działa.';
  }

  @override
  String get deskKitMethodTorNotReachableYet =>
      'Adres Tor nie jest jeszcze osiągalny';

  @override
  String get deskKitMethodTorStoppedDetail => 'Tor się zatrzymał.';

  @override
  String get deskKitMethodFiles => 'Bezpośrednio · Przesyłanie pliku';

  @override
  String get deskKitChipOverTor => 'Przez Tor';

  @override
  String get deskKitChipStarting => 'Tor startuje';

  @override
  String get deskKitChipNotConnected => 'Tor niepołączony';

  @override
  String get deskKitChipNotOverTor => 'Bez Tora';

  @override
  String get deskKitPasswordNote =>
      'Szacowane na tym urządzeniu na podstawie długości, popularnych słów, imion i wzorców, dla atakującego, który na szybkim sprzęcie sprawdza 100 000 haseł na sekundę. To wskazówka, nie gwarancja.';

  @override
  String get deskKitPasswordNoteLabel => 'Jak szacowany jest czas';

  @override
  String get deskKitNotCopied => 'Nie skopiowano';

  @override
  String get deskKitCopied => 'Skopiowano';

  @override
  String deskKitQrOf(String title) {
    return 'Kod QR: $title';
  }

  @override
  String deskKitQrOfTag(String title, String tag) {
    return 'Kod QR: $title, $tag';
  }

  @override
  String deskKitQrShowOf(String title) {
    return 'Pokaż kod: $title';
  }

  @override
  String get deskKitQrShow => 'Pokaż kod QR';

  @override
  String get deskKitQrHide => 'Ukryj kod';

  @override
  String get deskKitQrHideCode => 'Ukryj kod';

  @override
  String get deskSetAcctNotForgotten => 'Nie zapomniano';

  @override
  String get deskSetAcctForgotten => 'Zapomniano na tym komputerze';

  @override
  String get deskSetAcctForgottenText =>
      'Przy następnym uruchomieniu portfel zapyta o hasło.';

  @override
  String get deskSetAcctLabelNotSaved => 'Nie zapisano nazwy';

  @override
  String get deskSetAcctEnterLabel => 'Wpisz nazwę';

  @override
  String get deskSetAcctLabelSaved => 'Zapisano nazwę';

  @override
  String get deskSetAcctLabel => 'Nazwa';

  @override
  String get deskSetAcctLabelHint => 'Widoczna tylko w tej aplikacji.';

  @override
  String get deskSetAcctSaveLabel => 'Zapisz nazwę';

  @override
  String get deskSetAcctWalletFolder => 'Folder portfela';

  @override
  String get deskSetAcctAppFiles => 'Pliki aplikacji';

  @override
  String get deskSetAcctAppFilesHint => 'Ustawienia i log.';

  @override
  String get deskSetAcctNetwork => 'Sieć';

  @override
  String get deskSetAcctNetworkHint => 'Ustalona przy tworzeniu portfela.';

  @override
  String get deskSetAcctRunSetup => 'Uruchom konfigurację…';

  @override
  String get deskSetAcctRemembered => 'Zapamiętany na tym komputerze';

  @override
  String deskSetAcctRememberedHint(String who) {
    return 'Otwiera się przy starcie bez hasła przez 30 dni od ustawienia. Wysyłki nadal wymagają hasła. $who';
  }

  @override
  String get deskSetAcctForget => 'Zapomnij ten komputer';

  @override
  String get deskSetAcctPasswordHint => 'Odblokowuje ten portfel.';

  @override
  String get deskSetAcctChangePassword => 'Zmień hasło…';

  @override
  String get deskSetAcctDeleteHint => 'Usuwa jego klucze i bazę danych.';

  @override
  String get deskSetAcctFolderNotFound => 'Nie znaleziono folderu';

  @override
  String deskSetAcctCopyPath(String title) {
    return 'Kopiuj ścieżkę: $title';
  }

  @override
  String deskSetBackupWhenToday(String time) {
    return 'dzisiaj, $time';
  }

  @override
  String deskSetBackupWhenYesterday(String time) {
    return 'wczoraj, $time';
  }

  @override
  String deskSetBackupWhenDate(String day, String time) {
    return '$day, $time';
  }

  @override
  String get deskSetBackupNeverExported => 'Nigdy nie eksportowano.';

  @override
  String deskSetBackupLastExportNothingNew(String when) {
    return 'Ostatni eksport $when · od tego czasu nic nowego.';
  }

  @override
  String deskSetBackupLastExportSince(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count płatności',
      many: '$count płatności',
      few: '$count płatności',
      one: '$count płatność',
    );
    return 'Ostatni eksport $when · od tego czasu $_temp0.';
  }

  @override
  String deskSetBackupWriteFailedHere(String reason) {
    return 'Nie udało się zapisać w folderze: $reason. Wybierz inny folder.';
  }

  @override
  String deskSetBackupWriteFailedIn(String folder, String reason) {
    return 'Nie udało się zapisać w $folder: $reason. Wybierz inny folder.';
  }

  @override
  String get deskSetBackupWriteFailed =>
      'Nie udało się zapisać pliku. Wybierz inny folder.';

  @override
  String get deskSetBackupExportTitle => 'Eksportuj dane portfela';

  @override
  String get deskSetBackupExportHint =>
      'Historia płatności, kontakty, faktury i ustawienia, w pliku, który otworzy tylko portfel z tą frazą odzyskiwania. Sama fraza przywraca saldo, nie te dane.';

  @override
  String get deskSetBackupExporting => 'Eksportowanie…';

  @override
  String get deskSetBackupExportButton => 'Eksportuj…';

  @override
  String get deskSetBackupImportTitle => 'Importuj dane portfela';

  @override
  String get deskSetBackupImportHint =>
      'Przywraca z pliku danych portfela historię płatności, kontakty, faktury i ustawienia tego portfela. Nic nie jest usuwane; ten sam plik dwa razy niczego nie zmienia.';

  @override
  String get deskSetBackupImportButton => 'Importuj…';

  @override
  String get deskSetBackupCsvHint =>
      'Zwykła tabela do arkuszy kalkulacyjnych. Bez szyfrowania, nie do importu.';

  @override
  String get deskSetBackupSaveDialogTitle => 'Zapisz dane portfela';

  @override
  String get deskSetBackupNotSaved => 'Nie zapisano';

  @override
  String get deskSetBackupInFile => 'W pliku';

  @override
  String deskSetBackupInFileCounts(int payments, int contacts) {
    String _temp0 = intl.Intl.pluralLogic(
      payments,
      locale: localeName,
      other: '$payments płatności',
      many: '$payments płatności',
      few: '$payments płatności',
      one: '$payments płatność',
    );
    String _temp1 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts kontaktu',
      many: '$contacts kontaktów',
      few: '$contacts kontakty',
      one: '$contacts kontakt',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get deskSetBackupInFileSub =>
      'Kto komu zapłacił, opłaty, notatki i etykiety; faktury; ustawienia';

  @override
  String get deskSetBackupNotIn => 'Poza plikiem';

  @override
  String get deskSetBackupNotInValue => 'Fraza odzyskiwania, klucze, hasło';

  @override
  String get deskSetBackupOpensWith => 'Otwiera go';

  @override
  String get deskSetBackupOpensWithValue =>
      'Ten portfel lub portfel przywrócony z jego frazy odzyskiwania';

  @override
  String get deskSetBackupFile => 'Plik';

  @override
  String get deskSetBackupFileNote => 'Plik obejmuje wszystko do tej chwili.';

  @override
  String get deskSetBackupExportDesc =>
      'Plik z historią płatności, kontaktami, fakturami i ustawieniami tego portfela.';

  @override
  String get deskSetBackupSaved => 'Zapisano';

  @override
  String get deskSetBackupKeepCopy =>
      'Zachowaj kopię poza tym komputerem: na pendrivie, innym dysku lub w chmurze.';

  @override
  String get deskSetBackupOpenFolder => 'Otwórz folder';

  @override
  String get deskSetBackupSaving => 'Zapisywanie…';

  @override
  String get deskSetBackupTryAgain => 'Spróbuj ponownie';

  @override
  String get deskSetBackupSaveAs => 'Zapisz jako…';

  @override
  String get deskSetBackupOpenDialogTitle => 'Otwórz plik danych portfela';

  @override
  String get deskSetBackupNothingNew => 'Nic nowego';

  @override
  String deskSetBackupNothingNewBody(String file) {
    return 'Każdy wpis z $file już tu był.';
  }

  @override
  String get deskSetBackupImported => 'Zaimportowano';

  @override
  String deskSetBackupReading(String file) {
    return 'Odczytywanie $file…';
  }

  @override
  String get deskSetBackupNotImported => 'Nie zaimportowano';

  @override
  String get deskSetBackupBringsBack => 'Przywraca';

  @override
  String get deskSetBackupBringsBackValue =>
      'Szczegóły i notatki płatności, starsze płatności, których brakuje na liście, kontakty, faktury i ustawienia';

  @override
  String get deskSetBackupNeeds => 'Wymaga';

  @override
  String get deskSetBackupNeedsValue =>
      'Plik z tego portfela (ta sama fraza odzyskiwania). Najpierw przywróć portfel z jego frazy.';

  @override
  String get deskSetBackupChooseFile => 'Wybierz plik…';

  @override
  String get deskSetBackupImportDesc =>
      'Przywraca historię płatności, kontakty, faktury i ustawienia tego portfela; istniejące wpisy zostają.';

  @override
  String get deskSetBackupSaveCsvDialogTitle => 'Zapisz płatności jako CSV';

  @override
  String get deskSetBackupCsvDialogTitle => 'Eksportuj CSV';

  @override
  String get deskSetBackupCsvDialogDesc =>
      'Zwykła tabela płatności tego portfela do arkuszy kalkulacyjnych.';

  @override
  String deskSetBackupCsvSavedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count płatności',
      many: '$count płatności',
      few: '$count płatności',
      one: '$count płatność',
    );
    return '$_temp0, od najnowszych. Kwoty w EPIC z 8 miejscami po przecinku; daty w UTC.';
  }

  @override
  String get deskSetBackupDateError => 'Wpisz datę w formacie 2026-01-31';

  @override
  String get deskSetBackupDateHint => 'RRRR-MM-DD';

  @override
  String get deskSetBackupRange => 'Zakres';

  @override
  String get deskSetBackupRangeAll => 'Cały czas';

  @override
  String get deskSetBackupRangeThisYear => 'Ten rok';

  @override
  String get deskSetBackupRangeLastYear => 'Zeszły rok';

  @override
  String get deskSetBackupRangeCustom => 'Własny';

  @override
  String get deskSetBackupFrom => 'Od';

  @override
  String get deskSetBackupTo => 'Do';

  @override
  String deskSetBackupCsvInfo(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count płatności',
      many: '$count płatności',
      few: '$count płatności',
      one: '$count płatność',
    );
    return '$_temp0 · $file';
  }

  @override
  String deskSetBackupCsvInfoNoCount(String file) {
    return '$file';
  }

  @override
  String get deskSetBackupNotEncrypted => 'Bez szyfrowania.';

  @override
  String get deskSetBackupNotEncryptedBody =>
      'Każdy, kto ma plik, odczyta kwoty, daty, adresy i notatki.';

  @override
  String deskSetBackupReminderNever(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count płatności nie ma w wyeksportowanych danych portfela.',
      many: '$count płatności nie ma w wyeksportowanych danych portfela.',
      few: '$count płatności nie ma w wyeksportowanych danych portfela.',
      one: '$count płatności nie ma w wyeksportowanych danych portfela.',
    );
    return '$_temp0';
  }

  @override
  String deskSetBackupReminderChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count płatności jest nowych lub zmienionych od ostatniego eksportu danych portfela.',
      many:
          '$count płatności jest nowych lub zmienionych od ostatniego eksportu danych portfela.',
      few:
          '$count płatności są nowe lub zmienione od ostatniego eksportu danych portfela.',
      one:
          '$count płatność jest nowa lub zmieniona od ostatniego eksportu danych portfela.',
    );
    return '$_temp0';
  }

  @override
  String get deskSetBackupReminderBody =>
      'Przywrócenie z frazy odzyskiwania odtwarza saldo, ale nie to, kto komu zapłacił.';

  @override
  String get deskSetBackupNotNow => 'Nie teraz';

  @override
  String get deskSetDlgPwChanged => 'Zmieniono hasło.';

  @override
  String get deskSetDlgPwTitle => 'Zmień hasło';

  @override
  String get deskSetDlgPwDescPlain =>
      'Od teraz ten portfel odblokowuje się nowym hasłem, a ten komputer już hasła nie pamięta.';

  @override
  String get deskSetDlgPwCurrent => 'Obecne hasło';

  @override
  String get deskSetDlgPwWrong => 'Nieprawidłowe hasło';

  @override
  String get deskSetDlgPwNew => 'Nowe hasło';

  @override
  String get deskSetDlgPwRepeat => 'Powtórz nowe hasło';

  @override
  String deskSetDlgRemoveToastList(String name) {
    return 'Usunięto z listy: $name';
  }

  @override
  String deskSetDlgRemoveToastDeleted(String name) {
    return 'Usunięto: $name';
  }

  @override
  String get deskSetDlgRemoveFilesKept => 'Pliki zachowane.';

  @override
  String deskSetDlgRemoveTitle(String name) {
    return 'Usunąć portfel $name?';
  }

  @override
  String get deskSetDlgRemoveWhat => 'Co usunąć';

  @override
  String get deskSetDlgRemoveFromList => 'Usuń z listy';

  @override
  String deskSetDlgRemoveFromListHint(String folder) {
    return 'Pliki zostają w $folder; Dodaj portfel przywróci go na listę.';
  }

  @override
  String get deskSetDlgDeleteWallet => 'Usuń portfel';

  @override
  String deskSetDlgRemoveDeleteHint(String folder) {
    return 'Usuwa jego klucze i bazę danych z $folder. Przywróci go tylko fraza odzyskiwania; bez niej monety przepadną.';
  }

  @override
  String get deskSetDlgRemoveUnlock => 'Odblokuj ten portfel';

  @override
  String get deskSetDlgRemoveIrreversible => 'Tego nie można cofnąć';

  @override
  String get deskSetDlgRemoveIrreversibleBody =>
      'Portfel przywróci tylko fraza odzyskiwania; bez niej monety przepadną na zawsze.';

  @override
  String get deskSetDlgRemoveName => 'Nazwa portfela';

  @override
  String deskSetDlgRemoveTypeName(String name) {
    return 'Wpisz $name, aby potwierdzić.';
  }

  @override
  String get deskSetDlgRemoveNameMismatch => 'Nazwa się nie zgadza';

  @override
  String get deskSetDlgPassword => 'Hasło';

  @override
  String get deskSetDlgPhraseWritten => 'Fraza odzyskiwania jest zapisana';

  @override
  String get deskSetDlgRemoving => 'Usuwanie…';

  @override
  String get deskSetDlgWalletLocked => 'Portfel jest zablokowany';

  @override
  String get deskSetDlgDeleteTitle => 'Usunąć ten portfel?';

  @override
  String get deskSetDlgDeleteDesc =>
      'Usuwa portfel i jego seed z tego komputera. Przywróci go tylko fraza odzyskiwania; bez niej monety przepadną.';

  @override
  String get deskSetFrameTitle => 'Ustawienia';

  @override
  String get deskSetFrameSections => 'Sekcje ustawień';

  @override
  String get deskSetFrameNode => 'Węzeł';

  @override
  String get deskSetFramePrivacy => 'Prywatność';

  @override
  String get deskSetFrameAppearance => 'Wygląd';

  @override
  String get deskSetFrameThisWallet => 'Ten portfel';

  @override
  String get deskSetFrameAllWallets => 'Wszystkie portfele';

  @override
  String get deskSetFramePhrase => 'Fraza odzyskiwania';

  @override
  String get deskSetFrameRescan => 'Sprawdź saldo';

  @override
  String get deskSetFrameAbout => 'O aplikacji';

  @override
  String get deskSetFrameHelp => 'Pomoc';

  @override
  String get deskSetFrameChecking => 'Sprawdzanie…';

  @override
  String get deskSetFrameNodeSynced => 'Zsynchronizowany';

  @override
  String get deskSetFrameNodeSyncing => 'Synchronizacja';

  @override
  String get deskSetFrameNever => 'nigdy';

  @override
  String get deskSetFrameJustNow => 'przed chwilą';

  @override
  String deskSetFrameMinAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min temu',
      many: '$count min temu',
      few: '$count min temu',
      one: '$count min temu',
    );
    return '$_temp0';
  }

  @override
  String deskSetFrameHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h temu',
      many: '$count h temu',
      few: '$count h temu',
      one: '$count h temu',
    );
    return '$_temp0';
  }

  @override
  String deskSetFrameDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count d temu',
      many: '$count d temu',
      few: '$count d temu',
      one: '$count d temu',
    );
    return '$_temp0';
  }

  @override
  String get deskSetComboOpens => 'Otwiera listę';

  @override
  String get deskSetComboNoAnswer => 'Jeszcze bez odpowiedzi';

  @override
  String deskSetComboUse(String host) {
    return 'Użyj $host';
  }

  @override
  String get deskSetLnodeDidNotStart => 'Węzeł się nie uruchomił';

  @override
  String get deskSetLnodeDidNotStop => 'Węzeł się nie zatrzymał';

  @override
  String get deskSetLnodeDidNotRestart => 'Węzeł nie uruchomił się ponownie';

  @override
  String get deskSetLnodeMoved => 'Przeniesiono dane łańcucha';

  @override
  String get deskSetLnodeFolderChanged => 'Zmieniono folder danych';

  @override
  String get deskSetLnodeFolderFailed => 'Folder się nie zmienił';

  @override
  String get deskSetLnodeStart => 'Uruchom';

  @override
  String get deskSetLnodeStop => 'Zatrzymaj';

  @override
  String get deskSetLnodeRestart => 'Uruchom ponownie';

  @override
  String get deskSetLnodeTabStatus => 'Stan';

  @override
  String get deskSetLnodeTabPeers => 'Peery';

  @override
  String get deskSetLnodeWhileSyncing => 'Podczas synchronizacji';

  @override
  String deskSetLnodeWhileSyncingText(String host) {
    return 'Używaj węzła $host, dopóki węzeł lokalny się nie zsynchronizuje';
  }

  @override
  String get deskSetLnodeChange => 'Zmień…';

  @override
  String deskSetLnodeUseWhileSyncing(String host) {
    return 'Używaj węzła $host podczas synchronizacji';
  }

  @override
  String get deskSetLnodeDataFolder => 'Folder danych';

  @override
  String deskSetLnodeUsed(String size) {
    return 'Zajęte: $size';
  }

  @override
  String get deskSetLnodeFreeUnknown => 'wolne miejsce nieznane';

  @override
  String deskSetLnodeFree(String size) {
    return 'Wolne: $size';
  }

  @override
  String get deskSetLnodeOpen => 'Otwórz';

  @override
  String get deskSetLnodeFolderNotOpened => 'Nie otwarto folderu';

  @override
  String get deskSetLnodeChainData => 'Dane łańcucha';

  @override
  String get deskSetLnodeChainPointed =>
      'Ten węzeł czyta folder innego programu; usuń dane tam.';

  @override
  String get deskSetLnodeChainText =>
      'Użyj danych łańcucha, które zostawił na tym komputerze inny węzeł Epic, albo usuń dane tego węzła i pobierz łańcuch od nowa.';

  @override
  String get deskSetLnodeReuse => 'Użyj istniejących…';

  @override
  String get deskSetLnodeDelete => 'Usuń…';

  @override
  String get deskSetLnodeAutostart => 'Uruchamiaj z aplikacją';

  @override
  String get deskSetLnodeAutostartHint =>
      'Uruchamia węzeł przy starcie i synchronizuje go, dopóki aplikacja jest otwarta.';

  @override
  String get deskSetLnodeViewLog => 'Pokaż log węzła';

  @override
  String get deskSetLnodeChangeFolder => 'Zmień folder…';

  @override
  String deskSetLnodeUseMeanwhile(String host) {
    return 'W międzyczasie używaj węzła $host';
  }

  @override
  String get deskSetLnodeWaitingPeers => 'czeka na peery';

  @override
  String get deskSetLnodeSyncingLower => 'synchronizacja';

  @override
  String deskSetLnodeStageUsing(String stage, String host) {
    return '$stage · w międzyczasie w użyciu $host';
  }

  @override
  String get deskSetLnodeNothingUntilSynced =>
      'Do czasu synchronizacji węzła lokalnego nie można niczego wysłać ani odebrać.';

  @override
  String get deskSetLnodeAtTip => 'na bieżąco';

  @override
  String get deskSetLnodeStalledDetail =>
      'brak postępu od 5 min; raz już uruchomiono ponownie';

  @override
  String get deskSetLnodeNoProgress => 'Węzeł nie robi postępów.';

  @override
  String get deskSetLnodeNoProgressText =>
      'Uruchom węzeł ponownie albo sprawdź log węzła.';

  @override
  String deskSetLnodePortInUse(String port) {
    return 'Port $port zajmuje inny program.';
  }

  @override
  String get deskSetLnodePortInUseText =>
      'Zamknij drugi program albo wybierz ten węzeł w sekcji Serwer węzła.';

  @override
  String get deskSetLnodeDiskLow => 'Na tym woluminie zostało mniej niż 2 GB.';

  @override
  String get deskSetLnodeDiskLowText =>
      'Zwolnij miejsce albo zmień folder danych.';

  @override
  String get deskSetLnodeMissing => 'W tej instalacji brakuje programu węzła.';

  @override
  String get deskSetLnodeMissingText => 'Zainstaluj portfel ponownie.';

  @override
  String get deskSetLnodeStopped => 'Węzeł zatrzymał się sam.';

  @override
  String get deskSetLnodeStoppedText =>
      'Ostatnie wiersze logu mogą wyjaśnić dlaczego.';

  @override
  String deskSetLnodeUsesMeanwhile(String host) {
    return 'w międzyczasie portfel używa węzła $host';
  }

  @override
  String get deskSetLnodeNothingUntilRuns =>
      'niczego nie można wysłać, dopóki nie działa';

  @override
  String get deskSetLnodeTilePeers => 'Peery';

  @override
  String get deskSetLnodeTileSync => 'Synchronizacja';

  @override
  String get deskSetLnodeTileDownload => 'Pobieranie';

  @override
  String deskSetLnodeSoFar(String size) {
    return '$size do tej pory';
  }

  @override
  String get deskSetLnodeTileDisk => 'Dane łańcucha na dysku';

  @override
  String deskSetLnodeThisSession(String size) {
    return '+$size w tej sesji';
  }

  @override
  String deskSetLnodeVersion(String version) {
    return 'Wersja $version';
  }

  @override
  String deskSetLnodeRunning(String duration) {
    return 'działa $duration';
  }

  @override
  String deskSetLnodeStoppedAt(String time) {
    return 'zatrzymany o $time';
  }

  @override
  String deskSetLnodePeersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peera',
      many: '$count peerów',
      few: '$count peery',
      one: '$count peer',
    );
    return '$_temp0';
  }

  @override
  String deskSetLnodeMoving(String done, String total) {
    return 'Przenoszenie danych łańcucha · $done z $total';
  }

  @override
  String get deskSetLnodeConnectingPeers => 'Łączenie z peerami';

  @override
  String deskSetLnodeStartedSecAgo(int seconds) {
    return 'uruchomiony $seconds s temu';
  }

  @override
  String deskSetLnodeStartedAgo(String duration) {
    return 'uruchomiony $duration temu';
  }

  @override
  String get deskSetLnodeSettingsChanged => 'Zmieniono ustawienia.';

  @override
  String get deskSetLnodeSettingsChangedText =>
      'Zmiany zadziałają po następnym uruchomieniu.';

  @override
  String get deskSetLnodeSampled =>
      'Odczyt co 30 s, gdy ta strona jest otwarta.';

  @override
  String get deskSetLnodeTomlEdited =>
      'Plik epic-server.toml zmieniono ręcznie; ustawienia peerów i folderu z tego miejsca nie działają.';

  @override
  String get deskSetLnodeSyncProgress => 'Postęp synchronizacji';

  @override
  String get deskSetLnodeStepHeaders => 'Nagłówki';

  @override
  String get deskSetLnodeStepChainState => 'Stan łańcucha';

  @override
  String get deskSetLnodeStepBlocks => 'Bloki';

  @override
  String get deskSetLnodeStepsNone =>
      'Kroki synchronizacji: żadnego nie rozpoczęto';

  @override
  String deskSetLnodeStepOf(int n, String name) {
    return 'Krok synchronizacji $n z 4: $name';
  }

  @override
  String deskSetLndAskTitle(String host) {
    return 'Używać węzła $host, dopóki węzeł lokalny się nie zsynchronizuje?';
  }

  @override
  String deskSetLndAskDesc(String host) {
    return 'Węzeł publiczny $host może zastąpić węzeł lokalny do czasu jego synchronizacji.';
  }

  @override
  String get deskSetLndAskNote =>
      'Pytanie pada raz. Węzeł i wybór można zmienić w sekcji Ustawienia › Węzeł › Podczas synchronizacji.';

  @override
  String get deskSetLndAskWait => 'Czekaj na węzeł lokalny';

  @override
  String deskSetLndAskUse(String host) {
    return 'Używaj węzła $host';
  }

  @override
  String get deskSetLndPickTitle => 'Węzeł podczas synchronizacji';

  @override
  String get deskSetLndPickDesc =>
      'Węzeł publiczny, którego portfel używa, dopóki węzeł lokalny się nie zsynchronizuje.';

  @override
  String get deskSetLndDeleted => 'Usunięto dane łańcucha';

  @override
  String deskSetLndFreed(String size) {
    return 'Zwolniono $size';
  }

  @override
  String get deskSetLndNotDeleted => 'Nie usunięto danych łańcucha';

  @override
  String get deskSetLndDeleteTitle => 'Usuń dane łańcucha';

  @override
  String deskSetLndDeleteDesc(String size, String path) {
    return 'Usuwa $size z $path; łańcuch pobierze się od nowa przy następnym uruchomieniu. Klucze i historia zostają.';
  }

  @override
  String deskSetLndDeleteDescNoSize(String path) {
    return 'Usuwa dane łańcucha z $path. Węzeł się zatrzyma, a przy następnym uruchomieniu cały łańcuch pobierze się od nowa (godziny). Klucze i historia portfela pozostają nietknięte.';
  }

  @override
  String deskSetLndTypeToConfirm(String word) {
    return 'Wpisz „$word”, aby potwierdzić';
  }

  @override
  String deskSetLndTypeToConfirmLabel(String word) {
    return 'Wpisz $word, aby potwierdzić';
  }

  @override
  String get deskSetLndSourceCli => 'epic (węzeł wiersza poleceń)';

  @override
  String get deskSetLndSourceGui => 'Epic GUI';

  @override
  String get deskSetLndSourceBundled => 'wcześniejszy Epic Wallet';

  @override
  String get deskSetLndSourceCustom => 'inny folder';

  @override
  String get deskSetLndInUse => 'Dane łańcucha w użyciu';

  @override
  String get deskSetLndNotInUse => 'Folder nie jest używany';

  @override
  String get deskSetLndReuseTitle => 'Znaleziono dane łańcucha';

  @override
  String get deskSetLndReuseDesc =>
      'Inny węzeł Epic zostawił tu dane łańcucha. Węzeł lokalny może czytać ten folder zamiast pobierać łańcuch.';

  @override
  String get deskSetLndLooking => 'Szukanie…';

  @override
  String deskSetLndLastWritten(String date) {
    return 'ostatni zapis $date';
  }

  @override
  String get deskSetLndLocked => 'Używany przez inny program';

  @override
  String get deskSetLndNothingCopied =>
      'Nic nie jest kopiowane: węzeł czyta ten folder, a opcja Usuń dane łańcucha jest dla niego wyłączona.';

  @override
  String get deskSetLndFresh => 'Pobierz od nowa';

  @override
  String deskSetLndFreshLine(String size) {
    return 'Do własnego folderu portfela. Około $size.';
  }

  @override
  String get deskSetLndLogTitle => 'Log węzła';

  @override
  String get deskSetLndReading => 'Odczytywanie…';

  @override
  String get deskSetLndLogNote =>
      'Ostatnie 200 wierszy epic-server.log z folderu danych. Najnowsze na dole.';

  @override
  String get deskSetLndBadFolder => 'Ten folder się nie nadaje';

  @override
  String get deskSetLndChooseAnother => 'Wybierz inny';

  @override
  String deskSetLndMoveTitle(String size, String folder) {
    return 'Przenieść $size do $folder?';
  }

  @override
  String get deskSetLndMoveDesc =>
      'Węzeł zatrzyma się na czas przenoszenia danych, a potem uruchomi się z nowego folderu.';

  @override
  String get deskSetLndStartFresh => 'Zacznij tam od nowa';

  @override
  String get deskSetLndMove => 'Przenieś';

  @override
  String get deskSetLndProbNotEmpty => 'Folder nie jest pusty.';

  @override
  String get deskSetLndProbInsideSource => 'Jest wewnątrz obecnego folderu.';

  @override
  String get deskSetLndProbSourceInside => 'Obecny folder jest wewnątrz niego.';

  @override
  String deskSetLndProbSpace(String needed, String free) {
    return 'Za mało miejsca: potrzeba $needed, wolne $free.';
  }

  @override
  String deskSetLndProbSpaceUnknown(String needed) {
    return 'Za mało miejsca: potrzeba $needed, wolne miejsce nieznane.';
  }

  @override
  String get deskSetLndProbLocked => 'Używa go inny program.';

  @override
  String get deskSetLndProbMissing => 'Brak obecnych danych łańcucha.';

  @override
  String get deskSetLndProbNotWritable => 'Nie można w nim zapisywać.';

  @override
  String get deskSetLndProbIncomplete =>
      'Obecne dane łańcucha są niekompletne.';

  @override
  String get deskSetLndProbForeign => 'Są tam dane łańcucha innego programu.';

  @override
  String get deskSetPeersBannedToast => 'Zablokowano peera';

  @override
  String get deskSetPeersUnbannedToast => 'Odblokowano peera';

  @override
  String deskSetPeersNotAddress(String port) {
    return 'To nie jest adres IP z portem, np. 203.0.113.5:$port.';
  }

  @override
  String get deskSetPeersAlreadyPreferred => 'Już jest preferowany.';

  @override
  String deskSetPeersMaxRange(int min, int max) {
    return 'Od $min do $max.';
  }

  @override
  String get deskSetPeersReading => 'Odczytywanie peerów…';

  @override
  String deskSetPeersSummary(int connected, int inbound, int outbound) {
    return 'Połączone: $connected · przychodzące: $inbound · wychodzące: $outbound';
  }

  @override
  String deskSetPeersSummaryBanned(
    int connected,
    int inbound,
    int outbound,
    int banned,
  ) {
    return 'Połączone: $connected · przychodzące: $inbound · wychodzące: $outbound · zablokowane: $banned';
  }

  @override
  String get deskSetPeersIn => 'przych.';

  @override
  String get deskSetPeersOut => 'wych.';

  @override
  String get deskSetPeersBan => 'Zablokuj';

  @override
  String get deskSetPeersColAddress => 'Adres';

  @override
  String get deskSetPeersColDirection => 'Kierunek';

  @override
  String get deskSetPeersColVersion => 'Wersja';

  @override
  String get deskSetPeersColHeight => 'Wysokość';

  @override
  String get deskSetPeersColFirstSeen => 'Od';

  @override
  String get deskSetPeersNone => 'Brak połączonych peerów.';

  @override
  String deskSetPeersMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jeszcze $count',
      many: 'Jeszcze $count',
      few: 'Jeszcze $count',
      one: 'Jeszcze $count',
    );
    return '$_temp0';
  }

  @override
  String deskSetPeersRefreshed(int seconds) {
    return 'Odświeżane co $seconds s';
  }

  @override
  String get deskSetPeersBanned => 'Zablokowane';

  @override
  String deskSetPeersBannedAt(String time) {
    return 'zablokowany o $time';
  }

  @override
  String get deskSetPeersUnban => 'Odblokuj';

  @override
  String get deskSetPeersPreferred => 'Preferowane peery';

  @override
  String get deskSetPeersPreferredLabel => 'Preferowany peer, adres IP i port';

  @override
  String get deskSetPeersAdd => 'Dodaj';

  @override
  String get deskSetPeersMaxIn => 'Maks. przychodzących';

  @override
  String get deskSetPeersMaxInLabel =>
      'Maksymalna liczba peerów przychodzących';

  @override
  String get deskSetPeersMaxOut => 'Maks. wychodzących';

  @override
  String get deskSetPeersMaxOutLabel => 'Maksymalna liczba peerów wychodzących';

  @override
  String deskSetPeersPreferredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Preferowane: $count',
      many: 'Preferowane: $count',
      few: 'Preferowane: $count',
      one: 'Preferowane: $count',
    );
    return '$_temp0';
  }

  @override
  String deskSetPeersForget(String peer) {
    return 'Zapomnij peera $peer';
  }

  @override
  String deskSetPeersNote(int min, int max, int def) {
    return 'Maks. przychodzących i wychodzących: od $min do $max (domyślnie $def).';
  }

  @override
  String get deskSetLndDeleteQuestion => 'Usunąć dane łańcucha?';

  @override
  String get deskSetLogsMemoryOnly => 'Log jest przechowywany tylko w pamięci.';

  @override
  String get deskSetLogsClearTitle => 'Wyczyścić logi?';

  @override
  String get deskSetLogsClearDesc =>
      'Usuwa pliki logów. Raport wysłany później będzie zawierał tylko to, co zostanie zapisane od teraz.';

  @override
  String get deskSetLogsClear => 'Wyczyść logi';

  @override
  String get deskSetLogsCleared => 'Wyczyszczono logi';

  @override
  String deskSetLogsToday(String time) {
    return 'dzisiaj o $time';
  }

  @override
  String deskSetLogsTomorrow(String time) {
    return 'jutro o $time';
  }

  @override
  String get deskSetLogsTitle => 'Logi';

  @override
  String get deskSetLogsLevel => 'Poziom logowania';

  @override
  String get deskSetLogsLevelNormal =>
      'Normalny. Szczegółowy zapisuje na dysku więcej wierszy przez 24 godziny; w pliku mogą się pojawić adresy, raporty je pomijają.';

  @override
  String deskSetLogsLevelDetailed(String until) {
    return 'Szczegółowy do $until, potem Normalny. W pliku mogą się pojawić adresy; raporty je pomijają.';
  }

  @override
  String deskSetLogsLevelDetailedCore(String until) {
    return 'Szczegółowy do $until, potem Normalny. W pliku mogą się pojawić adresy; raporty je pomijają. Wiersze rdzenia portfela będą szczegółowe od następnego uruchomienia aplikacji.';
  }

  @override
  String get deskSetLogsNormal => 'Normalny';

  @override
  String get deskSetLogsDetailed => 'Szczegółowy';

  @override
  String get deskSetLogsFiles => 'Pliki logów';

  @override
  String deskSetLogsSize(String size, String max) {
    return 'Obecny rozmiar $size z $max. Zachowuje jeden starszy plik.';
  }

  @override
  String get deskSetLogsOpenFolder => 'Otwórz folder logów';

  @override
  String deskSetNodePortNote(String port) {
    return 'Sprawdź adres i port (zwykle $port).';
  }

  @override
  String deskSetNodeListNote(String site) {
    return 'Stan ze strony $site; opóźnienie mierzone z tego komputera.';
  }

  @override
  String get deskSetNodeRowNotSetUp => 'Nieskonfigurowany';

  @override
  String get deskSetNodeRowStopped => 'Zatrzymany';

  @override
  String get deskSetNodeRowStarting => 'Uruchamianie';

  @override
  String deskSetNodeRowSyncingPct(String percent) {
    return 'Synchronizacja $percent';
  }

  @override
  String get deskSetNodeRowStalled => 'Utknął';

  @override
  String get deskSetNodeRowFailed => 'Błąd';

  @override
  String get deskSetNodeLocalInUse => 'Węzeł lokalny w użyciu';

  @override
  String get deskSetNodeLocalInUseText =>
      'Pobiera cały łańcuch. Potrzebuje 5 GB wolnego miejsca.';

  @override
  String get deskSetNodeLocalNode => 'Węzeł lokalny';

  @override
  String get deskSetNodeGroupComputer => 'Ten komputer';

  @override
  String get deskSetNodeServer => 'Serwer węzła';

  @override
  String get deskSetNodeServerHint =>
      'Węzeł, przez który portfel czyta łańcuch i wysyła płatności.';

  @override
  String get deskSetNodeBackground => 'Synchronizuj w tle';

  @override
  String get deskSetNodeBackgroundHint =>
      'Po zamknięciu okna węzeł dalej się synchronizuje. Aplikacja zostaje w zasobniku systemowym.';

  @override
  String get deskSetPhraseNotCopied => 'Nie skopiowano';

  @override
  String get deskSetPhraseClipboardRefused => 'Schowek nie przyjął tekstu.';

  @override
  String get deskSetPhraseCopied => 'Skopiowano frazę';

  @override
  String get deskSetPhraseCleared => 'Schowek zostanie wyczyszczony za 60 s.';

  @override
  String get deskSetPhraseEnterPassword => 'Wpisz hasło.';

  @override
  String get deskSetPhraseWrongPassword => 'Nieprawidłowe hasło.';

  @override
  String get deskSetPhraseIntro =>
      'Zapisz te słowa na papierze w podanej kolejności. Tylko za ich pomocą można przywrócić ten portfel.';

  @override
  String get deskSetPhrasePanel => 'Wpisz hasło, aby pokazać słowa';

  @override
  String get deskSetPhraseShowWords => 'Pokaż frazę odzyskiwania';

  @override
  String deskSetPhraseWordsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fraza odzyskiwania, $count słowa',
      many: 'Fraza odzyskiwania, $count słów',
      few: 'Fraza odzyskiwania, $count słowa',
      one: 'Fraza odzyskiwania, $count słowo',
    );
    return '$_temp0';
  }

  @override
  String get deskSetPhraseShowQr => 'Pokaż kod QR';

  @override
  String get deskSetPhraseHideWords => 'Ukryj frazę odzyskiwania';

  @override
  String deskSetPhraseHidesIn(int seconds) {
    return 'Ukryje się za $seconds s';
  }

  @override
  String get deskSetPhraseBackUp => 'Zabezpiecz frazę';

  @override
  String get deskSetPhraseBackUpText =>
      'Każdy, kto zna te słowa, może zabrać monety. Upewnij się, że nikt nie widzi ekranu.';

  @override
  String get deskSetPrivTor => 'Tor';

  @override
  String deskSetPrivUseStatus(String site) {
    return 'Używaj strony $site';
  }

  @override
  String get deskSetPrivUseStatusHint =>
      'Pokazuje, które węzły i serwery Epicbox są online, z publicznej listy na status.btlabs.uk.';

  @override
  String deskSetRecvMethodOnFailed(String method) {
    return 'Nie włączono: $method';
  }

  @override
  String deskSetRecvMethodOffFailed(String method) {
    return 'Nie wyłączono: $method';
  }

  @override
  String get deskSetRecvServerNotChanged => 'Nie zmieniono serwera';

  @override
  String get deskSetRecvReceiving => 'Odbieranie';

  @override
  String deskSetRecvSwitching(String method) {
    return 'Przełączanie odbierania: $method';
  }

  @override
  String deskSetRecvMethodReceiving(String method) {
    return 'Odbieranie: $method';
  }

  @override
  String get deskSetRecvNotSaved => 'Nie zapisano';

  @override
  String get deskSetRecvAutostart => 'Uruchamiaj z portfelem';

  @override
  String get deskSetRecvAutostartHint => 'Włącza się po odblokowaniu.';

  @override
  String deskSetRecvMethodAutostart(String method) {
    return '$method: uruchamiaj z portfelem';
  }

  @override
  String get deskSetRecvEpicboxText =>
      'Serwer Epicbox przechowuje płatności, dopóki portfel się nie otworzy.';

  @override
  String get deskSetRecvEpicboxServer => 'Stary serwer Epicbox';

  @override
  String get deskSetRecvEpicboxServerHint =>
      'Używany serwer jest częścią Twojego starego adresu Epicbox. Zmieniasz go tylko Ty.';

  @override
  String get deskSetRecvSwitchingServer => 'Przełączanie serwera Epicbox…';

  @override
  String deskSetRecvListNote(String site) {
    return 'Stan ze strony $site.';
  }

  @override
  String get deskSetRecvHttpText =>
      'Prosto z innego portfela na adres internetowy tego komputera, gdy ten portfel jest otwarty.';

  @override
  String get deskSetRecvHttpOffTitle => 'Wyłączone, gdy Tor jest włączony';

  @override
  String get deskSetRecvHttpOffText =>
      'Płatności prosto z innego portfela docierają wtedy na adres Link · Tor.';

  @override
  String get deskSetHttpNotChanged => 'Nie zmieniono';

  @override
  String get deskSetHttpPortError => 'Port musi być od 1024 do 65535';

  @override
  String get deskSetHttpGuideHelp => 'Odbieranie z internetu: jak to działa';

  @override
  String get deskSetHttpPort => 'Port';

  @override
  String deskSetHttpPortHint(String port) {
    return 'Od 1024 do 65535. Domyślnie $port.';
  }

  @override
  String get deskSetHttpPortLabel => 'Port HTTP';

  @override
  String get deskSetHttpGuideTitle => 'Odbieraj z internetu';

  @override
  String get deskSetHttpGuideNowPublic => 'Teraz: z internetu.';

  @override
  String get deskSetHttpGuideNowLocal =>
      'Teraz: tylko lokalnie. Do adresu HTTP docierają tylko programy na tym komputerze.';

  @override
  String get deskSetHttpStep1 => 'Nasłuchuj na wszystkich interfejsach';

  @override
  String deskSetHttpStep1Text(String port) {
    return 'Portfel odpowiada na 0.0.0.0, port $port, więc inne urządzenia mogą do niego wysyłać.';
  }

  @override
  String get deskSetHttpStep2 => 'Przekieruj port';

  @override
  String deskSetHttpStep2Text(String port) {
    return 'Na stronie routera (często 192.168.1.1) znajdź Przekierowanie portów i przekieruj TCP $port do tego komputera.';
  }

  @override
  String get deskSetHttpStep3 => 'Udostępnij adres publiczny';

  @override
  String deskSetHttpStep3Text(String port) {
    return 'Nadawcy używają http://<publiczne IP>:$port. Publiczne IP może się zmieniać.';
  }

  @override
  String get deskSetHttpNoRouter => 'Bez konfiguracji routera?';

  @override
  String get deskSetHttpNoRouterText =>
      'Tor działa z każdego miejsca i nie wymaga przekierowań.';

  @override
  String get deskSetHttpTurnOnTor => 'Włącz Tor';

  @override
  String get deskSetHttpExposed =>
      'Udostępnione jest tylko API odbierania. Zwykłe HTTP nie jest szyfrowane.';

  @override
  String get deskSetHttpBackLocal => 'Wróć do trybu lokalnego';

  @override
  String get deskSetReportNotSent =>
      'Raport nie został wysłany. Spróbuj ponownie.';

  @override
  String get deskSetReportSaveDialog => 'Zapisz raport';

  @override
  String get deskSetReportSaved =>
      'Zapisano. Bez poufnych danych, bez szyfrowania.';

  @override
  String get deskSetReportNotSaved => 'Nie zapisano pliku. Spróbuj ponownie.';

  @override
  String get deskSetReportText => 'Treść raportu';

  @override
  String deskSetReportAppLog(String size) {
    return 'Log aplikacji (ostatnie $size)';
  }

  @override
  String get deskSetReportSent => 'Raport wysłany';

  @override
  String get deskSetReportArrived => 'Raport dotarł.';

  @override
  String deskSetReportArrivedRef(String id) {
    return 'Raport dotarł. Jego numer referencyjny to $id.';
  }

  @override
  String get deskSetReportDescribe => 'Opisz, co się stało.';

  @override
  String get deskSetReportTitle => 'Zgłoś problem';

  @override
  String get deskSetReportDesc =>
      'Zaszyfrowany, więc przeczyta go tylko twórca aplikacji. Opcja Zapisz do pliku zachowuje kopię bez szyfrowania.';

  @override
  String get deskSetReportWhat => 'Co się stało';

  @override
  String get deskSetReportWhatHint =>
      'Co było robione, co miało się stać, a co się stało';

  @override
  String get deskSetReportAttach => 'Dołącz logi';

  @override
  String get deskSetReportAttachHint =>
      'Najnowsza część logu aplikacji, bez frazy odzyskiwania, hasła i innych poufnych danych.';

  @override
  String get deskSetReportSentWhat => 'Co zostanie wysłane';

  @override
  String get deskSetReportNotSentTitle => 'Nie wysłano';

  @override
  String get deskSetReportOff => 'Wysyłanie jest wyłączone w tej wersji';

  @override
  String get deskSetReportSaveToFile => 'Zapisz do pliku';

  @override
  String get deskSetReportSend => 'Wyślij';

  @override
  String get deskSetRescanComplete => 'Skanowanie zakończone';

  @override
  String get deskSetRescanStoppedLine => 'Skanowanie zatrzymane';

  @override
  String get deskSetRescanLog => 'Log sprawdzania salda';

  @override
  String get deskSetRescanText =>
      'Ponownie sprawdza łańcuch w poszukiwaniu monet tego portfela. Użyj tej funkcji, gdy saldo wygląda na błędne.';

  @override
  String get deskSetRescanDeleteUnconfirmed => 'Usuń niepotwierdzone';

  @override
  String get deskSetRescanDeleteHint =>
      'Anuluje też każdą otwartą płatność i odblokowuje jej monety. Płatność już opublikowaną w sieci anuluje się, przenosząc jej monety z powrotem do tego portfela. Wymaga to opłaty.';

  @override
  String get deskSetRescanScanning =>
      'Skanowanie łańcucha. Portfela można dalej używać; saldo zaktualizuje się po zakończeniu skanowania.';

  @override
  String get deskSetRescanStopping => 'Zatrzymywanie…';

  @override
  String deskSetRescanChecking(int percent) {
    return 'Sprawdzanie… $percent %';
  }

  @override
  String get deskSetRescanFailed => 'Skanowanie nie powiodło się';

  @override
  String get deskSetRescanNoneFound =>
      'Nie znaleziono żadnej niepotwierdzonej płatności.';

  @override
  String get deskSetRescanCancelled =>
      'Niepotwierdzone płatności zostały anulowane, a monety odblokowane.';

  @override
  String get deskSetRescanNotRead => 'Nie odczytano';

  @override
  String get deskSetRescanFinished => 'Sprawdzanie salda zakończone';

  @override
  String get deskSetRescanUpToDate => 'Saldo jest aktualne.';

  @override
  String get deskSetRescanResumed =>
      'Skanowanie było kontynuowane od miejsca zatrzymania; liczby dotyczą tej części.';

  @override
  String get deskSetRescanStoppedEarly =>
      'Zatrzymano przed końcem. Saldo odczytano ponownie; uruchom ponownie, aby kontynuować.';

  @override
  String get deskSetRescanNotDeleted =>
      'Niepotwierdzone płatności nie zostały anulowane: dzieje się to tylko wtedy, gdy skanowanie się zakończy.';

  @override
  String get deskSetRescanBefore => 'Saldo przed';

  @override
  String get deskSetRescanAfter => 'Saldo po';

  @override
  String get deskSetRescanFound => 'Znalezione wyjścia';

  @override
  String get deskSetRescanRestored => 'Przywrócone';

  @override
  String get deskSetRescanRevived => 'Znów odblokowane';

  @override
  String get deskSetRescanUnlocked => 'Odblokowane';

  @override
  String get deskSetRescanDeleted => 'Usunięte';

  @override
  String deskSetWalletsAddedBack(String name) {
    return 'Przywrócono na listę: $name';
  }

  @override
  String get deskSetWalletsNotAddedBack => 'Nie przywrócono na listę';

  @override
  String get deskSetWalletsOpenNow => 'Otwarty';

  @override
  String get deskSetWalletsFolderMissing => 'Brak folderu';

  @override
  String deskSetWalletsShowFolder(String name) {
    return 'Pokaż portfel $name w folderze';
  }

  @override
  String deskSetWalletsRemove(String name) {
    return 'Usuń portfel $name…';
  }

  @override
  String get deskSetWalletsRemovedGroup => 'Usunięte z listy';

  @override
  String get deskSetWalletsAddBack => 'Przywróć na listę';

  @override
  String get deskSetWalletsAdd => 'Dodaj portfel';

  @override
  String get deskSetWalletsCreate => 'Utwórz portfel';

  @override
  String get deskSetWalletsCreateText =>
      'Nowy portfel z nową frazą odzyskiwania.';

  @override
  String get deskSetWalletsImport => 'Importuj portfele';

  @override
  String get deskSetWalletsImportText =>
      'Ze starszego Epic Wallet lub z folderu';

  @override
  String get deskSetWalletsRestore => 'Przywróć z frazy';

  @override
  String get deskSetWalletsRestoreText => 'Z frazy odzyskiwania';

  @override
  String get deskSetupConfirmPassword => 'Potwierdź hasło';

  @override
  String get deskSetupPasswordShort => 'Co najmniej 8 znaków';

  @override
  String get deskSetupPasswordsDiffer => 'Hasła się różnią';

  @override
  String get deskSetupBack => 'Wstecz';

  @override
  String get deskSetupNewWalletAdded => 'Dodano nowy portfel.';

  @override
  String get deskSetupCapsLock => 'Caps Lock jest włączony';

  @override
  String deskSetupStepSem(int number, int total, String label) {
    return 'Krok $number z $total: $label';
  }

  @override
  String get deskSetupTryAgain => 'Spróbuj ponownie';

  @override
  String get deskSetupNotSaved => 'Nie zapisano';

  @override
  String get deskSetupStepPrefs => 'Preferencje';

  @override
  String get deskSetupStepNode => 'Węzeł';

  @override
  String get deskSetupStepEpicbox => 'Epicbox';

  @override
  String get deskSetupAgain =>
      'Ponowna konfiguracja. Nic się nie zmieni przed kliknięciem Zapisz ustawienia na ostatnim kroku.';

  @override
  String get deskSetupNodeTitle => 'Wybierz węzeł';

  @override
  String get deskSetupNodeLead =>
      'Portfel czyta łańcuch i wysyła płatności przez węzeł Epic.';

  @override
  String get deskSetupLocalTitle => 'Węzeł lokalny';

  @override
  String get deskSetupLocalLead =>
      'Co oznacza węzeł na tym komputerze i którego węzła użyć.';

  @override
  String get deskSetupEpicboxTitle => 'Epicbox';

  @override
  String get deskSetupSideTitle => 'Konfiguracja';

  @override
  String get deskSetupBackToWallet => 'Wróć do portfela';

  @override
  String get deskSetupSave => 'Zapisz ustawienia';

  @override
  String get deskSetupNodeServer => 'Serwer węzła';

  @override
  String get deskSetupCheckingNodes => 'Sprawdzanie węzłów…';

  @override
  String get deskSetupPickNode => 'Wybierz węzeł';

  @override
  String get deskSetupRemoteNode => 'Węzeł zdalny';

  @override
  String get deskSetupRemoteNodeText =>
      'Dowolny węzeł publiczny. Gotowy od razu.';

  @override
  String get deskSetupLocalNodeText =>
      'Działa na tym komputerze: prywatnie, ale wymaga miejsca na dysku i pierwszej synchronizacji.';

  @override
  String get deskSetupEpicboxText =>
      'Serwer Epicbox przechowuje płatności, dopóki portfel się nie otworzy.';

  @override
  String get deskSetupEpicboxServer => 'Stary serwer Epicbox';

  @override
  String deskSetupSaveStartsFallback(String node) {
    return 'Zapisanie uruchomi węzeł; do czasu synchronizacji zastąpi go węzeł $node.';
  }

  @override
  String get deskSetupSaveStarts =>
      'Zapisanie uruchomi węzeł. Pierwsza synchronizacja trwa godzinami; portfel otworzy się w międzyczasie.';

  @override
  String get deskSetAboutLicencesLead =>
      'Oprogramowanie open source w tym portfelu, każde na własnej licencji.';

  @override
  String get deskSetAboutLicenceApp => 'BT Wallet firmy BT Labs: Apache-2.0.';

  @override
  String get deskSetAboutBrowserNotOpened => 'Nie otwarto przeglądarki';

  @override
  String get deskSetAboutOpen => 'Otwórz';

  @override
  String deskSetAboutVersion(String version) {
    return 'Wersja $version';
  }

  @override
  String deskSetAboutNode(String version) {
    return 'Węzeł $version';
  }

  @override
  String get deskSetAboutLicences => 'Licencje';

  @override
  String get deskSetAboutSource => 'Kod źródłowy';

  @override
  String get deskSetAboutView => 'Pokaż';

  @override
  String deskSetAboutChecked(String ago) {
    return 'Sprawdzono $ago.';
  }

  @override
  String deskSetAboutLatest(String version) {
    return '$version to najnowsza wersja';
  }

  @override
  String deskSetAboutAvailable(String version) {
    return 'Dostępna aktualizacja: $version';
  }

  @override
  String get deskSetAboutCouldNotCheck => 'Nie udało się sprawdzić';

  @override
  String get deskSetAboutUpdates => 'Aktualizacje';

  @override
  String get deskSetAboutCheckNow => 'Sprawdź';

  @override
  String get deskSetAboutAgoNow => 'przed chwilą';

  @override
  String deskSetAboutAgoMin(int count) {
    return '$count min temu';
  }

  @override
  String deskSetAboutAgoHours(int count) {
    return '$count h temu';
  }

  @override
  String deskSetAboutAgoDays(int count) {
    return '$count d temu';
  }

  @override
  String get deskSetAboutCopyLink => 'Kopiuj link';

  @override
  String get deskSetAppearTheme => 'Motyw';

  @override
  String get deskSetAppearThemeHint =>
      'Systemowy to motyw ustawiony w komputerze.';

  @override
  String get deskSetAppearSystem => 'Systemowy';

  @override
  String get deskSetAppearDark => 'Ciemny';

  @override
  String get deskSetAppearLight => 'Jasny';

  @override
  String get deskSetAppearScale => 'Skala interfejsu';

  @override
  String get deskSetAppearScaleHint =>
      'Większy lub mniejszy tekst i przyciski. Działa od razu.';

  @override
  String get deskSetAppearLanguage => 'Język';

  @override
  String get deskSetAppearLanguageHint => 'Działa od razu.';

  @override
  String get deskSetAppearHideHint => 'Pokazuje kropki zamiast sald i kwot.';

  @override
  String deskSetHelpNoMatchText(String query) {
    return 'Żaden temat nie pasuje do „$query”. Spróbuj innego słowa.';
  }

  @override
  String deskSetHelpFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Znaleziono $count tematu',
      many: 'Znaleziono $count tematów',
      few: 'Znaleziono $count tematy',
      one: 'Znaleziono $count temat',
    );
    return '$_temp0';
  }

  @override
  String get deskSetHelpNoMatch => 'Brak pasujących tematów';

  @override
  String get deskSetHelpReportText =>
      'Opisz, co poszło nie tak; możesz dołączyć oczyszczony log aplikacji, zaszyfrowany dla twórcy aplikacji.';

  @override
  String get deskSetHelpShowLess => 'Zwiń';

  @override
  String get deskSetHelpReadMore => 'Czytaj dalej';

  @override
  String get deskSetHelpEb1 =>
      'Portfel nadawcy przekazuje płatność do Epicbox i blokuje wyjścia.';

  @override
  String get deskSetHelpEb2 =>
      'Epicbox dostarcza ją, gdy portfel odbiorcy jest online. Portfel odbiorcy dodaje swoją część i podpisuje.';

  @override
  String get deskSetHelpEb3 => 'Portfel odbiorcy odsyła ją do Epicbox.';

  @override
  String get deskSetHelpEb4 =>
      'Epicbox przekazuje ją z powrotem do portfela nadawcy.';

  @override
  String get deskSetHelpSigns =>
      'Portfel nadawcy też podpisuje, kończy transakcję i publikuje ją w sieci.';

  @override
  String deskSetHelpFinal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Sieć umieszcza ją w bloku. Po $count potwierdzenia jest ostateczna.',
      many:
          'Sieć umieszcza ją w bloku. Po $count potwierdzeniach jest ostateczna.',
      few:
          'Sieć umieszcza ją w bloku. Po $count potwierdzeniach jest ostateczna.',
      one:
          'Sieć umieszcza ją w bloku. Po $count potwierdzeniu jest ostateczna.',
    );
    return '$_temp0';
  }

  @override
  String get deskSetHelpFile1 =>
      'Portfel nadawcy zapisuje plik płatności i blokuje wyjścia. Plik trafia do odbiorcy w dowolny sposób.';

  @override
  String get deskSetHelpFile2 =>
      'Portfel odbiorcy otwiera go, dodaje swoją część, podpisuje i zapisuje plik odpowiedzi.';

  @override
  String get deskSetHelpFile3 => 'Plik odpowiedzi wraca do nadawcy.';

  @override
  String get deskSetHelpFile4 =>
      'Nadawca otwiera plik odpowiedzi na stronie Sfinalizuj.';

  @override
  String get deskSetHelpSender => 'Nadawca';

  @override
  String get deskSetHelpFile => 'Przesyłanie pliku';

  @override
  String get deskSetHelpRecipient => 'Odbiorca';

  @override
  String get deskSetHelpNetwork => 'Sieć';

  @override
  String get deskSetHelpTravels => 'Jak przebiega transakcja';

  @override
  String get deskSetHelpOverEpicbox => 'Przez Epicbox';

  @override
  String get deskSetHelpWithFile => 'Plikiem';

  @override
  String deskSetHelpStep(int number, int total) {
    return 'Krok $number z $total';
  }

  @override
  String get deskSetHelpSearch => 'Szukaj w pomocy';

  @override
  String get deskSetHelpSearchKeys =>
      'Naciśnij /, aby szukać. Esc czyści wyszukiwanie.';

  @override
  String get deskSetHelpSearchHint => 'Na przykład: plik, potwierdzenia, fraza';

  @override
  String get deskSetHelpClear => 'Wyczyść wyszukiwanie';

  @override
  String get deskSetHelpTourAgain => 'Pokaż przewodnik ponownie';

  @override
  String deskSetHelpTopics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tematu',
      many: '$count tematów',
      few: '$count tematy',
      one: '$count temat',
    );
    return '$_temp0';
  }

  @override
  String get deskErrSecretProtect =>
      'Windows nie mógł zabezpieczyć poufnych danych portfela (DPAPI odmówiło), więc nic nie zapisano. Zaloguj się do Windows na tym komputerze na zwykłe konto użytkownika, nie przez sesję zdalną ani usługową, i spróbuj ponownie.';

  @override
  String get deskKeyringMissingTitle => 'Nie znaleziono pęku kluczy';

  @override
  String get deskKeyringMissingText =>
      'BT Wallet przechowuje swoje ustawienia i zapieczętowane hasło portfela w systemowym pęku kluczy, ale żaden nie odpowiedział. Zainstaluj lub uruchom pęk kluczy (GNOME Keyring lub KWallet) albo użyj sesji pulpitu, która go uruchamia, a potem wybierz Ponów.';

  @override
  String get deskKeyringLockedTitle => 'Pęk kluczy jest zablokowany';

  @override
  String get deskKeyringLockedText =>
      'BT Wallet przechowuje swoje ustawienia i zapieczętowane hasło portfela w systemowym pęku kluczy, który jest zablokowany. Wybierz Odblokuj teraz, aby system poprosił o hasło pęku kluczy, albo odblokuj go w inny sposób i wybierz Ponów.';

  @override
  String get deskKeyringUnlockNow => 'Odblokuj teraz';

  @override
  String get txStatusNotDelivered => 'Nie dostarczono';

  @override
  String get txDetailsNotDeliveredBody =>
      'Ta płatność nie dotarła jeszcze do serwera Epicbox, więc odbiorca jej nie odebrał. Monety pozostają zablokowane, dopóki nie zostanie wysłana ponownie lub anulowana.';

  @override
  String get txDetailsSendAgainDone =>
      'Wysłano ponownie. Płatność zakończy się, gdy portfel odbiorcy będzie online.';

  @override
  String get deskTxThisWallet => 'Ten portfel';

  @override
  String get deskErrOldLinks =>
      'Folder tego portfela zawiera dowiązania, więc nie zostanie zaimportowany. Przywróć portfel z frazy odzyskiwania.';

  @override
  String get deskErrOldIncomplete =>
      'Folderu tego portfela nie udało się odczytać w całości, więc nie zostanie zaimportowany. Przywróć portfel z frazy odzyskiwania.';

  @override
  String get deskErrOldSeedTooLarge =>
      'Plik wallet.seed jest za duży, by był seedem portfela.';

  @override
  String get deskErrSendUnbuildable =>
      'Tej transakcji nie da się złożyć z dostępnych monet.';

  @override
  String get deskErrNothingToConsolidate =>
      'Nie ma czego scalać: mniej niż dwa wyjścia do wydania.';

  @override
  String deskSetReportFileNone(String name) {
    return '$name (niedołączony)';
  }

  @override
  String deskSetReportFileAll(String name, String size) {
    return '$name (cały, $size)';
  }

  @override
  String deskSetReportFilePart(String name, String part, String size) {
    return '$name (ostatnie $part z $size)';
  }

  @override
  String get deskErrTxNotFound => 'Nie znaleziono transakcji';

  @override
  String get deskTxNowUndelivered =>
      'Nie dostarczono. Płatność nie dotarła do serwera Epicbox, więc odbiorca jej nie odebrał. Wyślij ją ponownie albo anuluj, żeby odblokować monety.';

  @override
  String get deskTxStatusUndelivered => 'Nie dostarczono';

  @override
  String get deskTxSendAgain => 'Wyślij ponownie';

  @override
  String get deskTxNotSent => 'Nie wysłano';

  @override
  String get deskTxSentAgain => 'Wysłano ponownie';

  @override
  String get deskTxSentAgainText =>
      'Zakończy się, gdy portfel odbiorcy będzie online.';

  @override
  String get deskSendFeeChangedTitle => 'Opłata się zmieniła';

  @override
  String deskSendFeeChangedText(String fee, String was) {
    return 'Wyjścia portfela się zmieniły, więc opłata wynosi teraz $fee EPIC zamiast $was EPIC. Sprawdź ją i wyślij ponownie.';
  }

  @override
  String deskSendMessageCount(int used, int max) {
    return '$used / $max';
  }

  @override
  String get deskSendMessageTooLongPlain =>
      'Wiadomość jest za długa. Skróć ją.';

  @override
  String get deskSetPhraseCopyTitle => 'Skopiować frazę odzyskiwania?';

  @override
  String get deskSetPhraseCopyText =>
      'Każdy, kto zna te słowa, może zabrać monety. Przechowuj kopię w bezpiecznym miejscu.';

  @override
  String get deskOutAdvanced => 'Zarządzaj wyjściami';

  @override
  String get deskOutStrategyHint =>
      'Które wyjścia wydaje płatność. Najmniejsze wydaje najmniejsze wyjścia, które pokrywają kwotę; Wszystkie wydaje każde wyjście i zwraca jedno.';

  @override
  String get txStatusNotPosted => 'Nie ma w sieci';

  @override
  String get txStatusStalled => 'Utknęło';

  @override
  String get txDetailsStalledBody =>
      'Odbiorca jeszcze nie opublikował tej płatności.';

  @override
  String get txDetailsNotDeliveredDirectBody =>
      'Ta płatność nie dotarła do portfela odbiorcy. Monety pozostają zablokowane, dopóki nie zostanie wysłana ponownie lub anulowana.';

  @override
  String invoiceDetailsStalled(String service) {
    return 'Serwis $service jeszcze nie opublikował płatności.';
  }

  @override
  String get deskTxStatusNotPosted => 'Nie ma w sieci';

  @override
  String get deskTxNowNotPosted =>
      'Nie ma w sieci. Węzeł nie przyjął tej płatności. Opublikuj ją ponownie; nie może przejść dwa razy.';

  @override
  String get deskTxBroadcastAgain => 'Opublikuj ponownie';

  @override
  String get deskTxBroadcastDone => 'Opublikowano w sieci';

  @override
  String deskTxNowUndeliveredDirect(String method) {
    return 'Nie dostarczono. Portfel odbiorcy nie przyjął płatności ($method). Wyślij ją ponownie albo anuluj, żeby odblokować monety.';
  }

  @override
  String get deskInvPayStalled => 'Utknęło';

  @override
  String deskInvPayerStalledTitle(String service) {
    return 'Płatność dla serwisu $service utknęła';
  }

  @override
  String get deskInvPayerStalledText =>
      'Nie dostarczono: płatność jeszcze nie dotarła do sieci, a monety pozostają zablokowane. „Wyślij ponownie” wysyła ją jeszcze raz bez ponownego zatwierdzania.';

  @override
  String get deskTxLabelAdd => 'Dodaj etykietę';

  @override
  String get deskTxLabelEdit => 'Edytuj etykietę';

  @override
  String get deskTxLabelHint => 'Dodaj etykietę';

  @override
  String get deskTxLabelField => 'Etykieta';

  @override
  String get deskTxLabelAdded => 'Dodano etykietę';

  @override
  String get deskTxLabelSaved => 'Zapisano etykietę';

  @override
  String get deskTxLabelRemoved => 'Usunięto etykietę';

  @override
  String get deskTxLabelNotSaved => 'Nie zapisano etykiety';

  @override
  String get deskTxDetailsAdd => 'Dodaj szczegóły';

  @override
  String get deskTxDetailsEdit => 'Edytuj';

  @override
  String get deskTxDetailsTitleAdd => 'Dodaj szczegóły';

  @override
  String get deskTxDetailsTitleEdit => 'Edytuj szczegóły';

  @override
  String get deskTxDetailsTip =>
      'Tylko dla płatności znalezionych przy sprawdzaniu salda.';

  @override
  String get deskTxDetailsFrom => 'Od';

  @override
  String get deskTxDetailsFromTip =>
      'Kto zapłacił, do ewidencji. Niezweryfikowane.';

  @override
  String get deskTxDetailsFromHint => 'Adres nadawcy';

  @override
  String get deskTxDetailsFromBad => 'Użyj adresu Epicbox, http(s) lub .onion.';

  @override
  String get deskTxDetailsNote => 'Prywatna notatka';

  @override
  String get deskTxDetailsAdded => 'Dodano szczegóły';

  @override
  String get deskTxDetailsSaved => 'Zapisano szczegóły';

  @override
  String get deskTxDetailsRemoved => 'Usunięto szczegóły';

  @override
  String get deskTxDetailsNotSaved => 'Nie zapisano szczegółów';

  @override
  String get deskTxManualTag => 'Dodane przez ciebie';

  @override
  String deskTxManualTip(String date) {
    return 'Dodane przez ciebie $date. Nie z łańcucha.';
  }

  @override
  String get deskTxManualTipNoDate => 'Dodane przez ciebie. Nie z łańcucha.';

  @override
  String deskTxManualTipFrom(String date) {
    return 'Dodane przez ciebie $date. Nie z łańcucha, niezweryfikowane.';
  }

  @override
  String get deskTxManualTipFromNoDate =>
      'Dodane przez ciebie. Nie z łańcucha, niezweryfikowane.';

  @override
  String get deskHistConflictTitle => 'Szczegóły się różnią';

  @override
  String deskHistConflictLead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Plik ma inne szczegóły dla $n płatności. Obecne szczegóły zostają; wybierz te z pliku, aby je zastąpić.',
      many:
          'Plik ma inne szczegóły dla $n płatności. Obecne szczegóły zostają; wybierz te z pliku, aby je zastąpić.',
      few:
          'Plik ma inne szczegóły dla $n płatności. Obecne szczegóły zostają; wybierz te z pliku, aby je zastąpić.',
      one:
          'Plik ma inne szczegóły dla $n płatności. Obecne szczegóły zostają; wybierz te z pliku, aby je zastąpić.',
    );
    return '$_temp0';
  }

  @override
  String get deskHistConflictMine => 'Obecne';

  @override
  String get deskHistConflictBackup => 'Plik';

  @override
  String get deskHistConflictKeepAll => 'Zachowaj wszystkie obecne';

  @override
  String get deskHistConflictImport => 'Importuj';

  @override
  String get deskHistConflictEmpty => 'puste';

  @override
  String deskHistImportedReplaced(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Zastąpiono $n szczegółu, pozostałe bez zmian.',
      many: 'Zastąpiono $n szczegółów, pozostałe bez zmian.',
      few: 'Zastąpiono $n szczegóły, pozostałe bez zmian.',
      one: 'Zastąpiono $n szczegół, pozostałe bez zmian.',
    );
    return '$_temp0';
  }

  @override
  String relayNoAnswer(String relay) {
    return 'Serwer $relay nie odpowiedział.';
  }

  @override
  String txDetailsNotDeliveredRelayBody(String relay) {
    return 'Serwer $relay nie odpowiedział, więc odbiorca nie odebrał tej płatności. Monety pozostają zablokowane, dopóki nie zostanie wysłana ponownie lub anulowana.';
  }

  @override
  String deskErrNotDeliveredRelay(String relay) {
    return 'Nie dostarczono: serwer $relay nie odpowiedział. Płatność czeka w Aktywności; anuluj ją tam, aby odblokować monety.';
  }

  @override
  String deskErrRelayNoAnswer(String relay) {
    return 'Serwer $relay nie odpowiedział.';
  }

  @override
  String deskTxNowUndeliveredRelay(String relay) {
    return 'Nie dostarczono: serwer Epicbox $relay nie odpowiedział. Wyślij ją ponownie albo anuluj, żeby odblokować monety.';
  }

  @override
  String get deskInvNoticeReceiveSuperseded =>
      'Inne urządzenie z tym portfelem odebrało płatność, którą odbierało też to urządzenie. Użyj „Sprawdź saldo”, aby zobaczyć ją tutaj.';

  @override
  String deskHistConflictLeadOldWallet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Historia starego portfela ma inne szczegóły dla $n płatności. Obecne szczegóły zostają; wybierz te ze starego portfela, aby je zastąpić.',
      many:
          'Historia starego portfela ma inne szczegóły dla $n płatności. Obecne szczegóły zostają; wybierz te ze starego portfela, aby je zastąpić.',
      few:
          'Historia starego portfela ma inne szczegóły dla $n płatności. Obecne szczegóły zostają; wybierz te ze starego portfela, aby je zastąpić.',
      one:
          'Historia starego portfela ma inne szczegóły dla $n płatności. Obecne szczegóły zostają; wybierz te ze starego portfela, aby je zastąpić.',
    );
    return '$_temp0';
  }

  @override
  String get deskHistConflictOldWallet => 'Stary portfel';

  @override
  String get deskHistConflictApply => 'Zastosuj';

  @override
  String get deskUpdAvailable => 'Dostępna aktualizacja';

  @override
  String deskUpdDownload(String version) {
    return 'Pobierz $version';
  }

  @override
  String get deskUpdOpensPage => 'Otwiera stronę pobierania';

  @override
  String deskUpdDownloading(String percent) {
    return 'Pobieranie: $percent %';
  }

  @override
  String get deskUpdRestart => 'Restartuj i zaktualizuj';

  @override
  String deskUpdReady(String version) {
    return 'Wersja $version jest gotowa';
  }

  @override
  String get deskUpdRestartHint =>
      'Aplikacja zamknie się, zainstaluje aktualizację i otworzy ponownie.';

  @override
  String get deskUpdFailed => 'Nie udało się pobrać aktualizacji';

  @override
  String get deskUpdTryAgain => 'Spróbuj ponownie';

  @override
  String get deskUpdInstallFailed => 'Nie udało się zainstalować aktualizacji';

  @override
  String get deskUpdOpenPage => 'Otwórz stronę pobierania';

  @override
  String get deskUpdErrDamaged =>
      'Plik nie zgadza się z podpisanymi danymi aktualizacji.';

  @override
  String get deskUpdErrStopped => 'Pobieranie przerwane.';

  @override
  String get deskUpdErrInstall =>
      'Nie udało się podmienić aplikacji na nową wersję.';

  @override
  String get deskUpdUnfinished =>
      'Aktualizacja niedokończona. Spróbuj ponownie.';

  @override
  String get advExperimental => 'Eksperymentalne';

  @override
  String get advTitle => 'Zaawansowane';

  @override
  String get advIntro =>
      'Każdy przełącznik pokazuje kolejną część portfela w miejscu, do którego należy.';

  @override
  String get advOutputs => 'Wyjścia';

  @override
  String get advOutputsHint =>
      'Pokazuje stronę Wyjścia w sekcji Ten portfel i na ekranie Start. Zawiera listę monet, z których składa się saldo, i pozwala je dzielić lub scalać. Podczas podziału lub scalania strona pozostaje widoczna.';

  @override
  String get advTechnical => 'Szczegóły techniczne';

  @override
  String get advTechnicalHint =>
      'Pokazuje wiersze techniczne w szczegółach płatności: kernel, ID slate, commitmenty i wysokość bloku. W ustawieniach Faktur pokazuje, jak długo faktura pozostaje do zapłaty.';

  @override
  String get advSendOptions => 'Opcje wysyłki';

  @override
  String get advSendOptionsHint =>
      'Pokazuje ustawienia Strategia wysyłek, Podziel resztę i Publikowanie płatności w sekcji Ustawienia › Płatności: które wyjścia wydaje płatność, czy jej reszta jest dzielona i jak jest publikowana. Pozostają widoczne, dopóki któreś z nich nie ma wartości domyślnej.';

  @override
  String get advServerDetails => 'Szczegóły serwerów';

  @override
  String get advServerDetailsHint =>
      'Pokazuje hosty, opóźnienie, wersję i wysokość bloku na listach serwerów i na karcie stanu oraz adres Epicbox w Odbierz.';

  @override
  String get advRecheckHeight => 'Sprawdź od wysokości';

  @override
  String get advRecheckHeightHint =>
      'Pozwala funkcji Sprawdź saldo zacząć od wysokości bloku lub daty zamiast od pierwszego bloku. Tak jest szybciej i tylko tak można pominąć wczesną historię. Przywracanie zawsze daje taki wybór.';

  @override
  String get advModeStandard => 'Wszystkie połączenia';

  @override
  String get advModeTorOnly => 'Tylko Tor';

  @override
  String get advModeTorOnlyLine =>
      'Każde połączenie idzie przez Tor. Dopóki Tor nie jest gotowy, nic się nie łączy.';

  @override
  String get advReset => 'Ukryj wszystko ponownie';

  @override
  String get advBuiltInNode => 'Węzeł lokalny';

  @override
  String get advLogs => 'Logi';

  @override
  String get deskSetFrameAdvanced => 'Zaawansowane';

  @override
  String get deskSetAdvShows => 'Pokazuje więcej';

  @override
  String get deskSetAdvOutputs => 'Wyjścia';

  @override
  String get deskSetAdvOutputsHint =>
      'Pokazuje kartę Wyjścia. Zawiera listę monet, z których składa się saldo, i pozwala je dzielić lub scalać. Podczas podziału lub scalania karta pozostaje widoczna.';

  @override
  String get deskSetAdvTechnical => 'Szczegóły techniczne';

  @override
  String get deskSetAdvTechnicalHint =>
      'Pokazuje sekcję Szczegóły techniczne przy każdej transakcji: kernel, ID slate, commitmenty i wysokość bloku. Bez tego link Więcej przy transakcji pokazuje je jednorazowo. W Fakturach pokazuje sekcje Zaawansowane.';

  @override
  String get deskSetAdvSendOptions => 'Opcje wysyłki';

  @override
  String get deskSetAdvSendOptionsHint =>
      'Dodaje do strony Wyślij sekcję, w której dla danej płatności wybiera się, które wyjścia ona wydaje (Najmniejsze lub Wszystkie) i czy dzielić resztę. Wartości domyślne są w sekcji Ustawienia › Transakcje.';

  @override
  String get deskSetAdvServerDetails => 'Szczegóły serwerów';

  @override
  String get deskSetAdvServerDetailsHint =>
      'Pokazuje hosty, opóźnienie, wersję i wysokość bloku na listach węzłów i Epicbox oraz na pasku stanu.';

  @override
  String get deskSetAdvRecheck => 'Sprawdź od wysokości';

  @override
  String get deskSetAdvRecheckHint =>
      'Pozwala funkcji Sprawdź saldo anulować także niepotwierdzone płatności. Przywracanie każdemu daje wybór bloku początkowego, niezależnie od tego przełącznika.';

  @override
  String get deskSetAdvBuiltInNode => 'Węzeł lokalny';

  @override
  String get deskSetAdvBuiltInNodeHint =>
      'Pozwala temu komputerowi uruchomić własny węzeł: opcja Ten komputer w sekcji Węzeł, jej panel synchronizacji i Uruchom węzeł na stronie Start. Łańcuch zajmuje kilka gigabajtów dysku i musi się najpierw zsynchronizować. Działający węzeł zachowuje te wiersze.';

  @override
  String get deskSetAdvLogs => 'Logi';

  @override
  String get deskSetAdvLogsHint =>
      'Pokazuje grupę Logi w sekcji Pliki i logi: otwórz folder logów, wyczyść logi. Funkcja Zgłoś problem i tak dołącza log.';

  @override
  String get deskSetAdvNetwork => 'Sieć';

  @override
  String get deskSetAdvModeTorOnlyText =>
      'Każde połączenie idzie przez Tor. Dopóki Tor nie jest gotowy, nic się nie łączy.';

  @override
  String get deskSetAdvNotInBuild => 'Brak w tej wersji';

  @override
  String get deskSetAdvReset => 'Ukryj wszystko ponownie';

  @override
  String deskSetAdvOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n przełącznika włączonego',
      many: '$n przełączników włączonych',
      few: '$n przełączniki włączone',
      one: '$n przełącznik włączony',
    );
    return '$_temp0';
  }

  @override
  String get deskSetAcctAutoLockHint =>
      'Blokuje portfel po tym czasie bez naciśnięcia klawisza lub ruchu myszy. Przy „Nigdy” portfel blokuje tylko „Zablokuj portfel”. Wszystkie portfele.';

  @override
  String restoreScanningFrom(String month) {
    return 'Początek skanowania: $month';
  }

  @override
  String get restoreScanningFromStart => 'Skanowanie od początku';

  @override
  String get restoreScanFromStart => 'Skanuj od początku';

  @override
  String restoreScanningFromBlock(String height) {
    return 'Początek skanowania: blok $height';
  }

  @override
  String get scanStartChange => 'Zmień początek';

  @override
  String get scanStartInfoTitle => 'Początek skanowania';

  @override
  String get scanStartInfo =>
      'Znajdowane są tylko monety od tego miejsca. Wcześniejszy początek znajdzie starsze monety, ale potrwa dłużej.';

  @override
  String get scanStartTip =>
      'Nowszy portfel skanuje się szybciej od miesiąca, w którym go utworzono.';

  @override
  String get slNodeField => 'Adres węzła';

  @override
  String get slRelayField => 'Stary serwer Epicbox';

  @override
  String get slRestoreHint =>
      'Wybierz serwer, którym kończy się stary adres, aby zachować ten adres.';

  @override
  String backupServerLine(String server) {
    return 'Stary serwer Epicbox: $server';
  }

  @override
  String get backupServerTitle => 'Ustawienia z tego pliku';

  @override
  String get slFieldHint => 'Wklej lub wpisz, aby filtrować lub dodać';

  @override
  String slSwitchTitle(String host) {
    return 'Przełączyć na serwer $host?';
  }

  @override
  String get slSwitchBody => 'Przełączenie zmienia stary adres Epicbox.';

  @override
  String get slSwitch => 'Przełącz';

  @override
  String get slHelpAddable => 'Nie ma go na liście.';

  @override
  String slHelpMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wyniku.',
      many: '$count wyników.',
      few: '$count wyniki.',
      one: '$count wynik.',
      zero: 'Brak wyników.',
    );
    return '$_temp0';
  }

  @override
  String get slClear => 'Wyczyść';

  @override
  String slAddRow(String host) {
    return 'Dodaj $host';
  }

  @override
  String get slAddTestsNode =>
      'Najpierw sprawdza węzeł, potem proponuje przełączenie.';

  @override
  String get slAddTestsRelay =>
      'Najpierw sprawdza serwer, potem proponuje przełączenie.';

  @override
  String slAdded(String host) {
    return 'Dodano $host.';
  }

  @override
  String get slRemove => 'Usuń';

  @override
  String slRemoved(String host) {
    return 'Usunięto $host.';
  }

  @override
  String get slUndo => 'Cofnij';

  @override
  String get slInUseSwitchFirst => 'W użyciu. Najpierw przełącz.';

  @override
  String get slRelayWarning => 'Przełączenie zmienia stary adres Epicbox.';

  @override
  String get slNotAnAddress =>
      'To nie jest adres serwera. Użyj formatu host lub host:port.';

  @override
  String get slRelayNoAnswer => 'Ten serwer nie odpowiada. Nic nie dodano.';

  @override
  String deskSlRemoveHost(String host) {
    return 'Usuń $host';
  }

  @override
  String get deskSlInUse => 'W użyciu';

  @override
  String get deskSlNodeNoAnswer => 'Ten węzeł nie odpowiada. Nic nie dodano.';

  @override
  String get deskSlTorWait => 'Tor nie jest jeszcze połączony. Nic nie dodano.';

  @override
  String deskSlLatency(String ms) {
    return '$ms ms';
  }

  @override
  String get deskSlDefault => 'Domyślny';

  @override
  String deskSlTesting(String host) {
    return 'Sprawdzanie $host…';
  }

  @override
  String get deskSlSetupEpicboxOn => 'Stary adres Epicbox';

  @override
  String get deskSlHelpChoose =>
      'Wybierz jeden albo wpisz, aby przefiltrować listę lub dodać serwer.';

  @override
  String get deskNetSendFileHint => 'Przesyłanie pliku nadal działa.';

  @override
  String get deskNetRecvWaitTorText =>
      'Odbieranie zacznie się, gdy Tor się połączy. Przesyłanie pliku nadal działa.';

  @override
  String get deskTourAdvancedTitle => 'Zaawansowane';

  @override
  String get deskTxMore => 'Więcej';

  @override
  String get deskTxLess => 'Mniej';

  @override
  String get settingsSectionTransactions => 'Transakcje';

  @override
  String get txMethodsHeader => 'Metody płatności';

  @override
  String get txLinkTorNeedsTorNet =>
      'Wymaga Tora. Włącz go w sekcji Sieć i prywatność.';

  @override
  String get txLastMethodNotice =>
      'Zostaw włączoną przynajmniej jedną metodę płatności.';

  @override
  String get txDefaultsHeader => 'Domyślne ustawienia wysyłki';

  @override
  String get outputsDefaultsMoved =>
      'Domyślne ustawienia wysyłki są w sekcji Ustawienia › Płatności';

  @override
  String get advNodeFailover => 'Automatyczna zmiana węzła';

  @override
  String get advNodeFailoverHint =>
      'Gdy używany węzeł przestaje odpowiadać, portfel na czas tej sesji używa następnego działającego węzła z listy.';

  @override
  String get advBalanceHeader => 'Saldo';

  @override
  String get advConfirmations => 'Potwierdzenia';

  @override
  String advConfirmationsHint(int byDefault, int min, int max) {
    return 'Ile bloków odebrana płatność czeka, zanim jej wyjścia będzie można wydać. Domyślnie $byDefault; od $min do $max.';
  }

  @override
  String get advConfirmationsDefault => 'Domyślnie';

  @override
  String advConfirmationsReset(int count) {
    return 'Przywróć $count';
  }

  @override
  String get advConfirmationsFewer => 'Mniej potwierdzeń';

  @override
  String get advConfirmationsMore => 'Więcej potwierdzeń';

  @override
  String advConfirmationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count potwierdzenia',
      many: '$count potwierdzeń',
      few: '$count potwierdzenia',
      one: '$count potwierdzenie',
    );
    return '$_temp0';
  }

  @override
  String get advConfirmationsLowNote =>
      'Mniej potwierdzeń to szybciej, ale mniej bezpiecznie.';

  @override
  String nodeFailoverInsteadOf(String host) {
    return 'Zamiast węzła $host';
  }

  @override
  String get deskSetAdvNodeFailover => 'Automatyczna zmiana węzła';

  @override
  String get deskSetAdvNodeFailoverHint =>
      'Gdy używany węzeł przestaje odpowiadać lub zostaje w tyle, portfel na czas tej sesji używa następnego działającego węzła z listy.';

  @override
  String deskNodeFailoverInsteadOf(String host) {
    return 'Zamiast węzła $host';
  }

  @override
  String get netOfflineNoPeers =>
      'Węzeł nie jest połączony z innymi węzłami. Płatność czeka, aż połączy się ponownie.';

  @override
  String get netOfflineNodeHint =>
      'Używa węzła do odczytu łańcucha i publikowania. Dla największej prywatności użyj węzła lokalnego.';

  @override
  String get netOfflineNodeLine => 'Używa węzła';

  @override
  String get netBlockEpicboxOff =>
      'Stary adres Epicbox jest wyłączony w ustawieniach płatności.';

  @override
  String netBlockMethodOff(String method) {
    return 'Metoda $method jest wyłączona w ustawieniach płatności.';
  }

  @override
  String get txEpicboxOffTitle => 'Wyłączyć Stary adres Epicbox?';

  @override
  String txEpicboxOffPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count płatności na stare adresy Epicbox czeka na odpowiedzi. Dotrą, gdy Stary adres Epicbox znów będzie włączony.',
      many:
          '$count płatności na stare adresy Epicbox czeka na odpowiedzi. Dotrą, gdy Stary adres Epicbox znów będzie włączony.',
      few:
          '$count płatności na stare adresy Epicbox czekają na odpowiedzi. Dotrą, gdy Stary adres Epicbox znów będzie włączony.',
      one:
          '$count płatność na stary adres Epicbox czeka na odpowiedź. Dotrze, gdy Stary adres Epicbox znów będzie włączony.',
    );
    return '$_temp0';
  }

  @override
  String get txEpicboxOffAction => 'Wyłącz';

  @override
  String sendContactOnlyEpicbox(String name) {
    return '$name ma tylko adres Epicbox.';
  }

  @override
  String sendContactOnlyMethod(String name, String method) {
    return '$name ma tylko adres dla metody $method.';
  }

  @override
  String get receiveEpicboxOffText =>
      'Płatności czekają na serwerze Epicbox, aż Stary adres Epicbox znów będzie włączony.';

  @override
  String get deskNetOfflineNoPeers =>
      'Węzeł nie jest połączony z siecią: płatność czeka na nim, aż połączy się ponownie.';

  @override
  String get deskOutDefaultsMoved =>
      'Ustawienia Strategia wysyłek i Podziel resztę są w sekcji Ustawienia › Transakcje.';

  @override
  String get deskOutDefaultsOpen => 'Otwórz Transakcje';

  @override
  String get deskSetFrameTransactions => 'Transakcje';

  @override
  String get deskSetTxMethods => 'Metody';

  @override
  String get deskSetTxEpicboxHint =>
      'Odbiera i wysyła na stare adresy Epicbox. Kontakty, połączone urządzenia, linki epic1 i parowanie używają skrzynek i działają dalej, gdy ta opcja jest wyłączona.';

  @override
  String deskSetTxDirectHint(String port) {
    return 'Płatności z portfela do portfela pod adresem internetowym (http://host:$port), bez serwera pośrodku. Oba portfele muszą być otwarte; wyłączone przy włączonym Torze. Dodaje Link · HTTP do Wyślij, a jego adres do Odbierz. Wszystkie portfele.';
  }

  @override
  String get deskSetTxFileHint =>
      'Płać i przyjmuj zapłatę, przekazując plik płatności; sieć nie jest potrzebna. Dodaje Przesyłanie pliku do Wyślij, a kroki z plikami do Odbierz. Wszystkie portfele.';

  @override
  String get deskSetTxStart => 'Domyślna metoda';

  @override
  String get deskSetTxStartHint =>
      'Metoda, z którą otwiera się strona Wyślij; można ją zmienić dla każdej płatności. Wszystkie portfele.';

  @override
  String get sendRequestCheck => 'Sprawdź kwotę, potem przejdź dalej.';

  @override
  String get sendRequestDismiss => 'Zamknij';

  @override
  String get sendAmountFromCode => 'Kwota z kodu';

  @override
  String sendAmountCodeAsked(String amount) {
    return 'Kod prosił o $amount.';
  }

  @override
  String get sendCodeAmountInvalid =>
      'Kwota w tym kodzie jest nieprawidłowa i została pominięta.';

  @override
  String get sendCodeAmountTooLarge =>
      'Kwota w tym kodzie jest zbyt duża i została pominięta.';

  @override
  String get sendCodeTooLong =>
      'Część tego kodu była zbyt długa i została pominięta.';

  @override
  String get payeeNoteLabel => 'Wiadomość od odbiorcy';

  @override
  String get sendNoteRequiredHelper =>
      'Odbiorca potrzebuje tej wiadomości. Zostaw ją bez zmian.';

  @override
  String sendMinimumAmount(String amount) {
    return 'Minimum $amount';
  }

  @override
  String get sendBelowMinimumTitle => 'Poniżej minimum';

  @override
  String sendBelowMinimum(String amount) {
    return 'Minimum to $amount. Odbiorca może nie zaksięgować mniejszej kwoty.';
  }

  @override
  String get sendCodeMinimumInvalid =>
      'Minimum w tym kodzie jest nieprawidłowe i zostało pominięte.';

  @override
  String get sendNoteMissingTitle => 'Brak wiadomości';

  @override
  String get sendNoteMissingCode =>
      'Ten kod wymaga wiadomości. Bez niej odbiorca może nie zaksięgować płatności.';

  @override
  String get serviceHintExchangeCheckNote =>
      'To wygląda na adres giełdy. Sprawdź wiadomość. Giełdy mogą nazywać ją notatką on-chain.';

  @override
  String get sendNoteFromCodeHelper => 'Z kodu. Odbiorca też ją zobaczy.';

  @override
  String get sendOriginQr => 'Z kodu QR';

  @override
  String get sendOriginLink => 'Z linku';

  @override
  String get sendOriginPasted => 'Wklejone';

  @override
  String get sendDirectHost => 'Host';

  @override
  String get scanNotEpicTitle => 'To nie jest kod Epic';

  @override
  String get scanNotEpicBody => 'To nie jest adres Epic ani kod płatności.';

  @override
  String get scanBadAddress => 'Adres w tym kodzie jest nieprawidłowy.';

  @override
  String get scanWrongNetworkTitle => 'Inna sieć';

  @override
  String get scanWrongNetworkBody =>
      'Ten adres należy do innej sieci Epic. Ten portfel nie może na niego zapłacić.';

  @override
  String get scanSlateTextBody => 'To jest tekst pliku płatności, a nie adres.';

  @override
  String get commonOpen => 'Otwórz';

  @override
  String get scanPairingTitle => 'Link parowania';

  @override
  String get scanPairingUnavailable =>
      'Parowanie nie jest dostępne w tej wersji.';

  @override
  String get scanCodeTextLabel => 'Zeskanowany tekst';

  @override
  String get scanCopied => 'Skopiowano';

  @override
  String get linkWaitingPairingNotice => 'Odebrano link parowania';

  @override
  String get linkWaitingNotice => 'Odebrano link płatności';

  @override
  String get linkFinishCurrentFirst => 'Najpierw dokończ bieżącą płatność.';

  @override
  String get deskSendToQrPayment =>
      'To jedna część animowanego kodu QR. Zeskanuj kod kamerą albo wklej cały tekst płatności.';

  @override
  String get deskSetTxLastMethod =>
      'Zostaw włączoną przynajmniej jedną metodę płatności.';

  @override
  String get deskSetupSaveFailedTitle => 'Nie zapisano ustawień';

  @override
  String deskSetupSaveFailedText(String reason) {
    return '$reason. Zapisz ponownie albo pomiń, aby zachować dotychczas zapisane ustawienia.';
  }

  @override
  String get deskSetupResumeLead =>
      'Konfiguracja nie została ostatnio dokończona. Portfel czyta łańcuch i wysyła płatności przez węzeł Epic.';

  @override
  String deskErrProofContactsMerged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Scalono $count kontaktu z istniejącymi',
      many: 'Scalono $count kontaktów z istniejącymi',
      few: 'Scalono $count kontakty z istniejącymi',
      one: 'Scalono $count kontakt z istniejącym',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofContactsKnown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kontaktu było już zapisanych',
      many: '$count kontaktów było już zapisanych',
      few: '$count kontakty były już zapisane',
      one: '$count kontakt był już zapisany',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofContactsSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pominięto $count kontaktu: brak poprawnego adresu',
      many: 'Pominięto $count kontaktów: brak poprawnego adresu',
      few: 'Pominięto $count kontakty: brak poprawnego adresu',
      one: 'Pominięto $count kontakt: brak poprawnego adresu',
    );
    return '$_temp0';
  }

  @override
  String deskErrProofContactAddressesLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie dodano $count adresu: konflikt z zapisanymi kontaktami',
      many: 'Nie dodano $count adresów: konflikt z zapisanymi kontaktami',
      few: 'Nie dodano $count adresów: konflikt z zapisanymi kontaktami',
      one: 'Nie dodano $count adresu: konflikt z zapisanym kontaktem',
    );
    return '$_temp0';
  }

  @override
  String get deskErrProofContactsUnreadable =>
      'Nie udało się odczytać części starych kontaktów: stara książka adresowa jest uszkodzona';

  @override
  String get deskErrProofContactsFailed =>
      'Nie wszystkie kontakty zostały zapisane: błąd zapisu książki adresowej';

  @override
  String get deskTxStatusSenderPosted => 'Nadawca zgłasza publikację';

  @override
  String get deskTxNowSenderPosted =>
      'Według nadawcy ta płatność została opublikowana w sieci. Zakończy się, gdy sieć ją potwierdzi.';

  @override
  String get deskImpWrongTypePasted =>
      'Wklejony tekst nie jest tekstem płatności. Wklej cały tekst od nadawcy albo wybierz plik.';

  @override
  String get pairTitle => 'Sparuj';

  @override
  String pairWithName(String name) {
    return 'Sparuj z: $name';
  }

  @override
  String get pairOfflineHint =>
      'Offline. Zaproszenie i odpowiedź przekazuje się ręcznie.';

  @override
  String get pairNotPaired => 'Niesparowany';

  @override
  String get pairNotPairedHint =>
      'Sparuj, aby pieczętować pliki płatności i zezwalać na faktury.';

  @override
  String get pairShowMyCode => 'Pokaż zaproszenie';

  @override
  String get pairExpiresIn => 'Zaproszenie wygasa za';

  @override
  String get contactsPairHint =>
      'Sparuj z innym portfelem, aby pieczętować pliki płatności i faktury między nimi.';

  @override
  String pairInviteMessage(String link) {
    return 'Sparujmy portfele w BT Wallet: $link';
  }

  @override
  String pairReplyMessage(String link) {
    return 'Moja odpowiedź na parowanie w BT Wallet: $link';
  }

  @override
  String pairFinishLinkMessage(String link) {
    return 'Dokończ parowanie w BT Wallet: $link';
  }

  @override
  String get pairAwaitReplyTitle => 'Oczekiwanie na odpowiedź';

  @override
  String pairAlreadyPaired(String name) {
    return 'Już sparowano z: $name.';
  }

  @override
  String pairIncomingTitle(String name) {
    return 'Prośba o sparowanie od: $name';
  }

  @override
  String get pairIncomingServer => 'Serwer';

  @override
  String get pairIncomingSource => 'Źródło';

  @override
  String get pairIncomingSourceScanned => 'Zeskanowany QR';

  @override
  String get pairIncomingSourcePasted => 'Wklejone zaproszenie';

  @override
  String get pairIncomingSourceOpened => 'Otwarte z innej aplikacji';

  @override
  String pairCallsThemselves(String name) {
    return 'Przedstawia się jako „$name”';
  }

  @override
  String pairIncomingBody(String name) {
    return 'Po sparowaniu pliki płatności i faktury między tym portfelem a kontaktem $name są zapieczętowane. Następnie zweryfikujcie się nawzajem.';
  }

  @override
  String get pairNotNow => 'Nie teraz';

  @override
  String get pairWaitingBody =>
      'Odpowiedź przyjdzie, gdy tamten portfel będzie otwarty. Ten ekran można zamknąć; cztery słowa pojawią się, gdy odpowiedź dotrze.';

  @override
  String get pairRelayUnreachableTitle => 'Brak połączenia z serwerem';

  @override
  String get pairRelayUnreachableBody => 'Wysłać odpowiedź ręcznie?';

  @override
  String get pairByHandYourAnswer => 'Odpowiedź';

  @override
  String get pairExpiredTitle => 'To zaproszenie wygasło';

  @override
  String pairExpiredBody(String name) {
    return 'Poproś o nowe.';
  }

  @override
  String get pairUsedTitle => 'To zaproszenie zostało już użyte';

  @override
  String get pairUsedBody => 'Poproś o nowe.';

  @override
  String pairCancelledTitle(String name) {
    return 'Kontakt $name anulował to parowanie';
  }

  @override
  String get pairCancelledBody => 'Nic nie zostało zapisane.';

  @override
  String pairNoAnswerTitle(String name) {
    return 'Kontakt $name nie odpowiedział';
  }

  @override
  String get pairNoAnswerBody =>
      'Zaproszenie mogło zostać anulowane. Poproś o nowe albo przeprowadź parowanie osobiście.';

  @override
  String get pairNotCompletedTitle => 'Nie ukończono';

  @override
  String pairNotCompletedBody(String name) {
    return 'Portfel kontaktu $name nie zakończył parowania na czas. Nic nie zostało zapisane. Spróbuj ponownie.';
  }

  @override
  String get msgChecking => 'Sprawdzanie wiadomości';

  @override
  String get msgCheckFailedPayments =>
      'Brak połączenia z Epicbox · płatności mogą czekać';

  @override
  String get msgCheckFailedContacts =>
      'Brak połączenia ze skrzynkami kontaktów · wiadomości mogą czekać';

  @override
  String get msgCheckFailedWhatPayments => 'Adres płatności na Epicbox';

  @override
  String get msgCheckFailedWhatContacts => 'Skrzynki kontaktów';

  @override
  String get msgCheckGroupFailed => 'Brak połączenia';

  @override
  String get msgCheckedJustNow => 'Sprawdzono przed chwilą';

  @override
  String msgCheckedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sprawdzono $count min temu',
      many: 'Sprawdzono $count min temu',
      few: 'Sprawdzono $count min temu',
      one: 'Sprawdzono $count min temu',
    );
    return '$_temp0';
  }

  @override
  String msgCheckedHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sprawdzono $count godz. temu',
      many: 'Sprawdzono $count godz. temu',
      few: 'Sprawdzono $count godz. temu',
      one: 'Sprawdzono $count godz. temu',
    );
    return '$_temp0';
  }

  @override
  String msgCheckedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sprawdzono $count dnia temu',
      many: 'Sprawdzono $count dni temu',
      few: 'Sprawdzono $count dni temu',
      one: 'Sprawdzono $count dzień temu',
    );
    return '$_temp0';
  }

  @override
  String msgCheckSumWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count czeka',
      many: '$count czeka',
      few: '$count czekają',
      one: '$count czeka',
    );
    return '$_temp0';
  }

  @override
  String msgCheckSumProblems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count do sprawdzenia',
      many: '$count do sprawdzenia',
      few: '$count do sprawdzenia',
      one: '$count do sprawdzenia',
    );
    return '$_temp0';
  }

  @override
  String get msgCheckShowDetails => 'Pokaż szczegóły';

  @override
  String get msgCheckHideDetails => 'Ukryj szczegóły';

  @override
  String get msgCheckGroupWaiting => 'Oczekujące';

  @override
  String get msgCheckGroupProblems => 'Do sprawdzenia';

  @override
  String msgCheckItemHeld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wiadomości czeka na następne sprawdzenie',
      many: '$count wiadomości czeka na następne sprawdzenie',
      few: '$count wiadomości czekają na następne sprawdzenie',
      one: '$count wiadomość czeka na następne sprawdzenie',
    );
    return '$_temp0';
  }

  @override
  String msgCheckItemUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wiadomości nie udało się odczytać',
      many: '$count wiadomości nie udało się odczytać',
      few: '$count wiadomości nie udało się odczytać',
      one: '$count wiadomości nie udało się odczytać',
    );
    return '$_temp0';
  }

  @override
  String get msgCheckWhyUnreadableOpen =>
      'Zachowana na tym urządzeniu. Otwórz ją, aby spróbować ponownie lub ją usunąć.';

  @override
  String get msgCheckOpenKept => 'Pokaż nieodczytane wiadomości';

  @override
  String get msgKeptTitle => 'Nieodczytane wiadomości';

  @override
  String msgKeptIntro(int days) {
    return 'Sparowany kontakt wysłał te wiadomości, ale ten portfel nie mógł ich odczytać. Zostają na tym urządzeniu przez $days dni, a potem są usuwane.';
  }

  @override
  String get msgKeptEmpty => 'Żadne wiadomości na razie tu nie czekają.';

  @override
  String get msgKeptLoadFailed =>
      'Nie udało się wczytać wiadomości. Zamknij to okno i spróbuj ponownie.';

  @override
  String msgKeptArrived(String when) {
    return 'Dotarła $when';
  }

  @override
  String msgKeptFrom(String name) {
    return 'Od: $name';
  }

  @override
  String get msgKeptFromUnknown => 'Od sparowanego kontaktu';

  @override
  String get msgKeptKindPayment => 'Płatność';

  @override
  String get msgKeptKindSlate => 'Płatność lub faktura';

  @override
  String get msgKeptKindNotice => 'Wiadomość od kontaktu';

  @override
  String get msgKeptKindUnknown => 'Wiadomość';

  @override
  String get msgKeptWhyHold =>
      'Ten portfel próbował kilka razy, ale nie zdołał jej dokończyć.';

  @override
  String get msgKeptWhySlate =>
      'Ta wersja aplikacji nie może jej odczytać. Nadawca może mieć nowszą lub starszą wersję albo wiadomość uszkodziła się w drodze.';

  @override
  String get msgKeptWhyNotice =>
      'Ta wersja aplikacji nie zna tego rodzaju wiadomości. Aktualizacja może ją odczytać.';

  @override
  String get msgKeptWhyCap =>
      'Zbyt wiele przychodzących płatności nadal nie jest zakończonych. Spróbuj ponownie, gdy część się zakończy.';

  @override
  String get msgKeptWhyRefused =>
      'Ten portfel nie przyjął płatności, na przykład dlatego, że wygasła lub została już odebrana.';

  @override
  String get msgKeptWhyOther => 'Nie zapisano powodu.';

  @override
  String get msgKeptAdvanced => 'Dla zaawansowanych';

  @override
  String get msgKeptReasonCode => 'Kod powodu';

  @override
  String get msgKeptTries => 'Próby';

  @override
  String get msgKeptSize => 'Rozmiar';

  @override
  String msgKeptSizeBytes(int count) {
    return '$count B';
  }

  @override
  String get msgKeptMessageId => 'ID wiadomości';

  @override
  String get msgKeptContactId => 'ID kontaktu';

  @override
  String get msgKeptAddress => 'Adres';

  @override
  String get msgKeptRetry => 'Spróbuj ponownie';

  @override
  String get msgKeptRemove => 'Usuń z tego urządzenia';

  @override
  String get msgKeptCopy => 'Kopiuj szczegóły';

  @override
  String get msgKeptRetried => 'Odczytano. Nie jest już zachowywana.';

  @override
  String get msgKeptStillKept => 'Nadal nieodczytana. Zostaje tutaj.';

  @override
  String get msgKeptActionFailed =>
      'To się nie udało. Nic się nie zmieniło; spróbuj ponownie.';

  @override
  String get msgKeptRemoveTitle => 'Usunąć tę wiadomość?';

  @override
  String get msgKeptRemoveBody =>
      'Zostanie usunięta z tego urządzenia i nie będzie można jej później odczytać. Nadawca nie dostanie informacji.';

  @override
  String get msgKeptRemoveConfirm => 'Usuń';

  @override
  String noticeSealedUnopenable(String name) {
    return 'Nie udało się otworzyć wiadomości od kontaktu $name.';
  }

  @override
  String noticeUnpaired(String name) {
    return 'Kontakt $name usunął parowanie.';
  }

  @override
  String trustRemovedBy(String name) {
    return 'Usunięte przez: $name';
  }

  @override
  String get trustRemovedShort => 'Usunięte';

  @override
  String get pairChangedTitle => 'To zaproszenie zostało zmienione po drodze';

  @override
  String pairChangedBody(String name) {
    return 'Nic nie zostało zapisane. Sparuj ponownie: osobiście lub z nowym zaproszeniem od kontaktu $name.';
  }

  @override
  String get pairNewerTitle => 'Zaktualizuj BT Wallet, aby to otworzyć';

  @override
  String get pairNewerInviteBody => 'To zaproszenie utworzył nowszy portfel.';

  @override
  String get pairNewerFileBody => 'Plik zapieczętował nowszy portfel.';

  @override
  String get pairCheckForUpdates => 'Sprawdź aktualizacje';

  @override
  String pairSecondReplyTitle(String name) {
    return 'Inny portfel też odpowiedział na to zaproszenie';
  }

  @override
  String get sasTitle => 'Sprawdź słowa';

  @override
  String sasLead(String name) {
    return 'Portfel kontaktu $name pokazuje te same cztery. Porównaj je.';
  }

  @override
  String sasLeadExchange(String name) {
    return 'Strona $name pokazuje te same cztery. Porównaj je, a potem potwierdź po obu stronach.';
  }

  @override
  String get sasMatch => 'Zgadzają się';

  @override
  String get sasNoMatch => 'Nie zgadzają się';

  @override
  String get sasSkip => 'Pomiń na razie';

  @override
  String get sasLater => 'Później';

  @override
  String sasMatchedTitle(String name) {
    return 'Kontakt $name zweryfikowany';
  }

  @override
  String sasMatchedBody(String name) {
    return 'Pliki płatności z kontaktem $name są od teraz zapieczętowane.';
  }

  @override
  String get sasNoMatchTitle => 'Słowa się nie zgadzają';

  @override
  String get sasNoMatchBody =>
      'Parowanie kończy się po obu stronach i nic, co przez nie wysłano, nie zostanie dokończone. Sparuj ponownie z nowym zaproszeniem.';

  @override
  String sasSkippedTitle(String name) {
    return 'Sparowano z: $name';
  }

  @override
  String sasSkippedBody(String name) {
    return 'Pliki płatności z kontaktem $name są zapieczętowane. Sprawdź słowa na stronie kontaktu $name, gdy możesz; faktury czekają do tego czasu.';
  }

  @override
  String get sasCheckNow => 'Sprawdź teraz';

  @override
  String sasAllowInvoicesHint(String name) {
    return 'Portfel kontaktu $name może wysyłać faktury. Nic nie zostanie zapłacone bez PIN-u.';
  }

  @override
  String get trustVerified => 'Zweryfikowany';

  @override
  String get trustPaired => 'Sparowany, niezweryfikowany';

  @override
  String get trustPairedShort => 'Sparowany';

  @override
  String get trustKeysChanged => 'Klucze zmienione';

  @override
  String get trustSealed => 'Zapieczętowane';

  @override
  String trustSealedFor(String name) {
    return 'Zapieczętowane dla: $name';
  }

  @override
  String get trustAllowsInvoices => 'Faktury dozwolone';

  @override
  String get contactTitle => 'Kontakt';

  @override
  String get contactAddresses => 'Adresy';

  @override
  String get contactPairing => 'Parowanie';

  @override
  String contactWordsChecked(String date) {
    return 'Zweryfikowano $date';
  }

  @override
  String get contactSealPayments => 'Pieczętuj pliki płatności';

  @override
  String contactSealTip(String name) {
    return 'Pliki płatności dla kontaktu $name są zapieczętowane, więc odczyta je tylko portfel tego kontaktu. Wyłącz tylko wtedy, gdy ten portfel nie otwiera zapieczętowanych plików.';
  }

  @override
  String get contactAllowInvoices => 'Zezwól na faktury';

  @override
  String contactAllowInfoDesktop(String name) {
    return 'Portfel kontaktu $name może wysyłać faktury do tego portfela. Każda czeka w Fakturach na zatwierdzenie hasłem portfela. Nic nie płaci się samo.';
  }

  @override
  String contactAllowInfo(String name) {
    return 'Portfel kontaktu $name może wysyłać faktury do tego portfela. Każda czeka w Fakturach na zatwierdzenie PIN-em. Nic nie płaci się automatycznie.';
  }

  @override
  String get contactAllowInfoMore =>
      'Zezwolić można tylko zweryfikowanemu kontaktowi: weryfikacja wyklucza podmienione zaproszenie.';

  @override
  String get contactCheckWordsFirst => 'Najpierw zweryfikuj';

  @override
  String get contactPausedUntilChecked => 'Wstrzymane do weryfikacji';

  @override
  String contactDeliveredVia(String relay) {
    return 'Dostarczanie przez serwer $relay';
  }

  @override
  String get contactDomain => 'Domena';

  @override
  String get contactDomainVerified => 'zweryfikowana';

  @override
  String get contactDomainNotVerified => 'jeszcze niezweryfikowana';

  @override
  String get contactDomainRefused => 'niepotwierdzona';

  @override
  String relayMoveTitle(String name) {
    return '$name ma nową skrzynkę';
  }

  @override
  String relayMoveBody(String name, String relay) {
    return '$name prosi, żeby płatności szły od teraz przez serwer $relay. Odmowa niczego nie zmienia, a $name się o niej nie dowie.';
  }

  @override
  String get relayMoveAccept => 'Akceptuj';

  @override
  String get relayMoveRefuse => 'Odmów';

  @override
  String contactMoveAsked(String relay) {
    return 'Prosi o przejście na serwer $relay';
  }

  @override
  String contactMoveRefused(String relay) {
    return 'Odmówiono przejścia na serwer $relay.';
  }

  @override
  String contactMoveNotPublic(String relay) {
    return 'Prośba o przejście na serwer $relay. Nie wykonano: to nie jest publiczny adres serwera.';
  }

  @override
  String contactMovedOn(String date) {
    return 'Przejście tutaj: $date';
  }

  @override
  String contactRelayDownTitle(String name) {
    return 'Skrzynka kontaktu $name nie odpowiada';
  }

  @override
  String get contactRelayDownBody =>
      'Ponawianie. Faktury i płatności czekają, aż odpowie.';

  @override
  String get contactRemovePairing => 'Usuń parowanie';

  @override
  String contactRemovePairingTitle(String name) {
    return 'Usunąć parowanie z kontaktem $name?';
  }

  @override
  String contactRemovePairingBody(String name) {
    return 'Zapieczętowane płatności i faktury od kontaktu $name ustaną. Adresy tego kontaktu zostają w Kontaktach.';
  }

  @override
  String get contactKeep => 'Zachowaj';

  @override
  String get contactRemove => 'Usuń';

  @override
  String contactKeysChangedTitle(String name) {
    return 'Klucze kontaktu $name się zmieniły';
  }

  @override
  String get contactKeysChangedBody =>
      'Może to oznaczać inny portfel albo kogoś innego, kto używa nazwy tego kontaktu. Zweryfikuj kontakt ponownie.';

  @override
  String get contactKeysChangedStatus => 'Pieczętowanie i faktury wstrzymane';

  @override
  String get contactKeysChangedPaused => 'Pieczętowanie i faktury wstrzymane';

  @override
  String get contactKeepOldKeys => 'Zachowaj stare klucze';

  @override
  String get contactUseNewKeys => 'Użyj nowych kluczy';

  @override
  String contactKeysBack(String name) {
    return 'Klucze kontaktu $name wróciły.';
  }

  @override
  String get contactKeysBackBody => 'Dla ciebie nic się nie zmieniło.';

  @override
  String contactSealDegradedTitle(String name) {
    return 'Ostatni plik płatności dla kontaktu $name wysłano jawnie';
  }

  @override
  String contactSealDegradedBody(String name) {
    return 'Przy następnym pojawi się wybór: zapieczętowany czy jawny. Pieczętowanie włączy się samo, gdy portfel kontaktu $name odpowie zapieczętowanym plikiem.';
  }

  @override
  String get addrField => 'Adres';

  @override
  String get addrAddAnother => 'Dodaj kolejny adres';

  @override
  String addrOneFree(String type) {
    return 'Wolny jest jeszcze jeden typ: $type.';
  }

  @override
  String addrDuplicateType(String name, String type) {
    return '$name ma już adres tego typu ($type).';
  }

  @override
  String get addrKeepOld => 'Zachowaj stary';

  @override
  String get addrReplace => 'Zastąp';

  @override
  String get addrPasteAnother => 'Wklej kolejny adres lub zostaw puste';

  @override
  String get pendingTitle => 'Oczekujące zaproszenia';

  @override
  String get invSetTitle => 'Faktury';

  @override
  String get invSetLead =>
      'Sparowane kontakty z zezwoleniem mogą wysyłać faktury do tego portfela. Każda czeka w Fakturach na PIN.';

  @override
  String get invSetPaired => 'Sparowane kontakty';

  @override
  String get invSetAllowed => 'Dozwolone';

  @override
  String get invSetOff => 'Wyłączone';

  @override
  String get invSetPairShop => 'Sparuj ze sklepem lub giełdą';

  @override
  String get invSetEmpty =>
      'Brak sparowanych kontaktów. Sparuj ze sklepem, giełdą lub osobą, zweryfikuj, a potem zezwól tutaj na faktury.';

  @override
  String invSetSwitchedOff(String name) {
    return 'Faktury od kontaktu $name są wyłączone.';
  }

  @override
  String invSetDeclinedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odrzucono $count otwartej faktury.',
      many: 'Odrzucono $count otwartych faktur.',
      few: 'Odrzucono $count otwarte faktury.',
      one: 'Odrzucono $count otwartą fakturę.',
    );
    return '$_temp0';
  }

  @override
  String get invSetTimeToPay => 'Czas na zapłatę';

  @override
  String invSetTimeToPayHint(int hours) {
    return '$hours godz. · tak długo można zapłacić fakturę';
  }

  @override
  String get invoicesEmptyAction => 'Sparowane kontakty';

  @override
  String get reqTitle => 'Sprawdź fakturę';

  @override
  String reqRequests(String name) {
    return '$name prosi o';
  }

  @override
  String reqSealedSigned(String name) {
    return 'Zapieczętowane dla tego portfela i podpisane przez kontakt $name';
  }

  @override
  String get reqReference => 'Numer referencyjny';

  @override
  String reqPaidWaiting(String name) {
    return 'Zapłacono. Oczekiwanie, aż $name opublikuje';
  }

  @override
  String get reqPaidWaitingBodyPerson =>
      'Ten portfel wykonał swoją część. Portfel odbiorcy dokańcza płatność i ją publikuje; to zamknie się samo.';

  @override
  String get reqPaidWaitingBody =>
      'Ten portfel wykonał swoją część. Odbiorca dokańcza płatność i ją publikuje; to zamknie się samo.';

  @override
  String get reqTlPaid => 'Zapłacono';

  @override
  String get reqTlDelivered => 'Dostarczono przez Epicbox';

  @override
  String reqTlPosted(String name) {
    return 'Opublikowane przez: $name';
  }

  @override
  String get reqTlConfirming => 'Potwierdzanie';

  @override
  String reqTlConfirmingHint(int n, int total) {
    return '$n z $total potwierdzeń';
  }

  @override
  String get reqTlConfirmed => 'Potwierdzone';

  @override
  String reqNotPostedTitle(String name) {
    return 'Kontakt $name jeszcze nie opublikował płatności';
  }

  @override
  String get reqNotPostedBody =>
      '„Wyślij ponownie” dostarcza tę samą płatność jeszcze raz. Nie da się jej zapłacić dwa razy.';

  @override
  String get reqSendAgain => 'Wyślij ponownie';

  @override
  String reqUnreachableTitle(String name) {
    return 'Jeszcze brak połączenia z kontaktem $name';
  }

  @override
  String get reqUnreachableBody =>
      'Monety zostaną odblokowane, jeśli płatność nie zostanie opublikowana. Dostarczanie jest ponawiane.';

  @override
  String get reqRelayRetrying => 'Serwer nie odpowiada · ponawianie';

  @override
  String reqWithdrewTitle(String name) {
    return 'Kontakt $name wycofał fakturę';
  }

  @override
  String get reqWithdrewBody => 'Monety są odblokowane. Nic nie zapłacono.';

  @override
  String reqTwoSame(String name, int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Kontakt $name wysłał w ciągu 10 minut $count faktury na $amount EPIC. Zapłacić wszystkie?',
      many:
          'Kontakt $name wysłał w ciągu 10 minut $count faktur na $amount EPIC. Zapłacić wszystkie?',
      few:
          'Kontakt $name wysłał w ciągu 10 minut $count faktury na $amount EPIC. Zapłacić wszystkie?',
      one:
          'Kontakt $name wysłał w ciągu 10 minut $count fakturę na $amount EPIC. Zapłacić ją?',
    );
    return '$_temp0';
  }

  @override
  String get reqNewTitle => 'Nowa faktura';

  @override
  String get reqNewLead =>
      'Poproś sparowany kontakt o zapłatę lub utwórz fakturę dla kogokolwiek.';

  @override
  String get reqNewLeadContacts => 'Poproś sparowany kontakt o zapłatę.';

  @override
  String get reqNewTo => 'Do';

  @override
  String get reqNewToHintContacts =>
      'Sparowane kontakty, których portfel opłaca faktury.';

  @override
  String get reqNoPayersContacts =>
      'Żaden sparowany kontakt nie opłaca jeszcze faktur. Najpierw sparuj z kontaktem i zweryfikuj.';

  @override
  String get reqNewToHint =>
      'Sparowane kontakty, których portfel opłaca faktury. Dla innych: plik lub kod QR.';

  @override
  String get reqNewSend => 'Wyślij fakturę';

  @override
  String get sendRoutePaired => 'Adres sparowany';

  @override
  String get sendRoutePublic => 'Adres publiczny';

  @override
  String get sendRoutePairedInline => 'adres sparowany';

  @override
  String sendRoutePairedLine(String relay) {
    return 'Utworzony przy parowaniu. Dostarczanie przez serwer $relay.';
  }

  @override
  String sendRoutePairedMovedLine(String relay, String date) {
    return 'Utworzony przy parowaniu. Dostarczanie przez serwer $relay, przejście tutaj: $date.';
  }

  @override
  String sendRoutePublicLine(String name) {
    return 'Publiczny adres Epicbox kontaktu $name.';
  }

  @override
  String sendRouteReasonNotHeard(String name, String date) {
    return 'Wybrany, bo portfel kontaktu $name nie odzywa się od $date.';
  }

  @override
  String sendRouteReasonUnanswered(String name, String route, String date) {
    return 'Wybrany, bo portfel kontaktu $name nie odpowiada przez $route od $date.';
  }

  @override
  String sendRouteReasonNotAnswering(String name, String route) {
    return 'Wybrany, bo portfel kontaktu $name nie odpowiada przez $route.';
  }

  @override
  String sendRouteReasonRelayDown(String relay, String route) {
    return 'Wybrany, bo serwer Epicbox $relay, który obsługuje $route, nie odpowiada.';
  }

  @override
  String sendRouteServerDown(String relay) {
    return '$relay nie odpowiada. Oba adresy korzystają z tego serwera Epicbox.';
  }

  @override
  String get sendPublicFallback => 'Wyślij na publiczny adres Epicbox';

  @override
  String sendSealedTitle(String name) {
    return 'Zapieczętowane dla: $name';
  }

  @override
  String sendSealedBody(String name) {
    return 'Tylko portfel kontaktu $name może otworzyć ten plik. Wyślij go w dowolny sposób, a potem otwórz plik odpowiedzi, który wróci.';
  }

  @override
  String get sendSealOrPlainTitle => 'Zapieczętować ten plik?';

  @override
  String sendSealOrPlainBody(String name) {
    return 'Ostatni plik dla kontaktu $name wysłano jawnie. Zapieczętowany jest znów domyślny.';
  }

  @override
  String get sendSealedOption => 'Zapieczętowany';

  @override
  String sendSealedOptionHint(String name) {
    return 'Tylko portfel kontaktu $name może go odczytać';
  }

  @override
  String get sendPlainOption => 'Jawny';

  @override
  String get sendPlainOptionHint => 'Każdy, kto ma plik, może go odczytać';

  @override
  String sendNotHeardTitle(String name) {
    return 'Portfel kontaktu $name nie odzywa się od 90 dni';
  }

  @override
  String sendNotHeardBody(String name) {
    return '$name będzie potrzebować aplikacji BT Wallet, aby otworzyć ten plik.';
  }

  @override
  String get sendPlainShort => 'Wyślij jawnie';

  @override
  String get openSealedOtherTitle =>
      'To zapieczętowano dla innego portfela lub instalacji';

  @override
  String get openSealedOtherBody =>
      'Nie da się tego tutaj otworzyć. Poproś nadawcę o ponowne wysłanie.';

  @override
  String get openArrivedUnsealed => 'To dotarło bez pieczęci.';

  @override
  String openArrivedUnsealedBody(String name) {
    return 'Kontakt $name wysłał ten plik jawnie.';
  }

  @override
  String noticePairingReplied(String name) {
    return 'Kontakt $name odpowiedział. Zweryfikujcie się razem.';
  }

  @override
  String noticePairingConfirmed(String name) {
    return 'Sparowano z kontaktem $name. Zweryfikujcie się razem.';
  }

  @override
  String noticeRequest(String name, String amount) {
    return '$name prosi o $amount EPIC.';
  }

  @override
  String noticeKeysChanged(String name) {
    return 'Klucze kontaktu $name się zmieniły. Zweryfikuj ponownie.';
  }

  @override
  String noticeRelayDown(String name) {
    return 'Nie można połączyć się z serwerem Epicbox kontaktu $name.';
  }

  @override
  String noticeWithdrew(String name) {
    return 'Kontakt $name wycofał fakturę. Monety odblokowane.';
  }

  @override
  String get restoreUseContactsTitle =>
      'Używać tych kontaktów na tym urządzeniu?';

  @override
  String restoreUseContactsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count parowania z tego pliku było używane na innym urządzeniu. Drugie urządzenie powinno przestać ich używać.',
      many:
          '$count parowań z tego pliku było używanych na innym urządzeniu. Drugie urządzenie powinno przestać ich używać.',
      few:
          '$count parowania z tego pliku były używane na innym urządzeniu. Drugie urządzenie powinno przestać ich używać.',
      one:
          '$count parowanie z tego pliku było używane na innym urządzeniu. Drugie urządzenie powinno przestać go używać.',
    );
    return '$_temp0';
  }

  @override
  String get restoreUseHere => 'Używaj tutaj';

  @override
  String get pairInvalidLink => 'To nie jest zaproszenie do parowania.';

  @override
  String get pairInvalidBody =>
      'Sprawdź, czy skopiowano całe zaproszenie, albo poproś o nowe.';

  @override
  String get pairWrongNetworkBody => 'To zaproszenie dotyczy innej sieci.';

  @override
  String get pairOwnCode => 'Własne zaproszenie tego portfela';

  @override
  String get pairOwnCodeBody => 'Zeskanuj kod QR na drugim urządzeniu.';

  @override
  String get pairSeenAsTooLong => 'Użyj krótszej nazwy.';

  @override
  String get pairSeenAsEdit => 'Zmień nazwę widoczną dla kontaktów';

  @override
  String get pairCodeLabel => 'Kod QR zaproszenia';

  @override
  String pairWordSlot(int n) {
    return 'Słowo $n, niewpisane';
  }

  @override
  String get pairPaste => 'Wklej';

  @override
  String get pairWaitingTitleShort => 'Parowanie';

  @override
  String get pairClosed => 'Zamknij';

  @override
  String get sasWordsLabel => 'Cztery słowa';

  @override
  String sasDialogTitle(String name) {
    return 'Sprawdź słowa z kontaktem $name';
  }

  @override
  String get contactMore => 'Więcej';

  @override
  String get contactEdit => 'Edytuj';

  @override
  String get contactDelete => 'Usuń kontakt';

  @override
  String contactCopyAddress(String type) {
    return 'Kopiuj adres ($type)';
  }

  @override
  String contactDeletePaired(String name) {
    return 'Usunięcie kontaktu $name usuwa też parowanie. Zapieczętowane płatności i faktury od tego kontaktu ustaną.';
  }

  @override
  String get contactNoAddresses => 'Brak zapisanych adresów.';

  @override
  String addrRemove(String type) {
    return 'Usuń adres ($type)';
  }

  @override
  String get sendVia => 'Wyślij przez';

  @override
  String get invSetLeadDesktop =>
      'Sparowany kontakt, któremu zezwolisz, może wysyłać do tego portfela faktury. Każda czeka w Fakturach na hasło portfela.';

  @override
  String get invSetRowAllowed => 'Zweryfikowany · dozwolone';

  @override
  String get invSetRowOff => 'Zweryfikowany · wyłączone';

  @override
  String get invSetRowCheckFirst =>
      'Sparowany, niezweryfikowany · najpierw zweryfikuj';

  @override
  String invSetAllowFor(String name) {
    return 'Zezwól na faktury od kontaktu $name';
  }

  @override
  String get reqNoPayers =>
      'Żaden sparowany kontakt nie opłaca jeszcze faktur. Sparuj i zweryfikuj kontakt albo utwórz fakturę dla kogokolwiek.';

  @override
  String get reqPickContact => 'Wybierz kontakt';

  @override
  String reqSent(String name) {
    return 'Faktura wysłana do kontaktu $name';
  }

  @override
  String get reqFileTitle => 'Faktura';

  @override
  String noticeTooMany(String name) {
    return '$name wysyła za dużo faktur.';
  }

  @override
  String get noticeOpen => 'Otwórz';

  @override
  String get noticeCheckWords => 'Zweryfikuj';

  @override
  String get noticeView => 'Pokaż';

  @override
  String noticeDigestInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faktury',
      many: '$count faktur',
      few: '$count faktury',
      one: '$count faktura',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestPaid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faktury opłaconej',
      many: '$count faktur opłaconych',
      few: '$count faktury opłacone',
      one: '$count faktura opłacona',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestWithdrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faktury wycofanej',
      many: '$count faktur wycofanych',
      few: '$count faktury wycofane',
      one: '$count faktura wycofana',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestExpired(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faktury wygasłej',
      many: '$count faktur wygasłych',
      few: '$count faktury wygasłe',
      one: '$count faktura wygasła',
    );
    return '$_temp0';
  }

  @override
  String noticeDigestNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nowego powiadomienia',
      many: '$count nowych powiadomień',
      few: '$count nowe powiadomienia',
      one: '$count nowe powiadomienie',
    );
    return '$_temp0';
  }

  @override
  String pairSaveContactTitle(String name) {
    return 'Zapisać jako kontakt: $name?';
  }

  @override
  String get pairSaveNewContact => 'Zapisz jako nowy kontakt';

  @override
  String pairOtherAddressTitle(String name) {
    return 'Nie dodano do kontaktu $name';
  }

  @override
  String pairOtherAddressBody(String name) {
    return 'Kontakt $name ma adres Epicbox, którego to parowanie nie może potwierdzić.';
  }

  @override
  String get pairOtherAddress =>
      'Ten kontakt ma adres Epicbox, którego to parowanie nie może potwierdzić.';

  @override
  String pairAddToNamed(String name) {
    return 'Dodaj do kontaktu $name';
  }

  @override
  String get pairAddToAContact => 'Dodaj do kontaktu';

  @override
  String pairSavedAs(String name) {
    return 'Zapisano jako $name.';
  }

  @override
  String pairDurDays(int days, int hours) {
    return '$days d $hours godz.';
  }

  @override
  String pairDurHours(int hours, int minutes) {
    return '$hours godz. $minutes min';
  }

  @override
  String pairDurMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get pairDurUnderMinute => 'mniej niż minuta';

  @override
  String get pairBack => 'Wstecz';

  @override
  String get pairNotInContacts => 'Nie ma w kontaktach';

  @override
  String get helpPairingSection => 'Parowanie';

  @override
  String get helpPairingLede =>
      'Sparuj raz; płatności, pliki płatności i faktury z tym kontaktem są zapieczętowane.';

  @override
  String get helpPairWhatTitle => 'Czym jest parowanie';

  @override
  String get helpPairWhatShort =>
      'Sparuj raz z drugą osobą; potem płatności, pliki płatności i faktury między oboma portfelami są zapieczętowane.';

  @override
  String get helpPairWhatP1 =>
      'Parowanie łączy dwa portfele raz: prośbą do kontaktu, któremu już płacono przez Epicbox, albo zaproszeniem, zeskanowanym jako kod QR lub otwartym jako link. Każdy portfel przechowuje klucz utworzony tylko dla tego jednego kontaktu; nikomu innemu nic nie jest udostępniane.';

  @override
  String get helpPairWhatP2 =>
      'Po sparowaniu płatności, pliki płatności i faktury między oboma portfelami są **zapieczętowane**: odczytać je może tylko drugi portfel, a tożsamość kontaktu jest sprawdzana. Płatności do sparowanego kontaktu są domyślnie zapieczętowane; zobacz „Płatności po sparowaniu”.';

  @override
  String get helpPairWhatStep1 =>
      'Otwórz [[Kontakty|Contacts]] i wybierz **Sparuj**.';

  @override
  String get helpPairWhatStep2 =>
      'Sparuj z kontaktem albo pokaż zaproszenie, aby drugi portfel je zeskanował.';

  @override
  String get helpPairWhatStep3 =>
      'Porównaj słowa z kontaktem (po prośbie niepotrzebne), a potem wybierz **Zgadzają się**.';

  @override
  String get helpPairWhatP3 =>
      'Parowanie wymaga BT Wallet po obu stronach. Niesparowany kontakt nadal dostaje zwykłe pliki płatności i płatności na swój publiczny adres Epicbox.';

  @override
  String get helpPairInvTitle => 'Faktury od sparowanych kontaktów';

  @override
  String get helpPairInvShortDesktop =>
      'Tylko zweryfikowany kontakt, któremu zezwolisz, może prosić cię o zapłatę. Każda faktura czeka na hasło portfela.';

  @override
  String get helpPairInvShort =>
      'Tylko zweryfikowany kontakt z zezwoleniem może wysyłać faktury. Każda faktura czeka na zatwierdzenie.';

  @override
  String get helpPairInvP1 =>
      'Sparowany sklep, giełda lub osoba może wysyłać faktury po uzyskaniu zezwolenia: **Zezwól na faktury** na stronie kontaktu lub w [[Ustawienia › Faktury|Settings › Invoices]]. Przełącznik działa tylko dla zweryfikowanego kontaktu.';

  @override
  String get helpPairInvP2Desktop =>
      'Faktura pojawia się w [[Faktury › Zapłać|Invoices › Pay]] z nazwą kontaktu, kwotą i numerem referencyjnym. Nic nie zostanie zapłacone bez zatwierdzenia hasłem portfela. Faktura nigdy nie dodaje monet do tego portfela.';

  @override
  String get helpPairInvP2 =>
      'Faktura pojawia się w [[Faktury › Zapłać|Invoices › Pay]] z nazwą kontaktu, kwotą i numerem referencyjnym. Nic nie zostanie zapłacone bez zatwierdzenia PIN-em. Faktura nigdy nie dodaje monet do tego portfela.';

  @override
  String get helpPairInvP3 =>
      'Wyłączenie przełącznika działa od razu: nowe faktury od tego kontaktu przepadają, a otwarte zostają odrzucone.';

  @override
  String get helpPairRestoreTitle => 'Co daje przywrócenie';

  @override
  String get helpPairRestoreShort =>
      'Przywrócenie z frazy odzyskiwania z plikiem danych portfela przywraca każde parowanie; bez niego ponowne parowanie odnajduje te same klucze.';

  @override
  String get helpPairRestoreP1 =>
      'Z plikiem danych portfela przywrócenie odtwarza każde parowanie bez zmian: te same klucze, te same oznaczenia Zweryfikowany, te same ustawienia. Kontakty niczego nie zauważą.';

  @override
  String get helpPairRestoreP2 =>
      'Bez pliku parowania znikają z tego portfela, ale klucze nie: powstają z frazy odzyskiwania. Sparuj ponownie z kontaktem, który zachował parowanie, a portfel kontaktu odnajdzie te same klucze, pokaże, że wróciły, i zachowa oznaczenie Zweryfikowany. W tym portfelu ustawienia Pieczętuj pliki płatności i Zezwól na faktury wracają do wartości domyślnych.';

  @override
  String get helpPairRestoreP3 =>
      'Kontakt widzi **Klucze zmienione** tylko wtedy, gdy fraza jest inna. Może to oznaczać nowy portfel albo kogoś innego, kto używa tej nazwy. Zweryfikuj ponownie, zanim temu zaufasz.';

  @override
  String get helpPairRestoreP4 =>
      'Używaj parowania na jednym urządzeniu naraz. Dane portfela zaimportowane na drugim urządzeniu zapytają, zanim użyją tam kontaktów.';

  @override
  String get deskConPickForPairing =>
      'Parowanie zostanie dodane do wybranego kontaktu.';

  @override
  String txDetailsCancelHold(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other:
          'Anulowanie będzie możliwe za $minutes minuty, jeśli nadawca do tego czasu nie opublikuje płatności.',
      many:
          'Anulowanie będzie możliwe za $minutes minut, jeśli nadawca do tego czasu nie opublikuje płatności.',
      few:
          'Anulowanie będzie możliwe za $minutes minuty, jeśli nadawca do tego czasu nie opublikuje płatności.',
      one:
          'Anulowanie będzie możliwe za $minutes minutę, jeśli nadawca do tego czasu nie opublikuje płatności.',
    );
    return '$_temp0';
  }

  @override
  String get txDetailsCancelRefusedOnNetwork =>
      'Nie anulowano: sieć już ma tę płatność. Zakończy się po potwierdzeniu.';

  @override
  String get contactStar => 'Oznacz gwiazdką';

  @override
  String get contactUnstar => 'Usuń gwiazdkę';

  @override
  String get contactStarred => 'Oznaczony gwiazdką';

  @override
  String get contactsImport => 'Importuj kontakty';

  @override
  String get contactsExport => 'Eksportuj kontakty';

  @override
  String contactsExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wyeksportowano $count kontaktu',
      many: 'Wyeksportowano $count kontaktów',
      few: 'Wyeksportowano $count kontakty',
      one: 'Wyeksportowano $count kontakt',
    );
    return '$_temp0';
  }

  @override
  String get contactsExportHolds =>
      'Plik zawiera nazwy, notatki i adresy. Bez kluczy i parowań.';

  @override
  String get contactsImportTitle => 'Zaimportować kontakty?';

  @override
  String contactsImportNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nowego kontaktu',
      many: '$count nowych kontaktów',
      few: '$count nowe kontakty',
      one: '$count nowy kontakt',
    );
    return '$_temp0';
  }

  @override
  String contactsImportMerged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kontaktu zaktualizowanego',
      many: '$count kontaktów zaktualizowanych',
      few: '$count kontakty zaktualizowane',
      one: '$count kontakt zaktualizowany',
    );
    return '$_temp0';
  }

  @override
  String contactsImportSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count już zapisanego',
      many: '$count już zapisanych',
      few: '$count już zapisane',
      one: '$count już zapisany',
    );
    return '$_temp0';
  }

  @override
  String contactsImportLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pominięto $count: brak adresu, na który ten portfel może wysłać',
      many: 'Pominięto $count: brak adresu, na który ten portfel może wysłać',
      few: 'Pominięto $count: brak adresu, na który ten portfel może wysłać',
      one: 'Pominięto $count: brak adresu, na który ten portfel może wysłać',
    );
    return '$_temp0';
  }

  @override
  String contactsImportOtherNet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pominięto $count: adresy innej sieci',
      many: 'Pominięto $count: adresy innej sieci',
      few: 'Pominięto $count: adresy innej sieci',
      one: 'Pominięto $count: adres innej sieci',
    );
    return '$_temp0';
  }

  @override
  String get contactsImportKeeps => 'Istniejące dane pozostają.';

  @override
  String get contactsImportDo => 'Importuj';

  @override
  String get contactsImportNothing => 'Nie ma czego importować.';

  @override
  String contactsImported(int added, int same) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'Dodano $added kontaktu',
      many: 'Dodano $added kontaktów',
      few: 'Dodano $added kontakty',
      one: 'Dodano $added kontakt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      same,
      locale: localeName,
      other: '$same już zapisanego',
      many: '$same już zapisanych',
      few: '$same już zapisane',
      one: '$same już zapisany',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String contactsImportedAdded(int added) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'Dodano $added kontaktu',
      many: 'Dodano $added kontaktów',
      few: 'Dodano $added kontakty',
      one: 'Dodano $added kontakt',
    );
    return '$_temp0';
  }

  @override
  String get contactsImportNotFile => 'Ten plik nie jest plikiem kontaktów.';

  @override
  String get contactsImportDamaged =>
      'Nie udało się odczytać pliku. Może być uszkodzony.';

  @override
  String get contactsImportNewer =>
      'Ten plik pochodzi z nowszej wersji BT Wallet. Zaktualizuj aplikację, aby go zaimportować.';

  @override
  String get contactsImportEmpty => 'Plik nie zawiera kontaktów.';

  @override
  String get contactsImportAllOtherNet =>
      'Te kontakty są z innej sieci. Żadnego nie można tu użyć.';

  @override
  String get expPairing => 'Parowanie';

  @override
  String get contactNoAddressPaired => 'Brak adresu publicznego';

  @override
  String get contactSendKeysChanged => 'Przed wysłaniem zweryfikuj kontakt.';

  @override
  String contactSendNoSealed(String name) {
    return 'Portfel kontaktu $name nie może otwierać zapieczętowanych wiadomości. Poproś o adres.';
  }

  @override
  String sendRecipientPairing(String name, String route) {
    return '$name: $route';
  }

  @override
  String get sendClearRecipient => 'Wyczyść odbiorcę';

  @override
  String txStatusWaitingFor(String name) {
    return 'Czeka na: $name';
  }

  @override
  String txStepSentMailbox(String name) {
    return 'Wysłano przez skrzynkę kontaktu $name';
  }

  @override
  String txStepAnswerFrom(String name) {
    return 'Odpowiedź od kontaktu $name';
  }

  @override
  String txStepCollecting(String name) {
    return 'Sprawdzanie skrzynki kontaktu $name';
  }

  @override
  String deskTxStatusWaitingFor(String name) {
    return 'Czeka na podpis: $name';
  }

  @override
  String get reqToFile => 'Każdy, plikiem lub kodem QR';

  @override
  String get reqSaveFile => 'Zapisz jako plik';

  @override
  String get reqCreate => 'Utwórz fakturę';

  @override
  String get reqCreatedTitle => 'Faktura utworzona';

  @override
  String get reqCreatedLead =>
      'Przekaż ją płacącemu jako plik lub kod QR. Nic nie zostanie zapłacone, dopóki portfel płacącego nie odpowie.';

  @override
  String get reqHandFile => 'Plik';

  @override
  String get reqHandFileText =>
      'Wyślij plik płacącemu. Otwórz tutaj plik odpowiedzi, aby dokończyć.';

  @override
  String get reqHandQr => 'Kod QR';

  @override
  String get reqHandQrText =>
      'Pokaż kod płacącemu. Zeskanuj tutaj odpowiedź, aby dokończyć.';

  @override
  String get reqFileLead =>
      'Wyślij ten plik płacącemu. Portfel płacącego odpowie plikiem odpowiedzi; otwórz go tutaj, aby dokończyć.';

  @override
  String get reqByFile => 'Plikiem';

  @override
  String get reqToAnyone => 'Każdy, kto ma plik';

  @override
  String get reqToAnyoneQr => 'Każdy, kto ma kod lub plik';

  @override
  String get reqToAnyoneCode => 'Każdy, kto ma kod';

  @override
  String get reqFileWaitingCard =>
      'Czeka na plik odpowiedzi. Otwórz go na ekranie Odbierz albo dotknij pliku.';

  @override
  String get reqAnyoneWaitingCard =>
      'Czeka na odpowiedź. Zeskanuj kod odpowiedzi albo otwórz plik odpowiedzi.';

  @override
  String get reqCodeWaitingCard =>
      'Czeka na odpowiedź. Zeskanuj kod odpowiedzi.';

  @override
  String get reqFromFileTitle => 'Faktura z pliku';

  @override
  String get reqFromFileWarn =>
      'Nic nie wskazuje, kto utworzył tę fakturę. Zapłać ją tylko wtedy, gdy spodziewasz się jej od kogoś, kogo znasz.';

  @override
  String get reqApproveSaveAnswer => 'Zatwierdź i zapisz odpowiedź';

  @override
  String get reqNotNow => 'Nie teraz';

  @override
  String get reqAnswerTitle => 'Zapisano odpowiedź';

  @override
  String get reqAnswerLead =>
      'Odeślij ten plik odpowiedzi odbiorcy. Portfel odbiorcy dokończy płatność i ją opublikuje.';

  @override
  String get reqFileAlreadyPaid => 'Ta faktura jest już opłacona.';

  @override
  String get reqFileEnded => 'Ta faktura jest już nieaktualna.';

  @override
  String slateIncomingRequestAnswer(String amount) {
    return 'Odpowiedź na fakturę na kwotę $amount.';
  }

  @override
  String get reqAnswerUnknown =>
      'To odpowiedź na fakturę, której ten portfel już nie ma.';

  @override
  String get deskInvIssuerAnother => 'Kolejna faktura';

  @override
  String get deskImpOpenAnother => 'Otwórz kolejny plik';

  @override
  String get deskInvIssuerToAnyone => 'Faktura dla każdego, kto ma plik';

  @override
  String deskOnbImportRelayTitle(String name) {
    return 'Serwer Epicbox dla portfela $name';
  }

  @override
  String deskOnbImportRelayLead(String old) {
    return 'Starsza aplikacja odbierała przez serwer $old.';
  }

  @override
  String deskOnbImportRelayKeep(String old) {
    return 'Zachowaj $old';
  }

  @override
  String get deskOnbImportRelayKeepHint =>
      'Ten sam adres; serwer trafia na listę Epicbox.';

  @override
  String deskOnbImportRelayApp(String current) {
    return 'Użyj serwera $current';
  }

  @override
  String get deskOnbImportRelayAppHint => 'Portfel dostaje nowy adres.';

  @override
  String get deskOnbImportUnlockOld => 'Odblokuj starym hasłem.';

  @override
  String get deskOnbImportUnlockNew => 'Odblokuj nowym hasłem wybranym tutaj.';

  @override
  String get deskOnbWelcomeOtherApps =>
      'Ze Stack Wallet lub Epic Pay: przywróć z frazy odzyskiwania.';

  @override
  String get deskOnbImportCloseFirstWindows =>
      'Zamknij starszy Epic Wallet przed importem. W systemie Windows nie da się sprawdzić, czy nadal działa.';

  @override
  String get deskSetRecvEpicboxOwnHint =>
      'Ten portfel ma własny serwer Epicbox, zachowany ze starszej aplikacji. Zmiana tutaj dotyczy tylko tego portfela.';

  @override
  String get deskErrRestoreScanRequired =>
      'Przywracanie nieukończone. Odbieranie i wysyłanie będą dostępne, gdy skanowanie łańcucha się zakończy.';

  @override
  String get deskSetupSkip => 'Pomiń konfigurację';

  @override
  String get deskOvRestoreTitle => 'Przywracanie nieukończone';

  @override
  String get deskOvRestoreRunning =>
      'Wyszukiwanie monet tego portfela w łańcuchu. Odebrane EPIC pojawiają się w miarę znajdowania; odbieranie i wysyłanie będą dostępne, gdy skanowanie się zakończy.';

  @override
  String deskOvRestoreAfterHeight(String height) {
    return 'Monety po bloku $height są już widoczne. Wcześniejsze bloki są jeszcze sprawdzane; wysyłanie i odbieranie będą dostępne, gdy to się zakończy.';
  }

  @override
  String get deskOvRestoreWaiting => 'Skanowanie czeka na sieć.';

  @override
  String get deskOvRestoreFailed =>
      'Skanowanie zatrzymało się przed końcem. Odbieranie i wysyłanie pozostają niedostępne, dopóki się nie zakończy.';

  @override
  String get deskOvRestoreProgress => 'Postęp skanowania po przywróceniu';

  @override
  String get deskSetRescanRestoreRunning =>
      'Trwa skanowanie po przywróceniu. Funkcja Sprawdź saldo będzie dostępna, gdy się zakończy.';

  @override
  String get deskSetRescanStartHeading => 'Skąd zacząć';

  @override
  String get deskOnbForgotLink => 'Nie pamiętasz hasła?';

  @override
  String get deskOnbForgotTitle => 'Ustaw nowe hasło';

  @override
  String deskOnbForgotLead(String name) {
    return 'Fraza odzyskiwania portfela $name zastępuje jego hasło. Historia, notatki i etykiety zostają; skanowanie nie jest potrzebne.';
  }

  @override
  String get deskOnbForgotPasswordLead =>
      'Fraza się zgadza. Wybierz nowe hasło, które odblokuje ten portfel na tym komputerze.';

  @override
  String get deskOnbForgotSet => 'Ustaw hasło';

  @override
  String deskOnbForgotOtherWallet(String name) {
    return 'Ta fraza należy do innego portfela, nie do portfela $name. Nic nie zmieniono.';
  }

  @override
  String get deskOnbSameNewPassword => 'Ustaw nowe hasło';

  @override
  String get deskOvRestoredImportTitle => 'Portfel przywrócony';

  @override
  String get deskOvRestoredImportBody =>
      'Saldo wróciło. Plik danych tego portfela przywraca historię, kontakty, faktury i ustawienia.';

  @override
  String get deskOvRestoredImportButton => 'Importuj dane portfela';

  @override
  String get deskOvRestoredImportLater =>
      'Później w sekcji Ustawienia › Portfel › Kopia zapasowa.';

  @override
  String get deskOnbForgotNoCheck =>
      'Nic w plikach tego portfela nie pozwala potwierdzić frazy, więc hasło zostaje.';

  @override
  String deskOnbForgotRestoreHint(String name) {
    return 'Zamiast tego przywróć go z frazy: $name znika z listy, a jego pliki zostają na tym komputerze.';
  }

  @override
  String get deskOnbForgotRestoreInstead => 'Przywróć z frazy';

  @override
  String get qrShowTitleRequest => 'Faktura';

  @override
  String get qrHiddenBodyRequest =>
      'Kto go zeskanuje, może opłacić tę fakturę. Pokaż go tylko osobie, która płaci.';

  @override
  String get qrStatusRequestHidden => 'Pokaż to osobie, która płaci.';

  @override
  String get qrStatusRequestShowing =>
      'Oczekiwanie, aż płacący zeskanuje i zatwierdzi. Potem zeskanuj odpowiedź.';

  @override
  String qrSemanticsRequest(String state) {
    return 'Kod QR faktury, $state';
  }

  @override
  String get qrHiddenBodyPaid =>
      'Pokaż go urządzeniu, które prosiło o płatność. Tylko ten portfel może go użyć.';

  @override
  String get qrStatusPaidHidden => 'Pokaż to osobie, która prosiła.';

  @override
  String get qrStatusPaidShowing =>
      'Oczekiwanie, aż odbiorca zeskanuje i opublikuje.';

  @override
  String get qrStatusPaid => 'Zapłacono.';

  @override
  String get receiveQrRequest => 'Poproś o kwotę';

  @override
  String get reqQrPaidTitle => 'Zapłacono';

  @override
  String reqQrPaidHeadline(String amount) {
    return 'Zapłacono $amount. Płatność opublikowana w sieci.';
  }

  @override
  String get reqQrNew => 'Nowa faktura';

  @override
  String get reqQrAlreadyPaid =>
      'Ta faktura jest już opłacona. Z tego portfela nic nie pobrano: druga płatność pozostaje zablokowana, dopóki płacący nie anuluje jej w Aktywności albo dopóki nie wygaśnie po dniu.';

  @override
  String get reqFromQrTitle => 'Faktura z kodu QR';

  @override
  String get reqFromQrWarn =>
      'Nie od sparowanego kontaktu. Nic w kodzie nie wskazuje, kto go utworzył: zapłać tylko osobie lub sklepowi przed tobą i sprawdź kwotę.';

  @override
  String get reqApproveShowAnswer => 'Zatwierdź i pokaż odpowiedź';

  @override
  String get reqQrAnswerTitle => 'Zatwierdzono';

  @override
  String get reqQrAnswerLead =>
      'Odbiorca skanuje odpowiedź i publikuje płatność. Do tego czasu czeka ona w Aktywności jako „Czeka na odbiorcę”.';

  @override
  String get reqExpired =>
      'Ta faktura wygasła. Poproś o nową. Nic nie zapłacono.';

  @override
  String get reqOtherChain =>
      'Ta faktura dotyczy innej sieci Epic albo jej termin nie pasuje do tej sieci. Nic nie zapłacono.';

  @override
  String get reqQrWrongReply =>
      'Ta odpowiedź dotyczy innej faktury. Zeskanuj odpowiedź na tę.';

  @override
  String get reqAnswerWaitingHelp =>
      'Jeśli skanowanie się nie udało, pokaż odpowiedź ponownie: nic nie jest płacone dwa razy. Jeśli płatność nigdy nie zostanie opublikowana, odzyskaj monety.';

  @override
  String get backupFileHolds =>
      'Zawiera historię płatności, kontakty, faktury i ustawienia tego portfela do tej chwili.';

  @override
  String get backupFileRestoreOrder =>
      'Aby przywrócić: najpierw wpisz frazę odzyskiwania, potem zaimportuj ten plik.';

  @override
  String backupRestoredSummary(String items) {
    return 'Zaimportowano: $items.';
  }

  @override
  String get backupListSeparator => ', ';

  @override
  String get backupListLastSeparator => ' i ';

  @override
  String backupRestoredPayments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n płatności',
      many: '$n płatności',
      few: '$n płatności',
      one: '$n płatność',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredNotes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n notatki',
      many: '$n notatek',
      few: '$n notatki',
      one: '$n notatkę',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredLabels(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n etykiety',
      many: '$n etykiet',
      few: '$n etykiety',
      one: '$n etykietę',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredContacts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kontaktu',
      many: '$n kontaktów',
      few: '$n kontakty',
      one: '$n kontakt',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredStars(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kontaktu z gwiazdką',
      many: '$n kontaktów z gwiazdką',
      few: '$n kontakty z gwiazdką',
      one: '$n kontakt z gwiazdką',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredPairings(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n parowania',
      many: '$n parowań',
      few: '$n parowania',
      one: '$n parowanie',
    );
    return '$_temp0';
  }

  @override
  String backupRestoredInvoices(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n faktury',
      many: '$n faktur',
      few: '$n faktury',
      one: '$n fakturę',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoredSettings => 'ustawienia';

  @override
  String get backupRestoredWalletName => 'nazwę portfela';

  @override
  String backupRestoredAlreadyHere(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n wpisu już istniało.',
      many: '$n wpisów już istniało.',
      few: '$n wpisy już istniały.',
      one: '$n wpis już istniał.',
    );
    return '$_temp0';
  }

  @override
  String get backupSettingsTitle => 'Użyć ustawień z tego pliku?';

  @override
  String backupSettingsBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ustawienia tutaj różni się od pliku.',
      many: '$n ustawień tutaj różni się od pliku.',
      few: '$n ustawienia tutaj różnią się od pliku.',
      one: '$n ustawienie tutaj różni się od pliku.',
    );
    return '$_temp0 Pozostała część pliku jest już zaimportowana.';
  }

  @override
  String get backupSettingsUseBackup => 'Z pliku';

  @override
  String get backupSettingsKeepMine => 'Zachowaj obecne';

  @override
  String get deskEpicboxBlockedWord => 'Zablokowany';

  @override
  String get deskSlotHelp => 'Pomoc';

  @override
  String get deskSlotScanning => 'Skanowanie łańcucha';

  @override
  String get deskSlotScanWaits => 'Skanowanie czeka na sieć';

  @override
  String get deskSlotScanStopped => 'Skanowanie zatrzymane';

  @override
  String get deskSlotTryAgain => 'Spróbuj ponownie';

  @override
  String get deskSlotSending => 'Wysyłanie płatności';

  @override
  String get deskSlotPaymentOut => 'Płatność w drodze';

  @override
  String get deskSlotPaymentIn => 'Płatność nadchodzi';

  @override
  String get deskSlotPaymentsOut => 'Płatności w drodze';

  @override
  String get deskSlotPaymentsMoving => 'Potwierdzanie płatności';

  @override
  String deskSlotOf(String done, String needed) {
    return '$done z $needed';
  }

  @override
  String get deskSlotWaitingBlock => 'czeka na blok';

  @override
  String get deskSlotNodeStarting => 'Uruchamianie węzła lokalnego';

  @override
  String get deskSlotNodeSyncing => 'Synchronizacja węzła lokalnego';

  @override
  String get deskSlotOpenRecheck => 'Otwórz stronę Sprawdź saldo';

  @override
  String get deskSlotOpenSend => 'Otwórz stronę Wyślij';

  @override
  String get deskSlotOpenActivity => 'Otwórz w Aktywności';

  @override
  String deskBarMenu(String app) {
    return 'Menu $app';
  }

  @override
  String get deskBarLock => 'Zablokuj portfel';

  @override
  String get deskBarShortcuts => 'Skróty klawiszowe';

  @override
  String deskBarAbout(String app) {
    return 'O aplikacji $app';
  }

  @override
  String get deskBarQuit => 'Zakończ';

  @override
  String get deskBarWalletsHere => 'Portfele na tym komputerze';

  @override
  String get deskBarAddWallet => 'Dodaj portfel';

  @override
  String get deskBarWalletSettings => 'Ustawienia portfela';

  @override
  String get deskBarStatus => 'Stan połączeń';

  @override
  String get deskBarMinimise => 'Minimalizuj';

  @override
  String get deskBarMaximise => 'Maksymalizuj';

  @override
  String get deskBarRestore => 'Przywróć';

  @override
  String get deskBarClose => 'Zamknij';

  @override
  String get deskBarSendRunningTitle => 'Trwa wysyłanie płatności';

  @override
  String get deskBarSendRunningBody =>
      'Po zamknięciu teraz wynik płatności byłby nieznany. Portfel może zamknąć się sam po wysłaniu płatności.';

  @override
  String get deskBarKeepOpen => 'Nie zamykaj';

  @override
  String get deskBarCloseAfterSend => 'Zamknij po zakończeniu';

  @override
  String get deskBarClosesAfterSend => 'Zamknie się po wysłaniu płatności';

  @override
  String get deskBarClosing => 'Zamykanie';

  @override
  String get deskBarKeyBack => 'Wstecz';

  @override
  String get deskBarKeyForward => 'Dalej';

  @override
  String get deskBarKeyClose => 'Zamknij menu lub okno dialogowe';

  @override
  String get deskBarKeySubmit => 'Wykonaj główną akcję formularza';

  @override
  String get deskBarKeyList => 'Ta lista';

  @override
  String get deskBarCopyBuild => 'Kopiuj informacje o wersji';

  @override
  String get deskBarKeyMenu => 'Otwórz menu aplikacji';

  @override
  String get txDetailsCancelNotPostedBody =>
      'Ta płatność wciąż może przejść później.';

  @override
  String get cancelMoreInHelp => 'Jak działa anulowanie';

  @override
  String deskTxCancelNotPostedBody(String amount, String who) {
    return '$amount EPIC, odbiorca: $who. Ta płatność wciąż może przejść później.';
  }

  @override
  String get deskOnbWalletNameEdit => 'Zmień nazwę portfela';

  @override
  String get deskOnbWalletNameField => 'Nazwa portfela';

  @override
  String deskOnbWalletNameIs(String name) {
    return 'Nazwa portfela: $name';
  }

  @override
  String sendTurnOnMethod(String method) {
    return 'Włącz $method';
  }

  @override
  String get reqPickContactOrMethod => 'Wybierz kontakt lub metodę';

  @override
  String deskOnbUnlockOpened(String when) {
    return 'Otwarty $when';
  }

  @override
  String get deskOwnYourNode => 'Własny węzeł';

  @override
  String deskOwnLabel(String where) {
    return 'Własny węzeł · $where';
  }

  @override
  String get deskOwnClassThisComputer => 'ten komputer';

  @override
  String get deskOwnClassHome => 'sieć domowa';

  @override
  String get deskOwnClassVpn => 'VPN';

  @override
  String get deskOwnFactMempool => 'Mempool';

  @override
  String get deskOwnPoolEmpty => 'pusty';

  @override
  String deskOwnPoolWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count czeka',
      many: '$count czeka',
      few: '$count czekają',
      one: '$count czeka',
    );
    return '$_temp0';
  }

  @override
  String deskOwnSourceSite(String site) {
    return 'Pytany bezpośrednio co 15 s · szczyt ze strony $site';
  }

  @override
  String deskOwnSourceNodes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pytany bezpośrednio co 15 s · szczyt z $count publicznego węzła',
      many: 'Pytany bezpośrednio co 15 s · szczyt z $count publicznych węzłów',
      few: 'Pytany bezpośrednio co 15 s · szczyt z $count publicznych węzłów',
      one: 'Pytany bezpośrednio co 15 s · szczyt z $count publicznego węzła',
    );
    return '$_temp0';
  }

  @override
  String get deskOwnSourceNone =>
      'Pytany bezpośrednio co 15 s · brak szczytu sieci do porównania';

  @override
  String get deskOwnSyncingLine =>
      'Dopóki się nie zsynchronizuje, portfel nie wyśle ani nie odbierze przez niego płatności';

  @override
  String get deskOwnAccess => 'Dostęp właściciela';

  @override
  String get deskOwnAccessHint =>
      'Z sekretem właściciela węzła ta strona pokazuje etap synchronizacji i peery węzła oraz pozwala zablokować peera. Sekret zostaje w pęku kluczy tego komputera, nigdy w ustawieniach ani w pliku danych portfela.';

  @override
  String get deskOwnAccessNotSet => 'Nie ustawiono';

  @override
  String get deskOwnAccessOn => 'Dodano';

  @override
  String deskOwnAccessRefused(String time) {
    return 'Nieprzyjmowany od $time';
  }

  @override
  String get deskOwnAccessRefusedBadge => 'Nieprzyjęty';

  @override
  String get deskOwnAccessTor => 'Nieużywany, gdy Tor jest włączony';

  @override
  String get deskOwnAccessNote =>
      'Peery i szczegóły synchronizacji pochodzą z API właściciela węzła.';

  @override
  String get deskOwnAdd => 'Dodaj…';

  @override
  String get deskOwnUpdate => 'Zmień…';

  @override
  String get deskOwnRemove => 'Usuń';

  @override
  String get deskOwnAdded => 'Dodano dostęp właściciela';

  @override
  String get deskOwnRemoved => 'Usunięto dostęp właściciela';

  @override
  String deskOwnDlgTitle(String host) {
    return 'Dostęp właściciela do węzła $host';
  }

  @override
  String get deskOwnDlgWhere =>
      'Sekret to pierwszy wiersz pliku .api_secret w folderze danych węzła (~/.epic/main na komputerze węzła).';

  @override
  String get deskOwnDlgPaste => 'Wklej sekret';

  @override
  String get deskOwnDlgPick => 'Wybierz plik…';

  @override
  String deskOwnDlgFileRead(String file) {
    return 'Odczytano z pliku $file';
  }

  @override
  String get deskOwnDlgFileEmpty => 'Ten plik nie zawiera sekretu';

  @override
  String get deskOwnDlgPlainTitle =>
      'Sekret jest przesyłany przez sieć domową bez szyfrowania';

  @override
  String get deskOwnDlgPlainText =>
      'W sieci współdzielonej łącz się z węzłem przez VPN lub https albo uruchom portfel na komputerze węzła.';

  @override
  String get deskOwnDlgPlainAgain => 'Nie pokazuj więcej dla tego węzła';

  @override
  String get deskOwnDlgRefused => 'Węzeł nie przyjął tego sekretu';

  @override
  String get deskOwnDlgNoAnswer => 'Węzeł nie odpowiedział; sekret zachowano';

  @override
  String get deskOwnDlgAdd => 'Dodaj';

  @override
  String get deskOwnDownTitle => 'Własny węzeł nie odpowiada';

  @override
  String deskOwnDownText(String host) {
    return 'Portfel w międzyczasie używa węzła $host i wraca, gdy własny węzeł odpowie dwa razy z rzędu.';
  }

  @override
  String deskOwnUsingMeanwhile(String host) {
    return 'w międzyczasie w użyciu $host';
  }

  @override
  String deskOwnUsingUntilSynced(String host) {
    return 'w użyciu $host do czasu synchronizacji';
  }

  @override
  String get deskOwnTryNow => 'Spróbuj teraz';

  @override
  String deskOwnUseForGood(String host) {
    return 'Zostaw $host';
  }

  @override
  String get deskOwnSyncTitle =>
      'Używać publicznego węzła, dopóki ten węzeł się nie zsynchronizuje?';

  @override
  String deskOwnSyncText(String host) {
    return 'Węzeł $host może zastępować ten węzeł do czasu jego synchronizacji.';
  }

  @override
  String get deskOwnWaitForMine => 'Czekaj na ten węzeł';

  @override
  String deskOwnSyncUsingTitle(String host) {
    return 'W użyciu $host do czasu synchronizacji tego węzła';
  }

  @override
  String get deskOwnSyncUsingText =>
      'Portfel wróci, gdy ten węzeł zacznie przyjmować transakcje.';

  @override
  String get deskOwnMine => 'Własny węzeł';

  @override
  String deskOwnMineHint(String site) {
    return 'Pyta sam węzeł zamiast strony $site i oferuje dostęp właściciela. Dla węzła, który prowadzisz samodzielnie.';
  }

  @override
  String get deskOwnSlotSyncing => 'Synchronizacja własnego węzła';

  @override
  String ownNodeLabel(String where) {
    return 'Własny węzeł · $where';
  }

  @override
  String get ownNodeThisPhone => 'to urządzenie';

  @override
  String get ownNodeHome => 'sieć domowa';

  @override
  String get ownNodeVpn => 'VPN';

  @override
  String get ownNodeSynced => 'Zsynchronizowany';

  @override
  String get ownNodeSyncing => 'Synchronizacja';

  @override
  String get ownNodeBehind => 'W tyle';

  @override
  String get ownNodeFactBehind => 'Zaległość';

  @override
  String get ownNodeFactLatency => 'Opóźnienie';

  @override
  String get ownNodeFactAccepts => 'Przyjmuje transakcje';

  @override
  String get ownNodeFactMempool => 'Mempool';

  @override
  String get ownNodeYes => 'Tak';

  @override
  String get ownNodeNotYet => 'Jeszcze nie';

  @override
  String get ownNodeUnknown => 'Nie wiadomo';

  @override
  String get ownNodePoolEmpty => 'pusty';

  @override
  String ownNodePoolWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count czeka',
      many: '$count czeka',
      few: '$count czekają',
      one: '$count czeka',
    );
    return '$_temp0';
  }

  @override
  String get ownNodeAskedDirectly =>
      'Pytany bezpośrednio z tego urządzenia co 15 s';

  @override
  String get deskConExportDo => 'Eksportuj';

  @override
  String get deskSetAboutDownloadPage => 'Strona pobierania';

  @override
  String get deskUpdManual => 'Ta kopia nie może sama instalować aktualizacji.';

  @override
  String get deskUpdDownloadInstall => 'Pobierz i zainstaluj';

  @override
  String get deskUpdReadyTitle => 'Uruchom ponownie, aby zaktualizować';

  @override
  String get deskUpdReadyBody =>
      'Portfel zostanie zablokowany, a aplikacja otworzy się ponownie.';

  @override
  String get deskUpdRestartNow => 'Uruchom ponownie';

  @override
  String get deskUpdLater => 'Później';

  @override
  String get sendTorNotInVersion => 'Ta wersja nie może wysyłać na adresy Tor.';

  @override
  String get methodSendDirectLineNoTor => 'Portfel odbiorcy musi być otwarty.';

  @override
  String get contactsAddressInvalidAnyNoTor =>
      'To nie jest prawidłowy adres. Użyj adresu Epicbox (es5x…@serwer), adresu Link (https://…) lub linku epic1 (epic:epic1…).';

  @override
  String get handshakeLink1NoTor =>
      'Ten portfel wysyła płatność prosto do portfela odbiorcy, przez internet. Monety zostają zablokowane.';

  @override
  String get tourPhoneWalletTextNoTor =>
      'Saldo z przyciskami Wyślij i Odbierz. Status w prawym górnym rogu pokazuje połączenie: dotknij go, by zobaczyć węzeł i skrzynki. Poniżej są ostatnie płatności.';

  @override
  String deskNoTorSetTxDirectHint(String port) {
    return 'Płatności z portfela do portfela pod adresem internetowym (http://host:$port), bez serwera pośrodku. Oba portfele muszą być otwarte. Dodaje Link · HTTP do Wyślij, a jego adres do Odbierz. Wszystkie portfele.';
  }

  @override
  String get deskNoTorTxDetailsFromBad => 'Użyj adresu Epicbox lub http(s).';

  @override
  String get errorInputsSpentElsewhere =>
      'Węzeł pokazuje te monety jako już wydane, a to urządzenie ich nie wydało. Najpewniej zrobiło to inne urządzenie z tym portfelem.';

  @override
  String get errorInputsReorged =>
      'Niedawny blok w sieci został zastąpiony. Twoja płatność zostanie zrealizowana, gdy zostanie ponownie potwierdzona, zwykle w ciągu kilku minut.';

  @override
  String get errorSlateTooLarge =>
      'Za dużo wyjść na jedną transakcję. Połącz je funkcją Scal na ekranie Wyjścia i wyślij ponownie.';

  @override
  String get errorRecoveryOpen => 'Odzyskiwanie tej płatności już trwa.';

  @override
  String get errorNotRecoverable =>
      'Tej płatności nie można już odzyskać. Może być już w sieci.';

  @override
  String get recoverNotNowRequest =>
      'Teraz nie można odzyskać monet. Jeśli płatność się nie zakończy, monety wrócą do salda, gdy wygaśnie.';

  @override
  String get errorResendRecovered =>
      'Rozpoczęto odzyskiwanie monet tej płatności, więc nie zostanie wysłana ponownie.';

  @override
  String get errorOnChain =>
      'Sieć ma już tę płatność w bloku. Po następnym odświeżeniu pokaże się jako potwierdzona.';

  @override
  String get errorInPool =>
      'Sieć nadal ma tę płatność. Może zostać potwierdzona; spróbuj ponownie za kilka minut.';

  @override
  String get errorNeedsSpendBack =>
      'Druga strona wciąż mogłaby dokończyć tę płatność. Anulować ją można tylko, odsyłając jej monety z powrotem do tego portfela. Wymaga to opłaty.';

  @override
  String get errorPoolUnread =>
      'Węzeł nie odpowiedział. Nic nie zostało zmienione.';

  @override
  String get errorNotPosted =>
      'Płatność jest zapisana, ale węzeł jej nie przyjął. Portfel opublikuje ją ponownie przy następnym odświeżeniu.';

  @override
  String get cancelAlreadyCancelled => 'Ta płatność została już anulowana.';

  @override
  String get cancelSpentElsewhere =>
      'Płatność anulowana. Jej monety zostały już wydane na innym urządzeniu z tą frazą odzyskiwania.';

  @override
  String scanOnNetwork(String amount) {
    return 'Saldo w sieci: $amount';
  }

  @override
  String get scanUndecided =>
      'Nie udało się zapytać węzła o każdą płatność. Uruchom skanowanie ponownie.';

  @override
  String get scanOpenTitle => 'Niepotwierdzone płatności';

  @override
  String scanCountsChange(String amount) {
    return 'liczy resztę $amount';
  }

  @override
  String scanLocks(String amount) {
    return 'blokuje $amount';
  }

  @override
  String get scanStatusOpen => 'Otwarta';

  @override
  String get scanStatusCancelled => 'Anulowana';

  @override
  String get scanStatusConfirmed => 'Potwierdzona';

  @override
  String get scanStatusSpendingBack => 'Monety wracają';

  @override
  String scanStatusKept(String reason) {
    return 'Pozostaje otwarta: $reason';
  }

  @override
  String get scanKeptInPool => 'sieć nadal ją ma';

  @override
  String get scanKeptPoolUnread => 'węzeł nie odpowiedział';

  @override
  String get scanKeptNodeUnread => 'nie udało się zapytać węzła';

  @override
  String get scanKeptRecoveryOpen => 'monety właśnie wracają';

  @override
  String get scanKeptSpendBackRefused =>
      'węzeł odrzucił przeniesienie monet z powrotem';

  @override
  String get scanKeptSpendBackFailed =>
      'nie udało się przenieść monet z powrotem';

  @override
  String get scanKeptChanged => 'zmieniła się podczas skanowania';

  @override
  String scanPaymentFallback(String id) {
    return 'Płatność $id';
  }

  @override
  String get deskErrInputsSpentElsewhere =>
      'Węzeł pokazuje te monety jako już wydane, a ten portfel ich nie wydał. Najpewniej zrobił to inny portfel z tą samą frazą odzyskiwania.';

  @override
  String get slAddedByYou => 'Dodany przez ciebie';

  @override
  String slCount(int n, int limit) {
    return '$n z $limit';
  }

  @override
  String get slKeepOne => 'Zostaw co najmniej jeden.';

  @override
  String get slResetDefaults => 'Przywróć domyślne';

  @override
  String get slReset => 'Przywrócono domyślne.';

  @override
  String get txSentFromOtherWallet => 'Zapłacono z innego urządzenia';

  @override
  String txSpokenSentFromOtherWallet(String amount) {
    return 'Zapłacono z innego urządzenia, $amount';
  }

  @override
  String get txDetailsOtherWallet =>
      'Zapłacono z innego urządzenia z tą frazą odzyskiwania. Kwota zawiera opłatę.';

  @override
  String get txSentFromOtherWalletUnverified =>
      'Zapłacono z innego urządzenia · niezweryfikowane';

  @override
  String get txDetailsUnverified =>
      'Niezweryfikowane: na razie zgłasza to tylko węzeł. Użyj funkcji Sprawdź saldo, aby to potwierdzić.';

  @override
  String get txDetailsFeeInAmount => 'Wliczona w kwotę';

  @override
  String get txReceivedByOtherWallet => 'Odebrano na innym urządzeniu';

  @override
  String txSpokenReceivedByOtherWallet(String amount) {
    return 'Odebrano na innym urządzeniu, $amount';
  }

  @override
  String get txDetailsOtherWalletIn =>
      'Odebrano na innym urządzeniu z tą frazą odzyskiwania.';

  @override
  String get expLinkedDevices => 'Połączone urządzenia';

  @override
  String get expLinkedDevicesHint =>
      'Ten portfel na dwóch urządzeniach: każde pokazuje płatności drugiego. Funkcja eksperymentalna.';

  @override
  String get devicesThisPhone => 'Mobilne';

  @override
  String get devicesThisComputer => 'Komputer';

  @override
  String get devicesSeenNow => 'widziane przed chwilą';

  @override
  String devicesSeenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'widziane $count min temu',
      many: 'widziane $count min temu',
      few: 'widziane $count min temu',
      one: 'widziane $count min temu',
    );
    return '$_temp0';
  }

  @override
  String devicesSeenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'widziane $count godz. temu',
      many: 'widziane $count godz. temu',
      few: 'widziane $count godz. temu',
      one: 'widziane $count godz. temu',
    );
    return '$_temp0';
  }

  @override
  String devicesSeenDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'widziane $count dni temu',
      many: 'widziane $count dni temu',
      few: 'widziane $count dni temu',
      one: 'widziane $count dzień temu',
    );
    return '$_temp0';
  }

  @override
  String get devicesNotSeen => 'jeszcze niewidziane';

  @override
  String get devicesThisDevice => 'To urządzenie';

  @override
  String get devicesOthers => 'Połączone urządzenie';

  @override
  String get devicesEmpty =>
      'Skonfiguruj ten portfel na innym urządzeniu z tą samą frazą odzyskiwania, a potem połącz oba tutaj.';

  @override
  String get devicesEmptyLine =>
      'Aby używać tego portfela na drugim urządzeniu, skonfiguruj go tam z tą samą frazą odzyskiwania, a potem połącz oba tutaj. Wtedy oba pokazują każdą płatność.';

  @override
  String get devicesLink => 'Połącz urządzenie';

  @override
  String get devicesServers => 'Serwery';

  @override
  String get devicesPause => 'Wstrzymaj udostępnianie';

  @override
  String get devicesPauseHint =>
      'Podczas wstrzymania nowe płatności z jednego urządzenia nie pokazują się na drugim. Tryb Tylko węzeł i Wyłącznik awaryjny też je wstrzymują.';

  @override
  String get devicesPauseInfo =>
      'Płatności wykonane podczas wstrzymania pokażą się na drugim urządzeniu po wznowieniu udostępniania, jeśli nastąpi to w ciągu 7 dni.';

  @override
  String get devicesHeld => 'Odłożone';

  @override
  String devicesHeldBy(String name) {
    return 'Na płatność z urządzenia $name';
  }

  @override
  String get devicesRelease => 'Zwolnij';

  @override
  String get txDeviceRelease => 'Zwolnij';

  @override
  String get devicesReleaseTitle => 'Zwolnić tę kwotę?';

  @override
  String devicesReleaseBody(String name) {
    return 'Urządzenie $name może jeszcze dokończyć tę płatność. Wtedy płatność wykonana tutaj tymi pieniędzmi się nie powiedzie; nic nie przepada. Dotyczy to tylko tego urządzenia.';
  }

  @override
  String get devicesReleased => 'Zwolniono na tym urządzeniu.';

  @override
  String get devicesRename => 'Zmień nazwę';

  @override
  String get devicesNameLabel => 'Nazwa';

  @override
  String get devicesRemove => 'Usuń';

  @override
  String devicesRemoveTitle(String name) {
    return 'Usunąć urządzenie $name?';
  }

  @override
  String devicesRemoveBody(String name) {
    return 'To urządzenie i urządzenie $name przestają dzielić się płatnościami. Urządzenie $name nadal ma portfel i może z niego płacić. Jeśli zaginęło lub jest w cudzych rękach, przenieś pieniądze do nowego portfela.';
  }

  @override
  String devicesRemoved(String name) {
    return 'Usunięto urządzenie $name.';
  }

  @override
  String devicesRemovedBy(String name) {
    return 'Urządzenie $name usunęło połączenie z tym urządzeniem.';
  }

  @override
  String get devicesRemoving =>
      'Usuwanie… Drugie urządzenie dostanie informację, gdy to połączy się z siecią.';

  @override
  String get devicesMoneyNote =>
      'Połączenie nie ogranicza portfela do tych dwóch urządzeń: każde urządzenie z frazą odzyskiwania może z niego płacić.';

  @override
  String get devicesLinkedLine =>
      'Płatności wykonane na jednym urządzeniu widać na drugim.';

  @override
  String get devicesUnsupported =>
      'Ta wersja nie może jeszcze łączyć urządzeń.';

  @override
  String get linkLead =>
      'Na drugim urządzeniu otwórz „Ustawienia › Połączone urządzenia” i wybierz „Połącz urządzenie”.';

  @override
  String get linkShowLead =>
      'Na drugim urządzeniu otwórz „Ustawienia › Połączone urządzenia”, wybierz „Połącz urządzenie” i zeskanuj ten kod QR.';

  @override
  String get linkShow => 'Pokaż kod QR';

  @override
  String get linkScan => 'Zeskanuj kod QR';

  @override
  String get linkPaste => 'Wklej zaproszenie';

  @override
  String get linkCopy => 'Kopiuj zaproszenie';

  @override
  String linkExpires(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zaproszenie działa jeszcze $count min.',
      many: 'Zaproszenie działa jeszcze $count min.',
      few: 'Zaproszenie działa jeszcze $count min.',
      one: 'Zaproszenie działa jeszcze $count min.',
    );
    return '$_temp0';
  }

  @override
  String get linkWaiting => 'Oczekiwanie na drugie urządzenie…';

  @override
  String linkWaitingFor(String name) {
    return 'Oczekiwanie na urządzenie $name…';
  }

  @override
  String get linkPasteLabel => 'Zaproszenie';

  @override
  String get linkGo => 'Połącz';

  @override
  String get linkPicturesLabel => 'Cztery obrazki';

  @override
  String linkDone(String name) {
    return 'Połączono z urządzeniem $name.';
  }

  @override
  String get linkFailedTitle => 'Nie połączono';

  @override
  String get linkFailInvalid => 'To nie zaproszenie urządzenia.';

  @override
  String get linkFailExpired => 'Zaproszenie wygasło. Utwórz nowe.';

  @override
  String get linkFailNotFound => 'To zaproszenie zostało już użyte.';

  @override
  String get linkFailOwn =>
      'To zaproszenie pochodzi z tego urządzenia. Zeskanuj je na drugim.';

  @override
  String get linkFailOtherWallet =>
      'Na obu urządzeniach są otwarte różne portfele. Oba potrzebują tego samego portfela, z tą samą frazą odzyskiwania.';

  @override
  String get linkFailOtherWalletCode =>
      'To zaproszenie pochodzi z innego portfela. Oba urządzenia potrzebują tego samego portfela, z tą samą frazą odzyskiwania.';

  @override
  String get linkFailTooMany =>
      'Jedno urządzenie jest już połączone. Najpierw je usuń.';

  @override
  String get linkFailUnreachable =>
      'Nie udało się połączyć z drugim urządzeniem.';

  @override
  String txSentFromDevice(String device) {
    return 'Wysłano z: $device';
  }

  @override
  String sendHeldByDevice(String amount, String name) {
    return '$amount EPIC jest wstrzymane, gdy urządzenie $name wykonuje płatność.';
  }

  @override
  String get offerLinkRestore =>
      'Ten portfel jest też na innym urządzeniu? Połącz oba, aby oba pokazywały każdą płatność.';

  @override
  String get offerLinkOtherWallet =>
      'Wykonana na Twoim drugim urządzeniu? Połącz oba, aby oba pokazywały każdą płatność wraz ze szczegółami.';

  @override
  String devicesReleasedRow(String name) {
    return 'Zwolniono tutaj · $name może ją jeszcze wysłać';
  }

  @override
  String get deskDevPausedOffline =>
      'Wstrzymane, dopóki tryb Offline jest włączony.';

  @override
  String deskDevHeldAmount(String amount) {
    return '$amount EPIC';
  }

  @override
  String get deskDevRenameThis => 'Zmień nazwę tego komputera';

  @override
  String deskDevRenameDevice(String name) {
    return 'Zmień nazwę: $name';
  }

  @override
  String get deskDevPasteLead =>
      'Wklej zaproszenie, które pokazuje drugie urządzenie.';

  @override
  String get deskDevMakingCode => 'Tworzenie zaproszenia…';

  @override
  String get deskDevConnecting => 'Łączenie…';

  @override
  String get deskDevTheOther => 'Drugie urządzenie';

  @override
  String get deskDevOfferReceived =>
      'Odebrana na Twoim drugim urządzeniu? Połącz oba, aby oba pokazywały każdą płatność wraz ze szczegółami.';

  @override
  String devicesEndCancelled(String name) {
    return 'Anulowano na: $name';
  }

  @override
  String devicesEndFailed(String name) {
    return 'Nie powiodło się na: $name';
  }

  @override
  String devicesEndExpired(String name) {
    return 'Wygasło na: $name';
  }

  @override
  String devicesEndLineCancelled(String name) {
    return 'Urządzenie $name anulowało tę płatność. Nic nie zapłacono; kwotę można znów wydać.';
  }

  @override
  String devicesEndLineExpired(String name) {
    return 'Urządzenie $name nie dokończyło tej płatności na czas. Kwotę można znów wydać.';
  }

  @override
  String devicesWhyNotDelivered(String name) {
    return 'Urządzenie $name nie mogło jej dostarczyć odbiorcy. Kwotę można znów wydać.';
  }

  @override
  String get devicesWhyRefused =>
      'Nie dotarła do odbiorcy. Kwotę można znów wydać.';

  @override
  String get devicesWhyInputsSpent =>
      'Pieniądze, których użyła, zostały wcześniej wydane w innej płatności.';

  @override
  String devicesWhyOther(String name) {
    return 'Urządzenie $name nie mogło jej dokończyć. Kwotę można znów wydać.';
  }

  @override
  String devicesStatusInfo(String name) {
    return 'Ten status pochodzi z urządzenia $name. Ostateczne jest to, co potwierdzi sieć.';
  }

  @override
  String get syncHelpOtherDevice => 'Drugie urządzenie';

  @override
  String get syncHelpServer => 'Internet';

  @override
  String get syncHelpChain => 'Sieć';

  @override
  String get syncHelpStep1 => 'Na tym urządzeniu zostaje wykonana płatność.';

  @override
  String get syncHelpStep2 =>
      'Trafia zaszyfrowana na drugie urządzenie. Odczytać ją mogą tylko te dwa urządzenia.';

  @override
  String get syncHelpStep3 => 'Drugie urządzenie ją pokazuje.';

  @override
  String get syncHelpStep4 =>
      'Sieć ją potwierdza. Oba urządzenia pokazują ją jako potwierdzoną.';

  @override
  String get syncHelpDiagram =>
      'Jak działają połączone urządzenia: płatność wykonana na tym urządzeniu trafia zaszyfrowana na drugie urządzenie; drugie urządzenie ją pokazuje; sieć ją potwierdza.';

  @override
  String get syncHelpStatus => 'Stan na żywo';

  @override
  String get syncHelpPaused => 'Udostępnianie wstrzymane';

  @override
  String get deskSetAdvConfirmations => 'Potwierdzenia';

  @override
  String deskSetAdvConfirmationsHint(int byDefault, int min, int max) {
    return 'Ile bloków odebrana płatność czeka, zanim jej wyjścia będzie można wydać. Domyślnie $byDefault; dowolna liczba od $min do $max.';
  }

  @override
  String get deskSetAdvConfirmationsDefault => 'Domyślnie';

  @override
  String deskSetAdvConfirmationsReset(int count) {
    return 'Przywróć $count';
  }

  @override
  String get deskSetAdvConfirmationsFewer => 'Mniej potwierdzeń';

  @override
  String get deskSetAdvConfirmationsMore => 'Więcej potwierdzeń';

  @override
  String get deskSetAdvConfirmationsLowNote =>
      'Mniej potwierdzeń to szybciej, ale mniej bezpiecznie.';

  @override
  String get deskSetAdvConfirmationsNotSaved => 'Nie zmieniono potwierdzeń';

  @override
  String get deskSetPeersFirstSeenHint =>
      'Kiedy aplikacja w tej sesji pierwszy raz zobaczyła połączonego peera.';

  @override
  String deskAppFirstScanProgress(int percent) {
    return 'Skanowanie łańcucha · $percent %';
  }

  @override
  String deskAppFirstScanFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Znaleziono $countString wyjścia',
      many: 'Znaleziono $countString wyjść',
      few: 'Znaleziono $countString wyjścia',
      one: 'Znaleziono $countString wyjście',
    );
    return '$_temp0';
  }

  @override
  String get deskAppFirstScanShowLog => 'Pokaż log';

  @override
  String get deskAppFirstScanHideLog => 'Ukryj log';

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
    return '$hours godz.';
  }

  @override
  String get slPlainHttpTitle => 'Używać tego węzła bez szyfrowania?';

  @override
  String slPlainHttpBody(String host) {
    return 'Adres $host należy do współdzielonego zakresu adresów: prywatnego tailnetu (Tailscale) albo sieci dostawcy internetu. Przez nieszyfrowane http każdy w tej sieci może odczytać, o co portfel pyta ten węzeł. Dodaj go tylko wtedy, gdy adres jest w tailnecie, który kontrolujesz.';
  }

  @override
  String get slPlainHttpUse => 'Użyj tego węzła';

  @override
  String get deskOwnAccessOnPlain =>
      'Dodano · trafia do węzła bez szyfrowania (zwykłe http), do odczytania w tej sieci';

  @override
  String get slSwitchFirst => 'Najpierw przełącz';

  @override
  String get contactPaymentsNone => 'Jeszcze brak płatności z tym kontaktem.';

  @override
  String get contactPaymentsAll => 'Wszystkie płatności';

  @override
  String restoreWordsAllOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wszystkie $count słowa się zgadzają.',
      many: 'Wszystkie $count słów się zgadza.',
      few: 'Wszystkie $count słowa się zgadzają.',
      one: '$count słowo się zgadza.',
    );
    return '$_temp0';
  }

  @override
  String restoreWordsUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count słowa nie ma na liście.',
      many: '$count słów nie ma na liście.',
      few: '$count słów nie ma na liście.',
      one: '$count słowa nie ma na liście.',
    );
    return '$_temp0';
  }

  @override
  String restoreWordNumber(int position) {
    return 'Słowo $position';
  }

  @override
  String get deskActNoneUnderFilter => 'Brak wyników dla tego filtra';

  @override
  String get deskOvSendWaitsNode =>
      'Wysyłanie będzie znów możliwe, gdy węzeł odpowie.';

  @override
  String get deskSetRescanRecheck => 'Sprawdź';

  @override
  String get deskSetRescanRecheckAgain => 'Sprawdź ponownie';

  @override
  String contactsImportAddsAddress(String name, String method, String address) {
    return '$name dostaje adres $method: $address';
  }

  @override
  String get netStatusTurnOnHint =>
      'Wyłączone. Włącz w sekcji Ustawienia › Płatności.';

  @override
  String get netStatusTurnOnHintNet =>
      'Wyłączone. Włącz w sekcji Ustawienia › Sieć i prywatność.';

  @override
  String get deskErrMacKeychain =>
      'macOS nie pozwolił aplikacji odczytać jej zapisanych danych z pęku kluczy. Zamknij BT Wallet i otwórz go ponownie; jeśli macOS zapyta, wpisz hasło logowania do Maca i wybierz „Zawsze pozwalaj”.';

  @override
  String get deskUpdOpenDmg => 'Otwórz obraz dysku';

  @override
  String get deskUpdDmgHint =>
      'Aplikacja zamknie się i otworzy się obraz dysku: przeciągnij BT Wallet do folderu Aplikacje i zastąp starą wersję. Epic Cash Desktop, jeśli tam jest, przenieś do Kosza.';

  @override
  String get balanceSheetTitle => 'Salda';

  @override
  String pendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count w toku',
      many: '$count w toku',
      few: '$count w toku',
      one: '$count w toku',
    );
    return '$_temp0';
  }

  @override
  String get connectionsSheetTitle => 'Połączenia';

  @override
  String settingsFileSyntaxError(String file, int line) {
    return '$file, wiersz $line: tego wiersza nie da się odczytać. Obowiązują ostatnie poprawne ustawienia.';
  }

  @override
  String settingsFileNotText(String file, int line) {
    return '$file, wiersz $line: to nie tekst w cudzysłowie. Obowiązuje ostatnia poprawna wartość.';
  }

  @override
  String settingsFileNotNumber(String file, int line) {
    return '$file, wiersz $line: to nie liczba całkowita. Obowiązuje ostatnia poprawna wartość.';
  }

  @override
  String settingsFileNotSwitch(String file, int line) {
    return '$file, wiersz $line: to nie true ani false. Obowiązuje ostatnia poprawna wartość.';
  }

  @override
  String settingsFileNotList(String file, int line) {
    return '$file, wiersz $line: to nie lista. Obowiązuje ostatnia poprawna wartość.';
  }

  @override
  String settingsFileNotNodeAddress(String file, int line) {
    return '$file, wiersz $line: to nie adres węzła. Obowiązuje ostatnia poprawna wartość.';
  }

  @override
  String settingsFileNotEpicboxServer(String file, int line) {
    return '$file, wiersz $line: to nie serwer Epicbox. Obowiązuje ostatnia poprawna wartość.';
  }

  @override
  String settingsFileNotHostName(String file, int line) {
    return '$file, wiersz $line: to nie nazwa hosta. Obowiązuje ostatnia poprawna wartość.';
  }

  @override
  String settingsFileNotWebAddress(String file, int line) {
    return '$file, wiersz $line: to nie adres strony. Obowiązuje ostatnia poprawna wartość.';
  }

  @override
  String settingsFileNotOnion(String file, int line) {
    return '$file, wiersz $line: to nie adres onion. Obowiązuje ostatnia poprawna wartość.';
  }

  @override
  String settingsFileNotPort(String file, int line) {
    return '$file, wiersz $line: to nie numer portu. Obowiązuje ostatnia poprawna wartość.';
  }

  @override
  String settingsFileNotEpicboxAddress(String file, int line) {
    return '$file, wiersz $line: to nie adres Epicbox. Obowiązuje ostatnia poprawna wartość.';
  }

  @override
  String settingsFileUnknownKey(String file, int line, String key) {
    return '$file, wiersz $line: nieznany klucz $key, pominięty.';
  }

  @override
  String settingsFileConflict(String file, String key) {
    return 'Plik $file edytowano w tym samym czasie; zachowano jego wartość klucza $key.';
  }

  @override
  String settingsFileRecreated(String file) {
    return 'Brakowało pliku $file, utworzono go na nowo.';
  }

  @override
  String settingsFileWriteFailed(String file) {
    return 'Nie udało się zapisać pliku $file. Zmiana obowiązuje do zamknięcia aplikacji.';
  }

  @override
  String settingsFileReadFailed(String file) {
    return 'Nie udało się odczytać pliku $file. Obowiązują wbudowane ustawienia.';
  }

  @override
  String get deskSetBackupServersTitle => 'Użyć serwerów z tego pliku?';

  @override
  String get deskSetBackupServersBody =>
      'Jego listy węzłów i serwerów Epicbox różnią się od list tego komputera. Wszystkie portfele tutaj używają tych samych list.';

  @override
  String get deskSetBackupServersKeep => 'Z tego komputera';

  @override
  String get deskSetBackupServersUse => 'Z pliku';

  @override
  String get deskSlNoNodeTitle => 'Brak węzła';

  @override
  String get deskSlNoNodeText =>
      'Lista węzłów jest pusta. Dodaj węzeł, aby sprawdzać saldo i wysyłać.';

  @override
  String get deskSlNoEpicboxTitle => 'Brak serwera Epicbox';

  @override
  String get deskSlNoEpicboxText =>
      'Lista serwerów Epicbox jest pusta. Dodaj serwer, aby mieć adres Epicbox.';

  @override
  String get devicesOneOnly =>
      'Można połączyć jedno urządzenie. Aby połączyć inne, usuń obecne.';

  @override
  String txReceivedOnDevice(String device) {
    return 'Odebrano na: $device';
  }

  @override
  String txMovedToDevice(String device) {
    return 'Przeniesiono na: $device';
  }

  @override
  String txMovedFromDevice(String device) {
    return 'Przeniesiono z: $device';
  }

  @override
  String txMovedWithinDevice(String device) {
    return 'Przeniesiono w obrębie: $device';
  }

  @override
  String get txMovedAmount => 'Przeniesiono';

  @override
  String txSpokenReceivedOnDevice(String device, String amount) {
    return 'Odebrano na: $device, $amount';
  }

  @override
  String txDetailsDeviceIn(String device) {
    return 'Urządzenie $device odebrało tę płatność.';
  }

  @override
  String txReceivingOnDevice(String device) {
    return 'Odbierane na: $device';
  }

  @override
  String txDetailsDeviceReports(String device) {
    return 'Urządzenie $device odbiera tę płatność. Zostanie wliczona do salda, gdy sieć ją potwierdzi.';
  }

  @override
  String get deskOnbNodeAdvanced => 'Zaawansowane';

  @override
  String deskOnbNodePortsSub(String api, String p2p) {
    return 'API $api · P2P $p2p';
  }

  @override
  String get deskOnbNodeApiPort => 'Port API';

  @override
  String get deskOnbNodeP2pPort => 'Port P2P';

  @override
  String get deskOnbNodePortsWhy =>
      'Potrzebne tylko wtedy, gdy inny węzeł na tym komputerze lub w sieci używa tych portów.';

  @override
  String deskOnbNodePortRange(String min, String max) {
    return 'Liczba od $min do $max.';
  }

  @override
  String get deskOnbNodePortsSame => 'Oba porty muszą się różnić.';

  @override
  String deskOnbNodePortTaken(String port, String next) {
    return 'Port $port zajmuje inny program. Port $next jest wolny.';
  }

  @override
  String deskOnbNodePortUse(String port) {
    return 'Użyj $port';
  }

  @override
  String get deskSetLnodePorts => 'Porty';

  @override
  String get deskSetLnodePortsTitle => 'Porty węzła';

  @override
  String get deskSetLnodePortsDesc =>
      'Porty, na których nasłuchuje węzeł na tym komputerze. Zmień port tylko wtedy, gdy używa go już inny program.';

  @override
  String get deskSetLnodePortsRestart =>
      'Węzeł uruchomi się ponownie z nowymi portami.';

  @override
  String get deskSetLnodePortsSaved => 'Porty zapisane';

  @override
  String get deskSetLnodePortsRestarting => 'Węzeł uruchamia się ponownie.';

  @override
  String get deskSetLnodePortsNotSaved => 'Nie zapisano portów';

  @override
  String get deskKitInfoLabel => 'Więcej informacji';

  @override
  String get advModeNodeOnly => 'Tylko węzeł';

  @override
  String get advModeKillSwitch => 'Wyłącznik awaryjny';

  @override
  String get advModeStandardHintHere =>
      'Łączy się bezpośrednio. Wybierz tryb Tylko Tor, aby łączyć się przez Tor.';

  @override
  String get advModeStandardHintNoTor =>
      'Łączy się bezpośrednio z węzłem i usługami, których używasz.';

  @override
  String get advModeTorOnlyHint =>
      'Wszystko idzie przez Tor. Nic się nie łączy, dopóki Tor nie będzie gotowy.';

  @override
  String get advModeNodeOnlyHint =>
      'Łączy się tylko używany węzeł. Bezpośrednio · QR i Bezpośrednio · Plik działają.';

  @override
  String get advModeKillSwitchHint =>
      'Nic się nie łączy. Portfel działa offline z ostatnio znanym saldem, a płatności idą plikiem lub kodem QR.';

  @override
  String advModeConfirmTitle(String mode) {
    return 'Przełączyć na „$mode”?';
  }

  @override
  String advModeConfirmBody(int count, String mode) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count płatności czeka na odbiorcę przez Epicbox lub Link. Zostają wstrzymane i wznawiają się po wyjściu z trybu „$mode”. Nic nie jest anulowane.',
      many:
          '$count płatności czeka na odbiorcę przez Epicbox lub Link. Zostają wstrzymane i wznawiają się po wyjściu z trybu „$mode”. Nic nie jest anulowane.',
      few:
          '$count płatności czekają na odbiorcę przez Epicbox lub Link. Zostają wstrzymane i wznawiają się po wyjściu z trybu „$mode”. Nic nie jest anulowane.',
      one:
          '$count płatność czeka na odbiorcę przez Epicbox lub Link. Zostaje wstrzymana i wznawia się po wyjściu z trybu „$mode”. Nic nie jest anulowane.',
    );
    return '$_temp0';
  }

  @override
  String get advModeConfirmSwitch => 'Przełącz';

  @override
  String netMarkSemanticsDesk(String mode) {
    return 'Tryb połączenia: $mode. Pokazuje, co robi.';
  }

  @override
  String get netMarkLineTorOnly => 'Każde połączenie idzie przez Tor.';

  @override
  String get netMarkLineTorWaiting =>
      'Oczekiwanie na Tor. Nic się nie łączy, dopóki nie będzie gotowy.';

  @override
  String get netMarkLineNodeOnly =>
      'Tylko używany węzeł. Skrzynki, Epicbox, Link, aktualizacje i ceny są wyłączone.';

  @override
  String get netMarkLineKillSwitch =>
      'Nic się nie łączy. Saldo i historia pokazują ostatni znany stan.';

  @override
  String get netMarkChange => 'Zmień';

  @override
  String statusOffByMode(String mode) {
    return 'Wyłączone ($mode)';
  }

  @override
  String get statusOffByModeDetailNet =>
      'Wyłączone przez tryb połączenia. Zmień go w sekcji Ustawienia › Sieć i prywatność.';

  @override
  String get netBlockEpicboxNodeOnly =>
      'Tryb Tylko węzeł jest włączony: Epicbox jest wyłączony. Bezpośrednio · Płatność QR i Bezpośrednio · Przesyłanie pliku działają.';

  @override
  String get netBlockLinkNodeOnly =>
      'Tryb Tylko węzeł jest włączony: Link jest wyłączony. Bezpośrednio · Płatność QR i Bezpośrednio · Przesyłanie pliku działają.';

  @override
  String get netBlockSendKillSwitch =>
      'Wyłącznik awaryjny jest włączony: nic się nie łączy. Bezpośrednio · Płatność QR i Bezpośrednio · Przesyłanie pliku działają.';

  @override
  String get netBlockNodeOnly => 'Wyłączone w trybie Tylko węzeł.';

  @override
  String get netBlockKillSwitch =>
      'Wyłączone przy Wyłączniku awaryjnym: nic się nie łączy.';

  @override
  String get netBlockWaitingForTorLong =>
      'Oczekiwanie na Tor. Nic się nie łączy, dopóki nie będzie gotowy.';

  @override
  String receiveEpicboxOffMode(String mode) {
    return 'Skrzynki i Epicbox są wyłączone w trybie „$mode”.';
  }

  @override
  String receiveEpicboxOffModeBody(String mode) {
    return 'Płatności na ten adres czekają na serwerze i dotrą po wyjściu z trybu „$mode”.';
  }

  @override
  String receiveLinkOffMode(String mode) {
    return 'Odbieranie przez Link jest wyłączone w trybie „$mode”.';
  }

  @override
  String updatesOffMode(String mode) {
    return 'Sprawdzanie aktualizacji jest wyłączone w trybie „$mode”.';
  }

  @override
  String reportOffMode(String mode) {
    return 'Wyłączone w trybie „$mode”. Zapisz raport jako plik.';
  }

  @override
  String get recheckOffKill =>
      'Funkcja Sprawdź saldo wymaga węzła. Wyłączone przy Wyłączniku awaryjnym.';

  @override
  String get postFinishedOffKill =>
      'Wyłączone przy Wyłączniku awaryjnym: nic się tu nie łączy.';

  @override
  String get postFinishedOffTor =>
      'Oczekiwanie na Tor. Publikowanie wymaga węzła.';

  @override
  String get browserOffTorOnly =>
      'Otwiera się poza Torem. Zamiast tego skopiuj link.';

  @override
  String browserOffMode(String mode) {
    return 'Wyłączone w trybie „$mode”. Zamiast tego skopiuj link.';
  }

  @override
  String get netChangeLink => 'Zmień';

  @override
  String get lastKnownCaption => 'Ostatnio znane';

  @override
  String get lastKnownList => 'Ostatnio znane · Wyłącznik awaryjny';

  @override
  String lastKnownConfirming(String text) {
    return '$text · ostatnio znane';
  }

  @override
  String get coldNeedsOnlineCheck =>
      'Najpierw trzeba raz sprawdzić saldo online.';

  @override
  String get finalizeNotPostedTitle => 'Gotowa, nieopublikowana';

  @override
  String finalizeNotPostedBody(String amount) {
    return 'Płatność $amount jest gotowa. Wyłącznik awaryjny jest włączony, więc to urządzenie nie może jej opublikować: zapisz ją lub pokaż jako kod QR urządzeniu, które jest online.';
  }

  @override
  String get finishedSaveFile => 'Zapisz plik';

  @override
  String get finishedShowQr => 'Pokaż kod QR';

  @override
  String finishedSaved(String name) {
    return 'Zapisano $name';
  }

  @override
  String get finishedQrTitle => 'Gotowa płatność';

  @override
  String get finishedUnavailable =>
      'Ta wersja nie może jeszcze zapisać gotowej płatności.';

  @override
  String get finishedFailed => 'Nie udało się odczytać gotowej płatności.';

  @override
  String get txPostElsewhere => 'Do opublikowania gdzie indziej';

  @override
  String get txPostElsewhereKill =>
      'Gotowa przy Wyłączniku awaryjnym. Zapisz ją lub pokaż kod QR, a potem opublikuj z urządzenia, które jest online.';

  @override
  String get txPostElsewhereAfter =>
      'Gotowa przy Wyłączniku awaryjnym, jeszcze nie w łańcuchu. Opublikuj ją stąd albo poczekaj na urządzenie, które ją opublikowało.';

  @override
  String get txPostNow => 'Opublikuj teraz';

  @override
  String get txModeFinishedKill => 'Gotowa przy Wyłączniku awaryjnym';

  @override
  String get txModeRow => 'Tryb';

  @override
  String get postFinishedTitle => 'Opublikuj gotową płatność';

  @override
  String get postFinishedIntroOffline =>
      'Opublikuj płatność, którą inne urządzenie dokończyło bez połączenia.';

  @override
  String get postFinishedOpenFile => 'Otwórz plik';

  @override
  String get postFinishedScanQr => 'Zeskanuj kod';

  @override
  String get postFinishedPaste => 'Wklej';

  @override
  String get postFinishedChooseFile => 'Wybierz plik';

  @override
  String get postFinishedSummary => 'Gotowa płatność';

  @override
  String get postFinishedAmount => 'Kwota';

  @override
  String get postFinishedFee => 'Opłata';

  @override
  String get postFinishedKernel => 'Kernel';

  @override
  String get postFinishedNote =>
      'Publikacja wprowadza ją do sieci. Portfel, który ją utworzył, pokaże ją jako potwierdzaną, gdy zobaczy ją w łańcuchu.';

  @override
  String get postFinishedPost => 'Opublikuj';

  @override
  String get postFinishedPosting => 'Publikowanie…';

  @override
  String get postFinishedDone => 'Opublikowano';

  @override
  String get postFinishedDoneBody =>
      'Węzeł ją ma. Portfel, który ją utworzył, pokaże ją jako potwierdzaną, gdy zobaczy ją w łańcuchu.';

  @override
  String get postFinishedNotFinished =>
      'To nie jest gotowa płatność. Otwórz plik zapisany pod „Do opublikowania gdzie indziej” lub zeskanuj jego kod QR.';

  @override
  String get postFinishedFailed => 'Węzeł jej nie przyjął. Spróbuj ponownie.';

  @override
  String get postFinishedUnreachable => 'Węzeł nie odpowiada.';

  @override
  String deskFinNotPostedKillBody(String amount) {
    return 'Płatność $amount jest gotowa, ale Wyłącznik awaryjny jest włączony, więc ten komputer nie może jej opublikować. Zapisz ją lub skopiuj, a potem opublikuj z urządzenia online: Odbierz › Pliki płatności › Otwórz.';
  }

  @override
  String netMarkRowLabel(String mode) {
    return 'Tryb połączenia: $mode';
  }

  @override
  String get qrStatusFinishedHidden => 'Ukryty';

  @override
  String get qrStatusFinishedShowing =>
      'Oczekiwanie, aż urządzenie online zeskanuje kod.';

  @override
  String qrSemanticsFinished(String state) {
    return 'Kod QR gotowej płatności, $state';
  }

  @override
  String get qrHiddenBodyFinished =>
      'Pokaż go urządzeniu, które jest online. Ono opublikuje płatność; klucz nie jest potrzebny.';

  @override
  String get qrScanFinished => 'Skanuj gotową płatność';

  @override
  String get qrScanNotFinished => 'Ten kod nie jest gotową płatnością.';

  @override
  String get qrScanAimFinished => 'Skieruj aparat na kod na drugim urządzeniu.';

  @override
  String get cancelStoppedWaitingText =>
      'Monety znów można wydać. Płatność wciąż może przejść; jeśli tak, pokaże się jako zapłacona.';

  @override
  String get errorPaymentCancelledCoinsMoved =>
      'Ta płatność została anulowana, a jej monety już przeniesiono. Nie może już przejść.';

  @override
  String get errorPinKeyLost =>
      'Ten portfel otwiera się teraz frazą odzyskiwania. Dotknij „Nie pamiętasz PIN-u?” i przywróć go, razem z hasłem, jeśli je ustawiono.';

  @override
  String get errorKeystoreRefused =>
      'Urządzenie nie udostępniło klucza portfela. Odblokuj urządzenie jego własnym kodem PIN lub odciskiem palca, a potem spróbuj ponownie.';

  @override
  String get errorBiometricsChanged =>
      'Odciski palców lub twarz na tym urządzeniu się zmieniły. Odblokowanie biometryczne jest wyłączone; możesz je ponownie włączyć w Ustawieniach.';

  @override
  String get unlockTryAgain => 'Spróbuj ponownie';

  @override
  String get settingsChangePassphrase => 'Zmień hasło';

  @override
  String get passphraseLabel => 'Hasło';

  @override
  String passphraseChoose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Wybierz hasło o długości co najmniej $count znaku, nie same cyfry',
      many:
          'Wybierz hasło o długości co najmniej $count znaków, nie same cyfry',
      few: 'Wybierz hasło o długości co najmniej $count znaków, nie same cyfry',
      one: 'Wybierz hasło o długości co najmniej $count znaku, nie same cyfry',
    );
    return '$_temp0';
  }

  @override
  String get passphraseRepeat => 'Powtórz hasło';

  @override
  String get passphraseMismatch => 'Hasła się różnią';

  @override
  String get passphraseSet => 'Ustawiono hasło';

  @override
  String get passphraseSetBiometricsOff =>
      'Ustawiono hasło. Włącz odblokowanie biometryczne ponownie poniżej.';

  @override
  String get passphraseForgot => 'Nie pamiętasz hasła?';

  @override
  String get passphrasePromptTitle => 'Wpisz hasło';

  @override
  String get passphraseEnterCurrent => 'Wpisz obecne hasło';

  @override
  String get passphraseCurrentLabel => 'Obecne hasło';

  @override
  String get passphraseChooseTitle => 'Wybierz hasło';

  @override
  String passphraseRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Co najmniej $count znaku, nie same cyfry.',
      many: 'Co najmniej $count znaków, nie same cyfry.',
      few: 'Co najmniej $count znaki, nie same cyfry.',
      one: 'Co najmniej $count znak, nie same cyfry.',
    );
    return '$_temp0';
  }

  @override
  String passwordCharacterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count znaku',
      many: '$count znaków',
      few: '$count znaki',
      one: '$count znak',
    );
    return '$_temp0';
  }

  @override
  String get passwordCrackUnderMinute => 'poniżej minuty do złamania';

  @override
  String passwordCrackMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'około $count minuty do złamania',
      many: 'około $count minut do złamania',
      few: 'około $count minut do złamania',
      one: 'około $count minuty do złamania',
    );
    return '$_temp0';
  }

  @override
  String passwordCrackHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'około $count godziny do złamania',
      many: 'około $count godzin do złamania',
      few: 'około $count godzin do złamania',
      one: 'około $count godziny do złamania',
    );
    return '$_temp0';
  }

  @override
  String passwordCrackDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'około $count dnia do złamania',
      many: 'około $count dni do złamania',
      few: 'około $count dni do złamania',
      one: 'około $count dnia do złamania',
    );
    return '$_temp0';
  }

  @override
  String passwordCrackMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'około $count miesiąca do złamania',
      many: 'około $count miesięcy do złamania',
      few: 'około $count miesięcy do złamania',
      one: 'około $count miesiąca do złamania',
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
      other: 'około $countString roku do złamania',
      many: 'około $countString lat do złamania',
      few: 'około $countString lat do złamania',
      one: 'około $countString roku do złamania',
    );
    return '$_temp0';
  }

  @override
  String get passwordCrackOverThousandYears => 'ponad 1000 lat do złamania';

  @override
  String get passphraseUsePinInstead => 'Użyj PIN-u';

  @override
  String get passphraseUsePassphraseInstead => 'Użyj hasła';

  @override
  String get restoreReplacePassphraseReason =>
      'Wpisz hasło, aby zastąpić ten portfel. Przywrócony portfel zachowa to hasło.';

  @override
  String get backupPassphraseReason =>
      'Wpisz hasło, aby wyświetlić frazę odzyskiwania.';

  @override
  String sendQrPassphraseReason(String amount) {
    return 'Wpisz hasło, aby utworzyć kod płatności na $amount.';
  }

  @override
  String get settingsBiometricsPassphraseReason =>
      'Wpisz hasło, aby włączyć odblokowanie biometryczne.';

  @override
  String get settingsDeletePassphraseReason =>
      'Wpisz hasło, aby usunąć ten portfel.';

  @override
  String sendFilePassphraseReason(String amount) {
    return 'Wpisz hasło, aby utworzyć plik płatności na $amount.';
  }

  @override
  String get passphraseSetTitle => 'Ustaw hasło';

  @override
  String get deskSetReportFullDetails => 'Dołącz pełne szczegóły';

  @override
  String get deskSetReportPartFullDetails => 'Pełne szczegóły';

  @override
  String get deskSetReportFullDetailsInfo =>
      'Wysyła pełny dziennik aplikacji zamiast krótszego. Adresy pozostają skrócone, a kwoty są podawane jako przedziały; frazy odzyskiwania, klucze i hasła są usuwane. Sprawdź podgląd przed wysłaniem.';

  @override
  String get deskOutNoteWaitingRecipient => 'czeka na odbiorcę';

  @override
  String get deskSlotNotPosted => 'Płatność nieopublikowana';

  @override
  String get txOtherWalletMore => 'To nie Twoje urządzenie?';

  @override
  String get finalizeNotPostedHelp => 'Płacenie z Wyłącznika awaryjnego';

  @override
  String get deskActSearchHintFull => 'Notatka, kontakt, adres lub kwota';

  @override
  String deskSendHintNeedsMethod(String method) {
    return 'Sprawdzenie wymaga: $method';
  }

  @override
  String get deskSetAboutVersionLabel => 'Wersja';

  @override
  String get deskSetAboutNodeLabel => 'Węzeł';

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
      other: 'Potwierdzona, $confirmationsString potwierdzenia · blok $block.',
      many: 'Potwierdzona, $confirmationsString potwierdzeń · blok $block.',
      few: 'Potwierdzona, $confirmationsString potwierdzenia · blok $block.',
      one: 'Potwierdzona, $confirmationsString potwierdzenie · blok $block.',
    );
    return '$_temp0';
  }

  @override
  String deskKitNoAnswerSince(String time) {
    return 'Brak odpowiedzi od $time';
  }

  @override
  String get deskKitMoreInHelp => 'Więcej w Pomocy';

  @override
  String txDeviceStatusMadeOn(String device) {
    return 'Utworzona na urządzeniu $device.';
  }

  @override
  String txDeviceStatusHeld(String device) {
    return 'Urządzenie $device wykonuje tę płatność. Kwota jest tu odłożona, dopóki nie zostanie zrealizowana.';
  }

  @override
  String get undercoverTitle => 'Tylko Tor';

  @override
  String get undercoverHelp =>
      'Tylko Tor, od pierwszego połączenia. Każde połączenie idzie przez Tor; uruchamianie trwa dłużej.\n\nNic jeszcze się nie połączyło. To samo co Tryb połączenia › Tylko Tor; można to później wyłączyć w sekcji Ustawienia › Sieć i prywatność.';

  @override
  String get torWaitTitle => 'Łączenie przez Tor';

  @override
  String get torWaitLead =>
      'Pierwsze połączenie przez Tor może potrwać minutę.';

  @override
  String get torWaitBusy => 'Budowanie obwodu…';

  @override
  String get torWaitBlocked =>
      'Jeśli Tor jest u ciebie zablokowany, portfel nie połączy się, dopóki nie wyłączysz trybu Tylko Tor.';

  @override
  String get torWaitOff => 'Wyłącz tryb Tylko Tor';

  @override
  String get torWaitOffDone =>
      'Tryb Tylko Tor jest wyłączony. Łączenie bezpośrednio.';

  @override
  String get payArriving => 'Nadchodzi';

  @override
  String payConfirming(int count, int target) {
    return 'Potwierdzanie $count z $target';
  }

  @override
  String payConfirmingOf(int count, int target) {
    return 'Potwierdzanie $count z $target';
  }

  @override
  String paySigned(String name) {
    return 'Podpisano przez: $name';
  }

  @override
  String payArrivalFrom(String amount, String name) {
    return '$amount · nadawca: $name';
  }

  @override
  String get payOpen => 'Otwórz';

  @override
  String get payStarted => 'Rozpoczęto';

  @override
  String get payCopyDetails => 'Kopiuj szczegóły';

  @override
  String statusTip(String name, String state) {
    return '$name · $state';
  }

  @override
  String get statusStateBehind => 'Opóźniony';

  @override
  String get statusOpensDetails => 'Pokazuje szczegóły';

  @override
  String get statusNotChecked => 'Jeszcze nie sprawdzono';

  @override
  String get statusBoxListening => 'Połączono · czeka na płatności';

  @override
  String get statusBoxNotReachable => 'Nieosiągalny · próbuje dalej';

  @override
  String statusSwitchedNotice(String name) {
    return 'Teraz na serwerze $name. Nowy adres jest gotowy.';
  }

  @override
  String get statusShowNewAddress => 'Pokaż nowy adres';

  @override
  String statusPairNotice(String name) {
    return '$name prosi o sparowanie z tym portfelem.';
  }

  @override
  String statusQuietArriving(String amount) {
    return '+$amount nadchodzi';
  }

  @override
  String get payPosted => 'Opublikowano';

  @override
  String get deskUndercoverAbout => 'O trybie Tylko Tor';

  @override
  String get deskSendNothingLeaves =>
      'Nic nie wychodzi, dopóki nie naciśniesz „Wyślij”. Potem nie da się tego cofnąć.';

  @override
  String deskPayOnItsWayTo(String name) {
    return 'W drodze · odbiorca: $name';
  }

  @override
  String deskPayArrivingFrom(String name) {
    return 'Nadchodzi · nadawca: $name';
  }

  @override
  String deskPayStartedAt(String amount, String time) {
    return '$amount EPIC · rozpoczęto $time';
  }

  @override
  String get deskPayTileConfirming => 'Wciąż potwierdzane';

  @override
  String get deskPayTileMining => 'Świeże z kopania';

  @override
  String get deskPayTileAwaiting => 'Czeka na odpowiedź';

  @override
  String get deskPayTileLocked => 'Odłożone na wysyłki';

  @override
  String get deskPayMaturing => 'Świeże z kopania, jeszcze nie do wydania';

  @override
  String get deskStatusFailover => 'Automatyczna zmiana węzła';

  @override
  String get deskStatusOn => 'Włączone';

  @override
  String get deskStatusHeight => 'Wysokość';

  @override
  String get deskStatusVersion => 'Wersja';

  @override
  String get deskStatusRecheckHint =>
      'Jeśli kwota wygląda na błędną, portfel odczytuje łańcuch ponownie.';

  @override
  String get deskLastSessionFroze =>
      'Ostatnim razem aplikacja przestała odpowiadać. Wysłać log?';

  @override
  String get deskLastSessionClosed =>
      'Ostatnim razem aplikacja zamknęła się nieoczekiwanie. Wysłać log?';

  @override
  String get deskLastSessionSend => 'Wyślij';

  @override
  String get deskLastSessionNotNow => 'Nie teraz';

  @override
  String get deskLastSessionReportFroze => 'Aplikacja przestała odpowiadać.';

  @override
  String get deskLastSessionReportClosed =>
      'Aplikacja zamknęła się nieoczekiwanie.';

  @override
  String get deskLastSessionAttached => 'Z logiem z ostatniej sesji.';

  @override
  String get deskNodeEtaCalculating => 'Obliczanie pozostałego czasu…';

  @override
  String deskNodeEtaLeft(String time) {
    return 'zostało około $time';
  }

  @override
  String get deskNodeEtaMinute => 'minuty';

  @override
  String deskNodeEtaMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String deskNodeEtaHours(int hours) {
    return '$hours godz.';
  }

  @override
  String deskNodeEtaHoursMinutes(int hours, int minutes) {
    return '$hours godz. $minutes min';
  }

  @override
  String deskNodeSwitchConnecting(String host) {
    return 'Łączenie z węzłem $host…';
  }

  @override
  String get deskNodeSwitchStarting => 'Uruchamianie węzła lokalnego…';

  @override
  String get deskNodeSwitchStopping => 'Zatrzymywanie węzła lokalnego…';

  @override
  String get deskNodeSwitchStoppingWord => 'Zatrzymywanie';

  @override
  String get deskOnbFailedTitle => 'Nie ukończono';

  @override
  String deskOnbRestoreBadWords(String positions) {
    return 'Słowa $positions nie występują na liście słów.';
  }

  @override
  String get deskPayOnEpicbox => 'Na serwerze Epicbox';

  @override
  String get deskRailReceivingInternet => 'Odbiera · internet';

  @override
  String get deskRailReceivingLocal => 'Odbiera · lokalnie';

  @override
  String get deskOnbImportFoundLead =>
      'Przejdź dalej, aby wybrać portfele do dodania.';

  @override
  String get deskOnbForgotFailedTitle => 'Nie zmieniono hasła';

  @override
  String get deskOnbForgotFailedLead => 'Obecne hasło nadal otwiera portfel.';

  @override
  String get deskSetHelpSupportHead => 'Wsparcie';

  @override
  String deskKitPasswordRule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count znaku lub więcej',
      many: '$count znaków lub więcej',
      few: '$count znaki lub więcej',
      one: '$count znak lub więcej',
    );
    return '$_temp0';
  }

  @override
  String trustLineNotHeard(Object name, Object date) {
    return 'Portfel kontaktu $name nie odzywa się od $date.';
  }

  @override
  String get mailboxNotAnswered => 'Jeszcze bez odpowiedzi';

  @override
  String get mailboxNotPickedUp => 'Nieodebrana';

  @override
  String mailboxNeverPickedUp(Object name) {
    return '$name: portfel nigdy tego nie odebrał.';
  }

  @override
  String get mailboxResendTitle => 'Anuluj i wyślij na publiczny adres Epicbox';

  @override
  String get mailboxResendTitleShort => 'Anuluj i wyślij na publiczny adres';

  @override
  String mailboxResendBody(Object name) {
    return 'Oczekująca płatność zostaje anulowana, a ta sama kwota trafia jako zwykła płatność na publiczny adres Epicbox kontaktu $name. W Aktywności zostają dwa wiersze.';
  }

  @override
  String get mailboxResendAction => 'Anuluj i wyślij';

  @override
  String get mailboxKeepWaiting => 'Czekaj dalej';

  @override
  String get mailboxResent => 'Anulowano i wysłano na publiczny adres Epicbox.';

  @override
  String get torRelayCaption =>
      'Z włączonym Torem połączenie z serwerem Epicbox idzie przez Tor.';

  @override
  String get inviteLinkUnreadable => 'Nie można otworzyć tego linku.';

  @override
  String inviteLinkNoHandler(String feature) {
    return '$feature: wyłączone lub niedostępne w tym portfelu.';
  }

  @override
  String get linkShowMine => 'Pokaż kod QR';

  @override
  String get linkPasteAnother => 'Wklej inne zaproszenie';

  @override
  String linkLinkingWith(String name) {
    return 'Łączenie z urządzeniem $name…';
  }

  @override
  String linkLinkingSame(String name) {
    return 'Urządzenie $name pokazuje te same cztery obrazki. Nic nie trzeba wybierać.';
  }

  @override
  String linkFailFull(String name) {
    return 'Urządzenie $name jest już połączone z innym. Najpierw usuń tamto na urządzeniu $name.';
  }

  @override
  String get linkFailUpdate =>
      'Drugie urządzenie ma nowszą aplikację. Zaktualizuj tę i spróbuj ponownie.';

  @override
  String linkFailUpdateOther(String name) {
    return 'Urządzenie $name ma starszą aplikację. Zaktualizuj ją tam i spróbuj ponownie.';
  }

  @override
  String linkReplaceTitle(String name) {
    return 'Zastąpić urządzenie $name?';
  }

  @override
  String linkReplaceBody(String name) {
    return 'Nowe urządzenie prosi o połączenie. Połączone może być tylko jedno, więc urządzenie $name zostałoby usunięte.';
  }

  @override
  String get linkReplace => 'Zastąp';

  @override
  String linkKeep(String name) {
    return 'Zostaw urządzenie $name';
  }

  @override
  String devicesUpdateOther(String name) {
    return 'Zaktualizuj aplikację na urządzeniu $name, aby oba urządzenia nadal pokazywały każdą płatność.';
  }

  @override
  String devicesOffline(String name) {
    return 'Tryb Tylko węzeł lub Wyłącznik awaryjny jest włączony: urządzenie $name nie widzi płatności z tego urządzenia.';
  }

  @override
  String get devicesAbout => 'O połączonym urządzeniu';

  @override
  String offerLinkThird(String name) {
    return 'Urządzenie $name nie ma zapisu tej płatności. Trzecie urządzenie ma ten portfel. Połączyć można tylko dwa.';
  }

  @override
  String devicesForwardedInvoice(String name) {
    return 'Urządzenie $name odebrało prośbę o płatność. Zapłać tam.';
  }

  @override
  String get linkConfirmInvite =>
      'Połączyć to urządzenie z tym, które wysłało zaproszenie?';

  @override
  String get pairYourCode => 'Zaproszenie tego portfela';

  @override
  String get pairCodeCaption =>
      'Niech drugi portfel zeskanuje kod QR albo wyślij zaproszenie.';

  @override
  String pairCodeCaptionFor(String name) {
    return 'Niech $name zeskanuje kod QR albo wyślij zaproszenie.';
  }

  @override
  String pairSeenAsLine(String name) {
    return 'Widoczna nazwa: $name';
  }

  @override
  String get pairChange => 'Zmień';

  @override
  String get pairSeenAsField => 'Nazwa widoczna dla kontaktów';

  @override
  String get pairCopyLink => 'Kopiuj zaproszenie';

  @override
  String get pairHaveTheirCode => 'Masz zaproszenie?';

  @override
  String pairHaveNamesCode(String name) {
    return 'Masz zaproszenie od kontaktu $name?';
  }

  @override
  String get pairScan => 'Zeskanuj kod QR';

  @override
  String get pairPasteField => 'Wklej zaproszenie';

  @override
  String get pairNotACode => 'To nie zaproszenie do parowania.';

  @override
  String get pairWaitingAnswer => 'Oczekiwanie na odpowiedź…';

  @override
  String pairAnsweredFinishing(String name) {
    return 'Kontakt $name odpowiedział na zaproszenie. Oczekiwanie, aż portfel kontaktu $name dokończy.';
  }

  @override
  String get pairFinishCodeTitle => 'Potwierdzenie';

  @override
  String pairFinishCodeBody(String name) {
    return 'Wyślij to kontaktowi $name. Sprawdzanie słów otworzy się, gdy tamten portfel to odczyta.';
  }

  @override
  String get pairYourAnswerBody =>
      'Odeślij ją tą samą drogą, którą przyszło zaproszenie. Potem wklej to, co wróci.';

  @override
  String get pairPasteFinishField => 'Wklej potwierdzenie';

  @override
  String pairPairingWith(String name) {
    return 'Parowanie z kontaktem $name…';
  }

  @override
  String pairWaitingFor(String name) {
    return 'Oczekiwanie na portfel kontaktu $name';
  }

  @override
  String get pairAnsweredNotHeard =>
      'Odpowiedziano na zaproszenie · jeszcze bez wieści';

  @override
  String pairNotChecked(String name) {
    return 'Kontakt $name jeszcze nie sprawdził';
  }

  @override
  String get pairIsService => 'Serwis automatyczny.';

  @override
  String pairConfirmedToo(String name) {
    return 'Kontakt $name też potwierdził.';
  }

  @override
  String get pairEndedShort => 'Parowanie zakończone';

  @override
  String get pairEndedMismatch => 'Zgłoszono, że słowa się nie zgadzają.';

  @override
  String pairEndedPeerMismatch(String name) {
    return 'Kontakt $name zgłosił, że słowa się nie zgadzają.';
  }

  @override
  String pairEndedNeverFinished(String name) {
    return 'Portfel kontaktu $name nigdy nie dokończył.';
  }

  @override
  String get pairEndedRowPeerMismatch =>
      'Zgłoszono, że słowa się nie zgadzają.';

  @override
  String get pairEndedRowNeverFinished => 'Portfel nigdy nie dokończył.';

  @override
  String get pairEndedRowUnpaired => 'Usunięto parowanie.';

  @override
  String pairNoAnswerFrom(String name) {
    return 'Brak odpowiedzi od portfela kontaktu $name';
  }

  @override
  String get pairAgain => 'Paruj ponownie';

  @override
  String get pairAddressNotConfirmed =>
      'Adres niepotwierdzony przez parowanie.';

  @override
  String get pairHeldSend => 'Czeka na odbiorcę';

  @override
  String pairProvesOther(String name) {
    return 'Portfel kontaktu $name potwierdza inny adres';
  }

  @override
  String get pairUpdateAddress => 'Zaktualizuj adres kontaktu';

  @override
  String get pairDetach => 'Odłącz';

  @override
  String get pairCheckWords => 'Sprawdź słowa';

  @override
  String pairPairedWith(String name) {
    return 'Sparowano z kontaktem $name.';
  }

  @override
  String get pairEndedNotice =>
      'Parowanie zakończone. Sparuj ponownie z nowym zaproszeniem.';

  @override
  String get pairOtherWalletTitle => 'Ta odpowiedź przyszła z innego portfela.';

  @override
  String get pairOtherWalletBody => 'Nic nie zostało zapisane.';

  @override
  String get pairKindDiffersTitle => 'Ta odpowiedź nie pasuje do zaproszenia.';

  @override
  String get pairKindDiffersBody =>
      'Podaje inny rodzaj kontaktu niż zaproszenie. Nic nie zostało zapisane. Sparuj ponownie.';

  @override
  String pairInProgressTitle(String name) {
    return 'Parowanie z kontaktem $name trwa.';
  }

  @override
  String pairCrossedTitle(String name) {
    return 'Portfel kontaktu $name też zaczął parowanie. Oczekiwanie na jego odpowiedź.';
  }

  @override
  String get pairEndedBody =>
      'Nic nowego przez nie nie przechodzi. Usuń je albo sparuj ponownie z nowym zaproszeniem.';

  @override
  String get pairWaitingSendBody => 'Wyślij zamiast tego przez Epicbox.';

  @override
  String get pairNotFoundTitle => 'Żadne parowanie do tego nie pasuje.';

  @override
  String get trustWaiting => 'Oczekuje';

  @override
  String get trustEnded => 'Zakończone';

  @override
  String get trustNotAnswering => 'Brak odpowiedzi';

  @override
  String get contactNotAnsweringBody =>
      'Faktury i płatności mogą nie dotrzeć do tego kontaktu.';

  @override
  String get pairCancelPairingTitle => 'Anulować to parowanie?';

  @override
  String pairCancelPairingBody(String name) {
    return 'Portfel kontaktu $name dowie się o tym, jeśli odpowie późno. Nic nie zostaje zachowane.';
  }

  @override
  String get pairCancelPairing => 'Anuluj parowanie';

  @override
  String get helpPairRouteTitle => 'Płatności po sparowaniu';

  @override
  String helpPairRouteShort(String paired) {
    return 'Sparowanemu kontaktowi można zapłacić opcją $paired albo na publiczny adres Epicbox.';
  }

  @override
  String helpPairRouteP1(String paired) {
    return 'Po sparowaniu kontakt ma na ekranie [[Wyślij|Send]] dwie opcje: **$paired** i **Adres publiczny**. Domyślnie wybrana jest **$paired**, a płatność jest zapieczętowana: tylko ten kontakt może ją odczytać.';
  }

  @override
  String get helpPairRouteP2 =>
      'Płatności sparowane idą przez skrzynki. Parowanie proponuje serwer; portfel przyjmuje go tylko wtedy, gdy jest już na liście serwerów, a w przeciwnym razie pyta. Dla serwera płatność sparowana jest zaszyfrowaną wiadomością jak każda inna.';

  @override
  String helpPairRouteP3(String paired) {
    return 'Opcja **$paired** używa osobnych kluczy, a jej adres nie jest pokazywany. Fakturę może ci wysłać tylko sparowany kontakt.';
  }

  @override
  String helpPairRouteP4(String paired) {
    return 'Zamiast niej wybrany jest **Adres publiczny**, gdy: kontakt ostatnio odpowiedział z innej aplikacji portfela; od kontaktu od dawna nie było wieści; płatność z opcją **$paired** pozostała bez odpowiedzi; albo serwer kontaktu nie działa. Płatność, która pozostaje bez odpowiedzi, pokazuje **Anuluj i wyślij na publiczny adres Epicbox**. Portfel najpierw pyta.';
  }

  @override
  String get helpPairRouteP5 =>
      '**Pieczętuj pliki płatności** na stronie kontaktu szyfruje pliki wysyłane do tego kontaktu. Przełącznik dotyczy samych plików; nie zmienia adresu. Kontakt sparowany przez zaproszenie lub kod QR nie ma publicznego adresu Epicbox, chyba że dodasz go na ekranie [[Kontakty|Contacts]].';

  @override
  String get helpPairTwoWaysTitle => 'Dwa sposoby parowania';

  @override
  String get helpPairTwoWaysShort => 'Prośba do kontaktu albo zaproszenie.';

  @override
  String get helpPairTwoWaysP1 =>
      '**Parowanie z kontaktem.** Przy kontakcie, z którym masz już płatność przez Epicbox (wysłaną lub odebraną), przycisk „Sparuj” wysyła prośbę na ten adres. Portfel kontaktu pokazuje ją, gdy jest otwarty; odpowiada się jednym dotknięciem. Oba portfele kończą ze statusem Zweryfikowany bez porównywania słów: prośba i odpowiedź potwierdzają adres, który jest już w Kontaktach drugiej strony.';

  @override
  String get helpPairTwoWaysP2 =>
      '**Parowanie zaproszeniem.** Kontakty › Sparuj pokazuje zaproszenie tego portfela, ważne 7 dni. Drugi portfel skanuje je albo otwiera link; oba kończą przez skrzynkę, a potem porównują cztery słowa. Gdy po którejś stronie działa tryb Tylko węzeł, ten sam ekran przenosi odpowiedź i potwierdzenie ręcznie: Udostępnij i Wklej.';

  @override
  String get helpPairTwoWaysP3 =>
      'Prośba idzie tylko do portfela, który pokazał, że używa BT Wallet: oznaczona płatność między tymi dwoma adresami w ostatnich 30 dniach. Dla każdego innego przycisk „Sparuj” pokazuje zaproszenie tego portfela.';

  @override
  String get helpPairWhyTitle2 => 'Po co sprawdzać słowa';

  @override
  String get helpPairWhyShort2 =>
      'Porównajcie je osobiście, głosem albo wideo.';

  @override
  String get helpPairWhyP1b =>
      'Po parowaniu zaproszeniem oba portfele pokazują te same cztery obrazki i nazwy. Porównajcie je osobiście, głosem albo podczas wideorozmowy, nigdy na czacie, którym przyszło zaproszenie: kto mógł zmienić zaproszenie, mógł też zmienić ten czat.';

  @override
  String get helpPairWhyP2b =>
      '**Zgadzają się** oznacza kontakt jako Zweryfikowany; drugi portfel dowiaduje się o tym i pokazuje „też potwierdził”. **Nie zgadzają się** kończy parowanie po obu stronach i nic, co przez nie wysłano, nie zostaje dokończone. Wybranie tej opcji przez pomyłkę też je kończy: sparuj ponownie z nowym zaproszeniem.';

  @override
  String get helpPairWhyP3b =>
      'Zweryfikowany oznacza, że kontakt to portfel stojący za adresem w Kontaktach. Po prośbie między dwoma kontaktami status ustawia się bez porównywania słów, bo prośba i odpowiedź potwierdziły ten adres.';

  @override
  String get helpPairWhyP4b =>
      '„Potwierdzony” znaczy, że w ostatnich 30 dniach między tymi dwoma adresami Epicbox przeszła płatność oznaczona przez oba portfele. Kontakt, za który od tego czasu odpowiedziała inna aplikacja portfela, nie jest potwierdzony do następnej oznaczonej płatności.';

  @override
  String get pairStandingFootnote =>
      'Ważne 7 dni. Nowe zaproszenie pojawi się, gdy to zostanie użyte.';

  @override
  String get storeEncrypting => 'Szyfrowanie danych portfela…';

  @override
  String get storeRecordsPlain =>
      'Dane portfela na razie pozostają niezaszyfrowane. Aplikacja spróbuje ponownie następnym razem.';

  @override
  String get errorStoreWrongKey =>
      'Danych tego portfela nie udało się otworzyć tą frazą. Nic nie zostało zmienione.';

  @override
  String get contactsClosedTitle => 'Książka adresowa zamknięta';

  @override
  String get contactsClosedText =>
      'Otworzy się po odblokowaniu portfela, który z niej korzysta.';

  @override
  String get pairSeenAsHint => 'Opcjonalnie';

  @override
  String devicesNameWithCode(String name, String code) {
    return '$name $code';
  }

  @override
  String get deskSetDlgRemoveUnlockHintSecurity =>
      'Aby usunąć także jego pliki, odblokuj ten portfel i użyj opcji „Usuń portfel” w sekcji Ustawienia › Portfel.';

  @override
  String get deskRecvHttpTorHintNet =>
      'Aby zamiast tego mieć adres Tor, włącz Link · Tor w sekcji Ustawienia › Transakcje.';

  @override
  String get deskRecvTorIntroNet =>
      'Prosto z innego portfela przez Tor, gdy ten jest otwarty. Link · Tor ustawia się w sekcji Ustawienia › Transakcje.';

  @override
  String get deskRailOpenNetworkPrivacy => 'Otwórz Sieć i prywatność';

  @override
  String get deskSetSearchHint => 'Szukaj w ustawieniach';

  @override
  String get deskSetSearchKeyHint => 'Ctrl K';

  @override
  String get deskSetSearchClear => 'Wyczyść wyszukiwanie';

  @override
  String deskSetSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wyniku',
      many: '$count wyników',
      few: '$count wyniki',
      one: '$count wynik',
    );
    return '$_temp0';
  }

  @override
  String deskSetSearchFor(String query) {
    return 'dla „$query”';
  }

  @override
  String get deskSetSearchKeysMove => 'wybór';

  @override
  String get deskSetSearchKeysGo => 'przejdź do ustawienia';

  @override
  String get deskSetSearchKeysClear => 'wyczyść';

  @override
  String deskSetSearchMatches(String word) {
    return 'Pasuje do „$word”';
  }

  @override
  String get deskSetSearchHelpTopics => 'Tematy pomocy';

  @override
  String get deskSetSearchHidden => 'Ukryte tutaj';

  @override
  String get deskSetSearchHiddenLine =>
      'Pokazuje je inny widok lub przełącznik w Zaawansowanych';

  @override
  String get deskSetSearchTurnOn => 'Włącz';

  @override
  String get deskSetSearchOpen => 'Otwórz';

  @override
  String get deskSetSearchRead => 'Czytaj';

  @override
  String deskSetSearchNone(String query) {
    return 'Żadne ustawienie nie pasuje do „$query”.';
  }

  @override
  String get deskSetSearchTry => 'Spróbuj';

  @override
  String get deskSetSearchTryWords =>
      'hasło,tor,fraza,kopia,opłata,węzeł,blokada';

  @override
  String get deskSetSearchNoResults => 'Brak wyników';

  @override
  String get deskSetSearchResults => 'Wyniki wyszukiwania';

  @override
  String deskSetSearchFeatGate(String feature) {
    return 'Zaawansowane › $feature';
  }

  @override
  String deskSetSearchGateJoin(String first, String last) {
    return '$first i $last';
  }

  @override
  String deskSetSearchMore(int count, String gates) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opcji więcej · widoczne po włączeniu: $gates',
      many: '$count opcji więcej · widoczne po włączeniu: $gates',
      few: '$count opcje więcej · widoczne po włączeniu: $gates',
      one: '$count opcja więcej · widoczna po włączeniu: $gates',
    );
    return '$_temp0';
  }

  @override
  String deskSetSearchLess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ukryj $count dodatkowej opcji',
      many: 'Ukryj $count dodatkowych opcji',
      few: 'Ukryj $count dodatkowe opcje',
      one: 'Ukryj dodatkową opcję',
    );
    return '$_temp0';
  }

  @override
  String deskSetSearchFeatApplied(String feature) {
    return 'Zaawansowane › $feature: wł.';
  }

  @override
  String deskSetSearchFallbackFeat(String page, String feature) {
    return 'Strona $page pojawia się po włączeniu opcji Zaawansowane › $feature.';
  }

  @override
  String get deskSetSecWallet => 'Portfel';

  @override
  String get deskSetSecDevices => 'Połączone urządzenia';

  @override
  String get deskSetSecWallets => 'Portfele';

  @override
  String get deskSetSecFiles => 'Pliki i logi';

  @override
  String get deskSetNavApp => 'Aplikacja';

  @override
  String get deskSetNavComputer => 'Ten komputer';

  @override
  String get deskSetGrpBackup => 'Kopia zapasowa';

  @override
  String get deskSetGrpBalance => 'Saldo';

  @override
  String get deskSetGrpRemove => 'Usuwanie';

  @override
  String get deskSetGrpMethods => 'Metody';

  @override
  String get deskSetGrpSending => 'Wysyłanie';

  @override
  String get deskSetGrpReceiving => 'Odbieranie';

  @override
  String get deskSetGrpThisDevice => 'To urządzenie';

  @override
  String get deskSetGrpLinkedDevice => 'Połączone urządzenie';

  @override
  String get deskSetGrpSync => 'Udostępnianie';

  @override
  String get deskSetGrpConnection => 'Połączenie';

  @override
  String get deskSetGrpLocalNode => 'Węzeł na tym komputerze';

  @override
  String get deskSetGrpConnections => 'Połączenia';

  @override
  String get deskSetGrpServerStatus => 'Stan serwerów';

  @override
  String get deskSetGrpShowsMore => 'Pokazuje więcej';

  @override
  String get deskSetGrpOnComputer => 'Na tym komputerze';

  @override
  String get deskSetGrpAddWallet => 'Dodaj portfel';

  @override
  String get deskSetGrpFolders => 'Foldery';

  @override
  String get deskSetGrpLogs => 'Logi';

  @override
  String get deskSetGrpSupport => 'Wsparcie';

  @override
  String get deskSetGrpStartAgain => 'Od nowa';

  @override
  String get deskSetGrpLinks => 'Linki';

  @override
  String get deskSetRowNameHint => 'Widoczna tylko w tej aplikacji.';

  @override
  String get deskSetSynName => 'zmień nazwę, nazwa portfela, etykieta, nazwa';

  @override
  String get deskSetRowExportDataHint =>
      'Historia, kontakty, faktury i ustawienia w jednym zaszyfrowanym pliku.';

  @override
  String get deskSetRowExportDataInfo =>
      'Plik otworzy tylko portfel z tą frazą odzyskiwania. Same monety przywraca fraza odzyskiwania.';

  @override
  String get deskSetSynExportData =>
      'kopia, backup, zapisz, historia, kontakty, plik';

  @override
  String get deskSetRowImportDataHint =>
      'Przywraca historię, kontakty, faktury i ustawienia z eksportu.';

  @override
  String get deskSetSynImportData =>
      'przywróć, kopia, backup, historia, wczytaj';

  @override
  String get deskSetRowExportCsvHint =>
      'Zwykła tabela do arkusza kalkulacyjnego. Bez szyfrowania.';

  @override
  String get deskSetSynExportCsv =>
      'csv, excel, arkusz, podatek, historia, raport';

  @override
  String get deskSetRowRecheckGoHint =>
      'Ponownie odczytuje łańcuch w poszukiwaniu monet tego portfela.';

  @override
  String get deskSetSynRecheckGo =>
      'skanuj ponownie, skan, złe saldo, brakuje, resync, odśwież, napraw';

  @override
  String get deskSetRowDeleteWalletHint =>
      'Usuwa jego klucze i bazę danych z tego komputera.';

  @override
  String get deskSetSynDeleteWallet => 'usuń, skasuj, wymaż';

  @override
  String get deskSetSynRecheckFrom => 'początek, data, wysokość, blok';

  @override
  String get deskSetRowRecheckDropHint =>
      'Anuluje też niepotwierdzone płatności. Płatność w drodze może się wtedy nie udać.';

  @override
  String get deskSetSynRecheckDrop =>
      'niepotwierdzone, utknęła, anuluj, odblokuj';

  @override
  String get deskSetRowPhraseGoHint =>
      '24 słowa, które przywracają ten portfel.';

  @override
  String get deskSetSynPhraseGo =>
      'seed, fraza, mnemonik, słowa, kopia, sekret, przywróć, 24 słowa, klucz prywatny';

  @override
  String get deskSetRowPasswordHint => 'Odblokowuje ten portfel.';

  @override
  String get deskSetSynPassword => 'hasło, zmień hasło, odblokuj, pin';

  @override
  String get deskSetRowRememberedHint =>
      'Otwiera się przy starcie bez hasła. Wysyłka nadal o nie prosi.';

  @override
  String get deskSetSynRemembered =>
      'zapamiętaj, hasło, odblokuj, automatyczne odblokowanie, zapomnij';

  @override
  String get deskSetRowAutolockHint =>
      'Blokuje, gdy nie ma naciśnięć klawiszy ani ruchu myszy. Wszystkie portfele.';

  @override
  String get deskSetSynAutolock =>
      'blokada, czas, bezczynność, nieaktywność, blokada ekranu';

  @override
  String get deskSetRowEpicboxHint =>
      'Płać i odbieraj płatności starymi adresami Epicbox, przez serwer Epicbox.';

  @override
  String get deskSetSynEpicbox =>
      'relay, serwer, adres, odbiór, wysyłka, metoda';

  @override
  String get deskSetSynEpicboxRecv => 'nasłuch, przychodzące, odbiór';

  @override
  String get deskSetRowEpicboxServerHint => 'Część adresu tego portfela.';

  @override
  String get deskSetSynEpicboxServer => 'relay, serwer, host, adres';

  @override
  String get deskSetSynEpicboxStart => 'autostart, przy starcie';

  @override
  String get deskSetRowHttpHint =>
      'Portfel do portfela pod adresem internetowym, gdy oba są otwarte. Wszystkie portfele.';

  @override
  String get deskSetSynHttp => 'http, ip, port, bezpośrednio, nasłuch, metoda';

  @override
  String get deskSetSynHttpReach =>
      'internet, router, przekierowanie portu, publiczny';

  @override
  String get deskSetSynHttpPort => 'port, tcp';

  @override
  String get deskSetRowTorPayHint =>
      'Portfel do portfela pod adresem Tor tego portfela, gdy oba są otwarte. Wszystkie portfele.';

  @override
  String get deskSetRowTorPayInfo =>
      'Tor działa tylko po to, by wysyłać i odbierać płatności pod adresem Tor. Dla węzła, cen i aktualizacji obowiązuje ustawienie z sekcji Sieć i prywatność.';

  @override
  String get deskSetSynTorPay =>
      'tor, onion, ukryta usługa, prywatność, metoda';

  @override
  String get deskSetRowFileHint =>
      'Przez przekazanie pliku płatności. Sieć nie jest potrzebna. Wszystkie portfele.';

  @override
  String get deskSetSynFile =>
      'plik, offline, slate, plik tx, usb, metoda, ręcznie';

  @override
  String get deskSetRowDefaultMethodHint =>
      'Metoda, z którą otwiera się strona Wyślij. Wszystkie portfele.';

  @override
  String get deskSetSynDefaultMethod => 'wyślij, metoda, domyślna';

  @override
  String get deskSetRowStrategy => 'Wyjścia, które wydaje płatność';

  @override
  String get deskSetRowStrategyHint =>
      'Najmniejsze pokrywają kwotę; Wszystkie wydaje każde wyjście.';

  @override
  String get deskSetRowStrategyInfo =>
      'Więcej wydanych wyjść to wyższa opłata.';

  @override
  String get deskSetSynStrategy =>
      'opłata, opłaty, strategia, wybór monet, wejścia, utxo, wyjścia';

  @override
  String get deskSetRowSplitChangeHint =>
      'Reszta wraca jako maksymalnie 4 wyjścia, gdy zostało ich niewiele.';

  @override
  String get deskSetRowSplitChangeInfo =>
      'Tylko gdy płatność zostawiłaby mniej niż 3 wyjścia do wydania, a jej reszta to co najmniej 1 EPIC. Każde dodatkowe wyjście kosztuje 0,004 EPIC.';

  @override
  String get deskSetSynSplitChange => 'opłata, reszta, wyjścia, utxo, podział';

  @override
  String get deskSetRowConfirmationsHint =>
      'Ile bloków odebrana płatność czeka, zanim można ją wydać.';

  @override
  String get deskSetSynConfirmations =>
      'potwierdzenia, bloki, do wydania, zablokowane, oczekujące, czekaj';

  @override
  String get deskSetRowPairShopHint =>
      'Sparowany kontakt, któremu pozwolisz, może wysyłać temu portfelowi faktury.';

  @override
  String get deskSetSynPairShop =>
      'paruj, parowanie, faktura, sklep, giełda, sprzedawca';

  @override
  String get deskSetRowTimeToPayHint => 'Jak długo fakturę można opłacić.';

  @override
  String get deskSetSynTimeToPay => 'faktura, termin, wygasa, ważność';

  @override
  String get deskSetSynDeviceName => 'nazwa urządzenia, zmień nazwę';

  @override
  String get deskSetRowLinkDeviceHint =>
      'Używaj tego portfela na dwóch urządzeniach. Płać z dowolnego z nich; oba pokazują każdą płatność.';

  @override
  String get deskSetRowLinkDeviceInfo =>
      'Oba urządzenia potrzebują tego samego portfela, skonfigurowanego z tą samą frazą odzyskiwania. Można połączyć jedno inne urządzenie.';

  @override
  String get deskSetSynLinkDevice =>
      'połącz urządzenie, paruj telefon, drugie urządzenie, telefon, synchronizacja, komórka, wiele urządzeń';

  @override
  String get deskSetRowPauseSyncHint =>
      'Nowe płatności na razie nie pokazują się na drugim urządzeniu.';

  @override
  String get deskSetSynPauseSync =>
      'synchronizacja, sync, pauza, połączone, udostępnianie';

  @override
  String get deskSetSynTheme =>
      'tryb ciemny, tryb jasny, kolor, noc, dark mode';

  @override
  String get deskSetSynLanguage =>
      'język, tłumaczenie, polski, english, deutsch';

  @override
  String get deskSetRowScaleHint => 'Tekst i kontrolki, większe lub mniejsze.';

  @override
  String get deskSetSynScale =>
      'powiększenie, zoom, rozmiar, rozmiar czcionki, większe, mniejsze, dpi';

  @override
  String get deskSetRowHideAmountsHint => 'Kropki zamiast sald i kwot.';

  @override
  String get deskSetSynHideAmounts =>
      'prywatność, ukryj saldo, maskuj, udostępnianie ekranu, stream';

  @override
  String get deskSetRowNodeServerHint =>
      'Odczytuje łańcuch i wysyła transakcje tego portfela.';

  @override
  String get deskSetSynNodeServer => 'węzeł, node, serwer, host, rpc, api, url';

  @override
  String get deskSetRowFailover => 'Automatyczna zmiana węzła';

  @override
  String get deskSetRowFailoverHint =>
      'Gdy węzeł przestaje odpowiadać, portfel używa następnego działającego.';

  @override
  String get deskSetSynFailover => 'failover, zapasowy, automatycznie';

  @override
  String get deskSetRowMyNodeHint =>
      'Pyta sam węzeł o jego stan i daje dostęp właściciela.';

  @override
  String get deskSetSynMyNode =>
      'własny węzeł, mój węzeł, self-hosted, właściciel, api secret';

  @override
  String get deskSetRowLocalNode => 'Węzeł na tym komputerze';

  @override
  String get deskSetRowLocalNodeHint =>
      'Uruchamia tutaj własny węzeł. Kilka gigabajtów na dysku.';

  @override
  String get deskSetSynLocalNode =>
      'lokalny węzeł, wbudowany węzeł, pełny węzeł, uruchom węzeł, synchronizuj łańcuch';

  @override
  String get deskSetRowLocalStartHint =>
      'Utrzymuje synchronizację węzła, gdy aplikacja jest otwarta.';

  @override
  String get deskSetSynLocalStart => 'autostart, lokalny węzeł';

  @override
  String get deskSetRowNetMode => 'Tryb połączenia';

  @override
  String get deskSetSynNetMode =>
      'tylko tor, incognito, undercover, offline, kill switch, wyłącznik awaryjny, tylko węzeł, vpn, ip, prywatność, tryb samolotowy';

  @override
  String get deskSetRowStatusSiteHint =>
      'Pokazuje, które węzły i serwery Epicbox są dostępne.';

  @override
  String get deskSetSynStatusSite => 'stan, status, dostępność, monitor';

  @override
  String get deskSetRowAdvOutputsHint =>
      'Strona Wyjścia: monety, z których składa się saldo.';

  @override
  String get deskSetSynAdvOutputs => 'utxo, monety, wyjścia, podział, scalanie';

  @override
  String get deskSetRowAdvTechHint =>
      'Kernel, ID slate i commitmenty przy każdej transakcji.';

  @override
  String get deskSetSynAdvTech => 'kernel, slate, commitment, id tx, szczegóły';

  @override
  String get deskSetRowAdvSendoptsHint =>
      'Wybór wyjść i reszty na stronie Wyślij i w sekcji Transakcje.';

  @override
  String get deskSetSynAdvSendopts => 'opłata, kontrola monet, wyjścia, reszta';

  @override
  String get deskSetRowAdvServersHint =>
      'Hosty, opóźnienie, wersja i wysokość na listach serwerów.';

  @override
  String get deskSetSynAdvServers => 'opóźnienie, ping, wysokość, wersja, host';

  @override
  String get deskSetRowAdvHeightHint =>
      'Opcje „Skąd zacząć” i „Usuń niepotwierdzone” w funkcji Sprawdź saldo.';

  @override
  String get deskSetSynAdvHeight => 'skanuj ponownie, wysokość, blok';

  @override
  String get deskSetRowAdvLocalHint =>
      'Węzeł na tym komputerze, w sekcji Węzeł.';

  @override
  String get deskSetSynAdvLocal => 'pełny węzeł, lokalny węzeł';

  @override
  String get deskSetRowAdvLogsHint =>
      'Poziom logów i pliki logów w sekcji Pliki i logi.';

  @override
  String get deskSetSynAdvLogs => 'log, logi, debug, diagnostyka';

  @override
  String get deskSetRowWalletRows => 'Lista portfeli';

  @override
  String get deskSetRowWalletRowsHint =>
      'Portfele na tym komputerze; otwórz lub usuń wybrany.';

  @override
  String get deskSetSynWalletRows =>
      'portfele, zmień portfel, inny portfel, lista';

  @override
  String get deskSetRowCreateWalletHint =>
      'Nowy portfel z nową frazą odzyskiwania.';

  @override
  String get deskSetSynCreateWallet => 'nowy portfel, dodaj portfel';

  @override
  String get deskSetRowImportWalletsHint =>
      'Ze starszego Epic Wallet lub z folderu.';

  @override
  String get deskSetSynImportWallets =>
      'migracja, stary portfel, electron, portfel gui, folder';

  @override
  String get deskSetRowRestoreWalletHint => 'Z 24-słowowej frazy odzyskiwania.';

  @override
  String get deskSetSynRestoreWallet =>
      'seed, odzyskaj, przywróć, mnemonik, fraza';

  @override
  String get deskSetRowWalletFolderHint =>
      'Klucze i baza danych tego portfela.';

  @override
  String get deskSetSynWalletFolder =>
      'folder danych, katalog, ścieżka, pliki, lokalizacja';

  @override
  String get deskSetRowAppFilesHint => 'settings.toml i log.';

  @override
  String get deskSetSynAppFiles =>
      'plik ustawień, settings.toml, konfiguracja, toml, katalog';

  @override
  String get deskSetRowLogLevelHint =>
      'Szczegółowy zachowuje więcej linii; raporty pomijają adresy.';

  @override
  String get deskSetSynLogLevel => 'log, debug, szczegółowy';

  @override
  String get deskSetRowLogFilesHint => 'Wyczyść pliki logów lub otwórz folder.';

  @override
  String get deskSetSynLogFiles => 'log, wyczyść logi, usuń logi';

  @override
  String get deskSetRowReportHint =>
      'Opisz, co poszło nie tak; można dołączyć oczyszczony log aplikacji.';

  @override
  String get deskSetSynReport =>
      'błąd, bug, problem, wsparcie, awaria, zgłoszenie';

  @override
  String get deskSetSynTour => 'przewodnik, samouczek, wprowadzenie, tour';

  @override
  String get deskSetRowSetup => 'Powtórz konfigurację';

  @override
  String get deskSetRowSetupHint => 'Węzeł i odbieranie, krok po kroku.';

  @override
  String get deskSetSynSetup =>
      'konfiguracja, kreator, asystent, skonfiguruj ponownie';

  @override
  String get deskSetRowUpdatesHint => 'Sprawdza, czy jest nowa wersja.';

  @override
  String get deskSetSynUpdates =>
      'aktualizacja, nowa wersja, pobierz, wydanie, update';

  @override
  String get deskSetRowWebsite => 'Strona internetowa';

  @override
  String get deskSetSynWebsite => 'strona, witryna, www, epic cash';

  @override
  String get deskSetSynSource =>
      'github, kod, kod źródłowy, open source, repozytorium';

  @override
  String get deskSetSynPrivacyPolicy => 'prywatność, polityka, rodo, dane';

  @override
  String get deskSetAcctBackup => 'Kopia zapasowa';

  @override
  String get deskSetAcctBalance => 'Saldo';

  @override
  String get deskSetAcctRemove => 'Usuwanie';

  @override
  String get deskSetFrameBack => 'Portfel';

  @override
  String get deskSetFrameBackTip => 'Wróć do portfela (Esc)';

  @override
  String deskSetFrameBackTo(String page) {
    return 'Wróć do: $page';
  }

  @override
  String get deskSetFrameEscKey => 'Esc';

  @override
  String get deskSetFrameEscHint => 'powrót do portfela';

  @override
  String get deskSetFrameExperiment => 'Eksperyment';

  @override
  String get deskSetHelpReportButton => 'Zgłoś…';

  @override
  String get deskSetHelpSetupAgain => 'Powtórz konfigurację';

  @override
  String get deskSetHelpSetupHint => 'Węzeł i odbieranie, krok po kroku.';

  @override
  String get deskSetHelpStartAgain => 'Od nowa';

  @override
  String get deskSetHelpTourStart => 'Rozpocznij przewodnik';

  @override
  String get deskSetFilesFolders => 'Foldery';

  @override
  String get deskSetNodeConnection => 'Połączenie';

  @override
  String get deskSetNodeFailover => 'Automatyczna zmiana węzła';

  @override
  String get deskSetNodeStatus => 'Stan';

  @override
  String get deskSetPrivTorAll => 'Tor dla wszystkich połączeń';

  @override
  String get deskSetPrivServerStatus => 'Stan serwerów';

  @override
  String get deskSetPrivMode => 'Tryb połączenia';

  @override
  String get deskSetTxSending => 'Wysyłanie';

  @override
  String get deskSetTxTorPayHint =>
      'Tor działa tylko po to, by wysyłać i odbierać płatności pod adresem Tor. Dla węzła, cen i aktualizacji obowiązuje ustawienie z sekcji Sieć i prywatność. Wszystkie portfele.';

  @override
  String get deskSetWalletsOnComputer => 'Na tym komputerze';

  @override
  String get deskSetSearchKeyEnter => 'Enter';

  @override
  String get deskSetSearchKeyEsc => 'Esc';

  @override
  String get deskTorPayOff => 'Wyłączone';

  @override
  String get deskTorPayStarting => 'Uruchamianie Tora · tylko dla płatności';

  @override
  String get deskTorPayReady => 'Odbiera';

  @override
  String deskTorPayBlockedNodeOnly(String mode) {
    return 'Wyłączone w trybie $mode: łączy się tylko węzeł.';
  }

  @override
  String deskTorPayBlockedKill(String mode) {
    return 'Wyłączone w trybie $mode: nic się nie łączy.';
  }

  @override
  String get deskTorPayFailed => 'Tor się nie połączył.';

  @override
  String deskTorPayFailedWhy(String problem) {
    return 'Tor się nie połączył: $problem.';
  }

  @override
  String get deskTorPayRestOn =>
      'Tor dla każdego połączenia: włączony (Sieć i prywatność).';

  @override
  String get deskTorPayRestOff =>
      'Tor dla każdego połączenia: wyłączony (Sieć i prywatność).';

  @override
  String get deskRailTorForPayments => 'Dla płatności';

  @override
  String get deskBarKeySearch =>
      'Pole na stronie Start; w Ustawieniach wyszukiwarka';

  @override
  String get deskBarKeySearchHere => 'Szukaj, gdy otwarte są Ustawienia';

  @override
  String get deskHttpLocalTitle => 'Sieć lokalna';

  @override
  String get deskHttpLocalSwitch => 'Odbieraj w sieci lokalnej';

  @override
  String get deskHttpPublicTitle => 'Internet';

  @override
  String deskHttpPublicNote(String port) {
    return 'Dla portfeli w internecie. Router musi przekierować port $port na ten komputer.';
  }

  @override
  String deskKitMethodHttpNotReachable(String port) {
    return 'tylko w sieci lokalnej. Aby odbierać płatności z internetu, router musi przekierować port $port na ten komputer.';
  }

  @override
  String get sendRouteLinkHttps => 'Link · HTTPS';

  @override
  String get sendRouteThisPhone => 'To urządzenie';

  @override
  String get sendRouteThisComputer => 'Ten komputer';

  @override
  String get sendRouteYourNetwork => 'Sieć lokalna';

  @override
  String get sendRouteOverTor => 'Przez Tor';

  @override
  String get sendRouteTorStarts => 'Tor uruchomi się przy wysyłaniu.';

  @override
  String get sendRouteChange => 'Zmień';

  @override
  String sendRouteAddressesOf(String name) {
    return 'Adresy kontaktu $name';
  }

  @override
  String sendRouteSemantics(String method, String host) {
    return 'Wysyła metodą $method na adres $host';
  }

  @override
  String get sendHeldKillSwitch =>
      'Wyłącznik awaryjny jest włączony. Nic się nie łączy.';

  @override
  String get sendHeldNodeOnly =>
      'Tryb Tylko węzeł jest włączony. Łączy się tylko węzeł.';

  @override
  String get sendHeldTorOnly =>
      'Tryb Tylko Tor jest włączony. Zwykłe http:// nie może iść przez Tor.';

  @override
  String get sendHeldTorOn =>
      'Tor jest włączony. Zwykłe http:// nie może iść przez Tor.';

  @override
  String get sendHeldFixKillSwitch => 'Wyłącz Wyłącznik awaryjny';

  @override
  String get sendHeldFixNodeOnly => 'Wyłącz tryb Tylko węzeł';

  @override
  String get sendHeldFixTorOnly => 'Wyłącz tryb Tylko Tor';

  @override
  String get sendHeldByKillSwitch =>
      'Wyłączony, gdy Wyłącznik awaryjny jest włączony';

  @override
  String get sendHeldByNodeOnly =>
      'Wyłączony, gdy tryb Tylko węzeł jest włączony';

  @override
  String get sendHeldByTorOnly => 'Wyłączony, gdy tryb Tylko Tor jest włączony';

  @override
  String get sendHeldWhileTorOn => 'Wyłączony, gdy Tor jest włączony';

  @override
  String get sendHeldModeNormal => 'Tryb połączenia: Wszystkie połączenia.';

  @override
  String get sendHeldTorIsOff => 'Tor jest wyłączony.';

  @override
  String get sendNoAddress => 'Nie masz adresu?';

  @override
  String get sendWithoutConnection => 'Bez połączenia:';

  @override
  String get sendPayInPerson => 'Zapłać osobiście';

  @override
  String get sendPayByFile => 'Zapłać plikiem';

  @override
  String get sendIsSlateText => 'To jest tekst płatności, a nie adres.';

  @override
  String get sendOpenSlateText => 'Otwórz';

  @override
  String get sendSendsTo => 'Wysyła do';

  @override
  String get sendProblemNotAddress =>
      'To nie jest adres i żaden kontakt nie ma tej nazwy.';

  @override
  String get sendProblemOtherScheme =>
      'Ten portfel nie może zapłacić na taki adres.';

  @override
  String get sendProblemIncomplete => 'Ten adres wygląda na niepełny.';

  @override
  String get sendProblemOnion =>
      'To nie jest pełny adres Tor. Skopiuj go ponownie od odbiorcy.';

  @override
  String get sendProblemPort => 'Port musi mieć wartość od 1 do 65535.';

  @override
  String get sendProblemCredentials =>
      'Nie można zapłacić na adres zawierający nazwę użytkownika.';

  @override
  String get sendProblemCharacters =>
      'Ten adres zawiera znaki, których adres nie może mieć.';

  @override
  String get sendProblemTooLong => 'Ten adres jest za długi.';

  @override
  String get sendProblemOwn => 'To własny adres tego portfela.';

  @override
  String get sendReachChecking => 'Sprawdzanie…';

  @override
  String sendReachNone(String host) {
    return 'Pod adresem $host nie odpowiada żaden portfel.';
  }

  @override
  String sendReachNotWallet(String host) {
    return 'Pod adresem $host coś odpowiada, ale nie jest to portfel Epic.';
  }

  @override
  String get sendReachTheirOnion => 'Tor odbiorcy';

  @override
  String get sendReachOpenFirst =>
      'Portfel odbiorcy musi być otwarty, aby odebrać płatność.';

  @override
  String get sendReachCheckAddress => 'Potwierdź adres u odbiorcy.';

  @override
  String get sendReachTryAgain => 'Spróbuj ponownie';

  @override
  String get sendFactVia => 'Przez';

  @override
  String get sendFactHost => 'Host';

  @override
  String get sendFactConnection => 'Połączenie';

  @override
  String get sendFactNotEncrypted => 'Bez szyfrowania · http://';

  @override
  String get sendFactTor => 'Tor';

  @override
  String get sendFactTorStarts => 'Uruchomi się przy wysyłaniu';

  @override
  String get sendFactOffline => 'Portfel odbiorcy może być offline.';

  @override
  String get sendFactOnline => 'Portfel odbiorcy musi być otwarty.';

  @override
  String get deskTfOpenTitle => 'Otwórz pliki płatności';

  @override
  String get deskTfOpenText =>
      'Wybierz jeden plik lub kilka. Portfel odczyta każdy z nich i podpisze go, dokończy lub opublikuje.';

  @override
  String get deskTfPickTitle => 'Pliki płatności';

  @override
  String get deskTfResults => 'Otwarte pliki';

  @override
  String get deskTfWorking => 'Przetwarzanie…';

  @override
  String deskTfSigned(String path) {
    return 'Podpisano. Odpowiedź zapisano w $path';
  }

  @override
  String get deskTfAlreadyPosted => 'Już opublikowana';

  @override
  String deskTfInvoice(String amount) {
    return 'Faktura na $amount. Sprawdź ją, aby zapłacić.';
  }

  @override
  String get deskTfReview => 'Sprawdź';

  @override
  String get deskTfCreate => 'Utwórz plik płatności';

  @override
  String get deskTfDropHint => 'Albo upuść pliki tutaj.';

  @override
  String get deskSaToAddress => 'Wyślij na adres';

  @override
  String deskSaToContactSem(String name) {
    return 'Do: $name';
  }

  @override
  String get netModesTitle => 'Tryby połączenia';

  @override
  String get netModesAbout => 'O trybach połączenia';

  @override
  String get netModesGroup => 'Tryb połączenia';

  @override
  String get netModesTag => '[NET]';

  @override
  String get netModesTopology => 'Topologia';

  @override
  String get netModesDevice => 'Urządzenie';

  @override
  String get netModesDeviceSub => 'ten portfel';

  @override
  String get netModesTorSub => 'wbudowany';

  @override
  String get netModesEpicboxSub => 'serwer';

  @override
  String get netModesNode => 'Węzeł';

  @override
  String get netModesNodeSub => 'używany węzeł';

  @override
  String get netModesNetwork => 'Sieć';

  @override
  String get netModesNetworkSub => 'peery';

  @override
  String get netModesPostElsewhere => 'Opublikuj gdzie indziej';

  @override
  String get netModesLeaves => 'Opuszcza urządzenie';

  @override
  String get netModesDirect => 'Bezpośrednio';

  @override
  String get netModesViaTor => 'Przez Tor';

  @override
  String get netModesOptional => 'Opcjonalnie';

  @override
  String get netModesAllTraffic => 'Cały ruch';

  @override
  String get netModesOff => 'Wyłączone';

  @override
  String get netModesYes => 'Tak';

  @override
  String get netModesNo => 'Nie';

  @override
  String get netModesDescStandard =>
      'Łączy się bezpośrednio z węzłem, skrzynkami, serwerem Epicbox i usługami, z których korzystasz. Gdy Tor jest włączony, płatności idą przez Tor.';

  @override
  String get netModesDescNodeOnly =>
      'Łączy się tylko używany węzeł; gdy Tor jest włączony, przez Tor. Skrzynki, Epicbox, Link, połączone urządzenia oraz sprawdzanie cen i aktualizacji są wyłączone.';

  @override
  String get netModesDescNodeOnlyNoTor =>
      'Łączy się tylko używany węzeł. Skrzynki, Epicbox, Link, połączone urządzenia oraz sprawdzanie cen i aktualizacji są wyłączone.';

  @override
  String get netModesDescKillSwitch =>
      'Nic się nie łączy, nawet węzeł. Płatności są tworzone i dokańczane offline, a potem publikowane z urządzenia, które jest online.';

  @override
  String netModesLiveLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktywnego połączenia',
      many: '$count aktywnych połączeń',
      few: '$count aktywne połączenia',
      one: '$count aktywne połączenie',
    );
    return '$_temp0';
  }

  @override
  String netModesDiagramLabel(String mode, String description) {
    return 'Topologia sieci, tryb $mode: $description';
  }

  @override
  String get netModesModeTag => '[Tryb]';

  @override
  String get deskOldAppTitle => 'Znaleziono starą aplikację';

  @override
  String deskOldAppBody(String app, String folder) {
    return 'Aplikacja $app nadal jest w folderze $folder.';
  }

  @override
  String get deskOldAppTrash => 'Przenieś do Kosza';

  @override
  String get deskOldAppKeep => 'Zachowaj';

  @override
  String deskOldAppTrashed(String app) {
    return 'Aplikację $app przeniesiono do Kosza';
  }

  @override
  String deskOldAppNotTrashed(String app) {
    return 'Nie udało się przenieść aplikacji $app do Kosza';
  }

  @override
  String deskOvInflightMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kolejnej płatności w toku',
      many: '$count kolejnych płatności w toku',
      few: '$count kolejne płatności w toku',
      one: '$count kolejna płatność w toku',
    );
    return '$_temp0';
  }

  @override
  String get deskOvInflightView => 'Zobacz';

  @override
  String get deskNoTorSetSynNetMode =>
      'offline, kill switch, tylko węzeł, vpn, ip, prywatność, tryb samolotowy';

  @override
  String get deskNoTorSetSearchTryWords =>
      'hasło,prywatność,fraza,kopia,opłata,węzeł,blokada';

  @override
  String get deskKitReachDismiss => 'Ukryj';

  @override
  String deskErrKeyMissing(String name) {
    return 'Pliki portfela $name są na tym komputerze, ale klucza, który je otwiera, brakuje w bezpiecznym magazynie (na Macu w pęku kluczy). Wpisz frazę odzyskiwania portfela, aby otworzyć go ponownie; historia zostaje.';
  }

  @override
  String get deskOnbUnlockUsePhrase => 'Wpisz frazę odzyskiwania';

  @override
  String get pairSeenAsNone => 'Brak widocznej nazwy';

  @override
  String get pairSeenAsAdd => 'Dodaj nazwę';

  @override
  String get pairSeenAsOptional => 'Zostaw puste, aby sparować bez nazwy.';

  @override
  String get pairUnnamed => 'Portfel bez nazwy';

  @override
  String pairDefaultLabel(int n) {
    return 'Kontakt $n';
  }

  @override
  String deskSendErrOwnNamed(String wallet) {
    return 'To „$wallet”, portfel otwarty teraz. Aby na niego zapłacić, najpierw otwórz inny portfel.';
  }

  @override
  String get deskConLabelTitle => 'Etykieta';

  @override
  String get deskConLabelWallet => 'Zwykły portfel';

  @override
  String get deskConLabelExchange => 'Giełda';

  @override
  String get deskConLabelVendor => 'Sprzedawca';

  @override
  String get deskConLabelService => 'Serwis';

  @override
  String get deskConLabelDefault => 'Domyślna';

  @override
  String deskConLabelCurrent(String name) {
    return 'Etykieta: $name';
  }

  @override
  String get deskUpdStripAct => 'Aktualizuj';

  @override
  String sasAllowOffLine(String name) {
    return 'Faktury od kontaktu $name są wyłączone.';
  }

  @override
  String get contactAllowFinishCheck => 'Najpierw dokończ sprawdzanie kluczy';

  @override
  String sasAllowInvoicesHintDesktop(String name) {
    return 'Portfel kontaktu $name może prosić cię o zapłatę. Nic nie zostanie zapłacone bez hasła portfela.';
  }

  @override
  String get deskOvBalance => 'Saldo';

  @override
  String deskOvSpendableNow(String amount) {
    return '$amount do wydania teraz';
  }

  @override
  String get deskNodeFitTitle => 'Czy ten komputer powinien uruchamiać węzeł?';

  @override
  String get deskNodeFitDescription =>
      'Dwa pytania. Można to zmienić w każdej chwili w sekcji Ustawienia › Węzeł.';

  @override
  String get deskNodeFitOpenQ => 'Jak długo portfel jest zwykle otwarty?';

  @override
  String get deskNodeFitOpenDay => 'Większość dnia';

  @override
  String get deskNodeFitOpenHours => 'Godzinę lub dwie';

  @override
  String get deskNodeFitOpenMinutes => 'Kilka minut';

  @override
  String deskNodeFitOpenHint(int hours) {
    return 'Ostatnio: około $hours godz. dziennie';
  }

  @override
  String get deskNodeFitOpenHintUnder => 'Ostatnio: poniżej godziny dziennie';

  @override
  String get deskNodeFitNetQ => 'Połączenie internetowe';

  @override
  String get deskNodeFitNetFree => 'Bez limitu danych';

  @override
  String get deskNodeFitNetMetered => 'Z limitem lub mobilne';

  @override
  String get deskNodeFitNetHintFree => 'Windows podaje: bez limitu';

  @override
  String get deskNodeFitNetHintMetered => 'Windows podaje: z limitem';

  @override
  String get deskNodeFitDisk => 'Miejsce na dysku';

  @override
  String deskNodeFitDiskFree(String free, String chain) {
    return 'Wolne: $free, łańcuch zajmuje około $chain';
  }

  @override
  String deskNodeFitDiskUnknown(String chain) {
    return 'Łańcuch zajmuje około $chain';
  }

  @override
  String deskNodeFitFound(String size) {
    return 'Znaleziono $size danych łańcucha na tym komputerze. Można ich użyć ponownie.';
  }

  @override
  String get deskNodeFitGood => 'Dobry wybór';

  @override
  String get deskNodeFitGoodText =>
      'Węzeł pozostaje zsynchronizowany, dopóki portfel jest otwarty, zapytania pozostają prywatne, a sieć zyskuje wsparcie.';

  @override
  String get deskNodeFitWait => 'Działa, ale za każdym razem trzeba poczekać';

  @override
  String get deskNodeFitWaitText =>
      'Przy każdym otwarciu portfela węzeł najpierw nadrabia pominięte bloki.';

  @override
  String get deskNodeFitPublic => 'Lepiej pasuje węzeł publiczny';

  @override
  String get deskNodeFitPublicText =>
      'Krótkie wizyty schodzą na nadrabianie: portfel działa wolniej, a sieć zyskuje niewiele.';

  @override
  String get deskNodeFitMetered => 'Uwaga na pierwsze pobieranie';

  @override
  String deskNodeFitMeteredText(String size) {
    return 'Pierwsza synchronizacja pobiera około $size. Uruchom ją na połączeniu bez limitu danych.';
  }

  @override
  String get deskNodeFitNoSpace => 'Za mało wolnego miejsca';

  @override
  String deskNodeFitNoSpaceText(String chain, String floor) {
    return 'Łańcuch zajmuje około $chain, a na tym dysku musi zostać jeszcze $floor wolnego miejsca.';
  }

  @override
  String get deskNodeFitCapDay => 'Prawie zawsze zsynchronizowany';

  @override
  String get deskNodeFitCapDaySub => 'I przekazuje bloki innym';

  @override
  String get deskNodeFitCapHours => 'Nadrabia przy każdej wizycie';

  @override
  String get deskNodeFitCapHoursSub => 'Potem zsynchronizowany do zamknięcia';

  @override
  String get deskNodeFitCapMinutes => 'Głównie nadrabia';

  @override
  String get deskNodeFitCapMinutesSub =>
      'Portfel zamyka się, zanim węzeł się zsynchronizuje';

  @override
  String get deskNodeFitInSync => 'zsynchronizowany';

  @override
  String get deskNodeFitCatchingUp => 'nadrabia';

  @override
  String get deskNodeFitThisComputer => 'ten komputer';

  @override
  String get deskNodeFitChipPrivate => 'Prywatne zapytania';

  @override
  String get deskNodeFitChipNetwork => 'Wspiera sieć';

  @override
  String get deskNodeFitChipInSync => 'Zsynchronizowany, gdy otwarty';

  @override
  String deskNodeFitDownload(String size) {
    return 'Pierwsze pobieranie: około $size';
  }

  @override
  String get deskNodeFitDontShow => 'Nie pokazuj ponownie';

  @override
  String get deskNodeFitStart => 'Uruchom węzeł lokalny';

  @override
  String get deskNodeFitStartAnyway => 'Uruchom mimo to';

  @override
  String get deskNodeFitKeepPublic => 'Zostaw węzeł publiczny';

  @override
  String get deskNodeFitNotNow => 'Nie teraz';

  @override
  String get deskNodeFitInUse =>
      'Węzeł lokalny jest w użyciu. Jego ustawienia są w sekcji Ustawienia › Węzeł.';

  @override
  String get deskNodeFitOpenCheck => 'Otwórz sprawdzenie';

  @override
  String get deskNodeFitStarted => 'Węzeł lokalny uruchomiony';

  @override
  String deskNodeFitStartedText(String host) {
    return 'Portfel korzysta z węzła $host, dopóki węzeł lokalny się nie zsynchronizuje.';
  }

  @override
  String get deskNodeFitStartedAlone =>
      'Saldo i wysyłanie czekają, aż węzeł się zsynchronizuje.';

  @override
  String get deskTrayOpen => 'Otwórz portfel';

  @override
  String deskTrayNode(String state) {
    return 'Węzeł: $state';
  }

  @override
  String deskTrayHeight(String height) {
    return 'wysokość $height';
  }

  @override
  String deskTrayEpicbox(String state) {
    return 'Epicbox: $state';
  }

  @override
  String get deskSetNodeBackgroundNoTray =>
      'Ten pulpit nie ma zasobnika systemowego, więc zamknięcie okna zamyka aplikację.';

  @override
  String get deskE1ErrCannotPay =>
      'Ten link nie wskazuje skrzynki, z którą ten portfel może się połączyć.';

  @override
  String get deskE1ErrMessageInvalid =>
      'Wiadomość jest za długa lub ma nieobsługiwane znaki.';

  @override
  String get deskE1ErrFinalized => 'Już zakończona.';

  @override
  String get deskE1ErrWrongNetwork => 'Ten link dotyczy innej sieci.';

  @override
  String get deskE1ErrCodeExpired => 'Ten kod wygasł.';

  @override
  String get deskE1ErrNotLink => 'To nie jest link epic1.';

  @override
  String get deskE1ErrRelayInvalid =>
      'To nie jest adres skrzynki. Użyj formatu host lub host:port.';

  @override
  String get deskE1ErrSavedTx => 'To nie jest plik płatności.';

  @override
  String get deskE1ErrWalletTooNew =>
      'Utworzono w nowszej wersji aplikacji. Zaktualizuj, aby otworzyć ten portfel.';

  @override
  String get deskE1PaymentStopped =>
      'Płatność zatrzymana. Nic nie zostało opublikowane.';

  @override
  String get deskE1SameCodeTwice =>
      'Dwa urządzenia odpowiedziały tym samym kodem.';

  @override
  String get deskE1ShowNewCode => 'Pokaż nowy kod';

  @override
  String get deskIpRequestTitle => 'Poproś osobiście';

  @override
  String get deskIpPayTitle => 'Zapłać osobiście';

  @override
  String get deskIpReceiveTitle => 'Odbierz osobiście';

  @override
  String get deskIpPayRequestTitle => 'Opłać prośbę';

  @override
  String get deskIpMakeCode => 'Pokaż kod';

  @override
  String get deskIpCodeLeadRequest =>
      'Płacący skanuje ten kod lub wkleja jego tekst.';

  @override
  String get deskIpCodeLeadPay =>
      'Drugie urządzenie skanuje ten kod lub wkleja jego tekst.';

  @override
  String get deskIpCodeText => 'Kod jako tekst';

  @override
  String get deskIpCodeOf => 'kod osobisty';

  @override
  String deskIpExpiresIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wygasa za około $count min.',
      many: 'Wygasa za około $count min.',
      few: 'Wygasa za około $count min.',
      one: 'Wygasa za około $count min.',
    );
    return '$_temp0';
  }

  @override
  String get deskIpWaiting => 'Oczekiwanie na odpowiedź…';

  @override
  String deskIpCheckPayer(String code) {
    return 'Czy urządzenie płacącego pokazuje $code?';
  }

  @override
  String deskIpCheckOther(String code) {
    return 'Czy drugie urządzenie pokazuje $code?';
  }

  @override
  String get deskIpMatches => 'Zgadza się';

  @override
  String get deskIpDifferent => 'Inny';

  @override
  String get deskIpSent => 'Wysłano';

  @override
  String get deskIpReceived => 'Odebrano';

  @override
  String get deskIpPasteAnswer => 'Wklej odpowiedź';

  @override
  String get deskIpScanAnswer => 'Skanuj odpowiedź';

  @override
  String get deskIpAnswerLabel => 'Odpowiedź';

  @override
  String get deskIpNotAnswer => 'To nie jest odpowiedź na ten kod.';

  @override
  String get deskIpReceiveButton => 'Odbierz';

  @override
  String get deskIpPayButton => 'Zapłać';

  @override
  String get deskIpCheckTitle => 'Kod kontrolny';

  @override
  String get deskIpCheckLead => 'Drugie urządzenie musi pokazać ten sam kod.';

  @override
  String get deskIpAnswerLead =>
      'Drugie urządzenie skanuje tę odpowiedź lub wkleja jej tekst.';

  @override
  String get deskIpAnswerOf => 'odpowiedź osobista';

  @override
  String get deskIpScanTitle => 'Skanuj kod';

  @override
  String get deskIpScanAim => 'Skieruj aparat na kod drugiego urządzenia.';

  @override
  String get deskIpPostFailed => 'Odpowiedź nie dotarła. Spróbuj ponownie.';

  @override
  String get deskE1PhCopyLink => 'Kopiuj link';

  @override
  String get deskE1PhAmount => 'Kwota';

  @override
  String get deskE1PhMessage => 'Wiadomość (opcjonalnie)';

  @override
  String get deskE1PhMakeLink => 'Utwórz link';

  @override
  String deskE1PhLinkAsks(String amount) {
    return 'Prosi o $amount';
  }

  @override
  String get deskE1PhAnyAmount => 'Dowolna kwota';

  @override
  String get deskE1PhSettings => 'Ustawienia';

  @override
  String get deskE1PhPayInPerson => 'Zapłać osobiście';

  @override
  String get deskE1PhReview => 'Sprawdź';

  @override
  String get deskE1PhTo => 'Do';

  @override
  String get deskE1PhNote => 'Wiadomość';

  @override
  String get deskE1PhSend => 'Wyślij';

  @override
  String get deskE1PhWaiting => 'Oczekiwanie na odbiorcę';

  @override
  String get deskE1PhCancelUnlock => 'Anuluj i odblokuj';

  @override
  String get deskE1PhCancelled => 'Płatność anulowana. Monety są znów wolne.';

  @override
  String get deskE1PhSent => 'Wysłano';

  @override
  String get deskE1PhDone => 'Gotowe';

  @override
  String get deskE1SetSwitch => 'epic1';

  @override
  String get deskE1SetInfo =>
      'Płać i odbieraj płatności przez adres epic1 tego portfela i jego linki, osobiście i plikami epic1. Na stronie Odbierz adres epic1 jest pierwszy. Gdy wyłączone, żadne z nich się nie otwiera. Wszystkie portfele.';

  @override
  String get deskE1SetSyn => 'epic1, zapieczętowane, linki, osobiście, kody';

  @override
  String get deskE1LinkTitle => 'Link epic1';

  @override
  String get deskE1CopyLink => 'Kopiuj link';

  @override
  String get deskE1MakeLink => 'Utwórz link';

  @override
  String deskE1LinkAsks(String amount) {
    return 'Prosi o $amount';
  }

  @override
  String get deskE1AnyAmount => 'Dowolna kwota';

  @override
  String get deskE1InPerson => 'Osobiście';

  @override
  String get deskE1InPersonSub => 'Kod, który płacący odczytuje z tego ekranu.';

  @override
  String get deskE1RequestInPerson => 'Poproś osobiście';

  @override
  String get deskE1SendField => 'Link epic1 lub kontakt';

  @override
  String get deskE1SendFieldHint => 'Wklej link epic1';

  @override
  String get deskE1SendFieldSem => 'Link epic1';

  @override
  String get deskE1Review => 'Sprawdź';

  @override
  String get deskE1ReviewTitle => 'Sprawdź płatność';

  @override
  String get deskE1To => 'Do';

  @override
  String get deskE1Send => 'Wyślij';

  @override
  String get deskE1Waiting => 'Oczekiwanie na odbiorcę';

  @override
  String get deskE1CancelUnlock => 'Anuluj i odblokuj';

  @override
  String get deskE1Cancelled => 'Płatność anulowana';

  @override
  String get deskE1Done => 'Gotowe';

  @override
  String get deskE1PayInPerson => 'Zapłać osobiście';

  @override
  String get deskE1Back => 'Wstecz';

  @override
  String get deskSendFileFor => 'Dla';

  @override
  String get deskSendFileForHelp =>
      'Plik dla sparowanego kontaktu jest zapieczętowany: otwiera go tylko portfel tego kontaktu.';

  @override
  String get deskImpFrom => 'Od';

  @override
  String get deskE1Sealed => 'Zapieczętowane przez epic1';

  @override
  String deskE1SpokenSealed(String row) {
    return '$row, zapieczętowane przez epic1';
  }

  @override
  String get deskPaySendingInPerson => 'Wysyłanie osobiście';

  @override
  String get deskInvIssuerWaitingInPerson =>
      'Oczekiwanie na odpowiedź drugiego portfela. Bez jego zatwierdzenia nic nie zostanie zapłacone.';

  @override
  String deskIpOnlineLine(String host) {
    return 'Odpowiedź wróci online · $host';
  }

  @override
  String get deskIpOnlineSending => 'Wysyłanie odpowiedzi online…';

  @override
  String get deskIpOnlineDown => 'Serwer Epicbox niedostępny · ponawianie';

  @override
  String get deskIpOnlineTitle => 'Odpowiedź online';

  @override
  String get deskIpOnlineServer => 'Serwer Epicbox';

  @override
  String get deskIpOnlineStatus => 'Status';

  @override
  String get deskIpOnlineTimeLeft => 'Pozostały czas';

  @override
  String deskIpOnlineMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Około $count min.',
      many: 'Około $count min.',
      few: 'Około $count min.',
      one: 'Około $count min.',
    );
    return '$_temp0';
  }

  @override
  String get deskIpStepPosting => 'Wysyłanie odpowiedzi…';

  @override
  String get deskIpStepSent => 'Odpowiedź wysłana';

  @override
  String get deskIpStepReceived => 'Odpowiedź odebrana';

  @override
  String get deskIpStepDown => 'Niedostępny. Ponawianie.';

  @override
  String get deskIpStepFailed => 'Nie udało się wysłać';

  @override
  String get deskIpStepCancelled => 'Anulowano';

  @override
  String get deskIpOnlineCancel => 'Anuluj odpowiedź online';

  @override
  String get deskIpOnlineCancelCode =>
      'Potem zeskanuj lub wklej odpowiedź drugiego urządzenia.';

  @override
  String get deskIpOnlineCancelAnswer =>
      'Potem drugie urządzenie skanuje odpowiedź.';

  @override
  String get deskIpOnlineDetails => 'Szczegóły';

  @override
  String deskPaySendingVia(String via) {
    return 'Wysyłanie $via';
  }

  @override
  String deskPayArrivingVia(String via) {
    return 'Nadchodzi $via';
  }

  @override
  String txSpokenSendingVia(String amount, String via) {
    return 'Wysyłanie $via: $amount';
  }

  @override
  String txSpokenReceivingVia(String amount, String via) {
    return 'Odbieranie $via: $amount';
  }

  @override
  String txSpokenSentVia(String amount, String via) {
    return 'Wysłano $via: $amount';
  }

  @override
  String txSpokenReceivedVia(String amount, String via) {
    return 'Odebrano $via: $amount';
  }

  @override
  String txSpokenCancelledSendVia(String amount, String via) {
    return 'Anulowana wysyłka $via: $amount';
  }

  @override
  String txSpokenCancelledReceiveVia(String amount, String via) {
    return 'Anulowany odbiór $via: $amount';
  }

  @override
  String txViaPhrase(String via) {
    String _temp0 = intl.Intl.selectLogic(via, {
      'file': 'przez plik',
      'link': 'przez link epic1',
      'inPerson': 'osobiście',
      'epicbox': 'przez Epicbox',
      'http': 'przez HTTP',
      'tor': 'przez Tor',
      'qr': 'przez QR',
      'other': 'inną drogą',
    });
    return '$_temp0';
  }

  @override
  String deskTxCancelOutgoingViaBody(String amount, String via) {
    return '$amount EPIC $via. Nic jeszcze nie zapłacono: anulowanie jest bezpłatne i pewne.';
  }

  @override
  String deskTxCancelNotPostedViaBody(String amount, String via) {
    return '$amount EPIC $via. Ta płatność wciąż może przejść później.';
  }

  @override
  String get deskOvScan => 'Skanuj';

  @override
  String get deskQrHiddenReply =>
      'Pokaż go portfelowi nadawcy. Tylko ten portfel może go użyć.';

  @override
  String get deskQrHiddenPaid =>
      'Pokaż go portfelowi, który prosił o płatność. Tylko ten portfel może go użyć.';

  @override
  String get deskQrTimedOutBody =>
      'Pokaż go ponownie, gdy drugie urządzenie będzie gotowe.';

  @override
  String get deskQrCannotShow => 'Tego pliku nie da się pokazać jako kodu QR.';

  @override
  String get deskQrAimPayment =>
      'Skieruj kamerę na kod QR płatności na drugim urządzeniu.';

  @override
  String get deskQrAimReply =>
      'Skieruj kamerę na kod QR odpowiedzi na drugim urządzeniu.';

  @override
  String get deskQrAimAny =>
      'Skieruj kamerę na kod płatności, odpowiedzi, faktury albo gotowej płatności.';

  @override
  String get deskQrNotTx => 'To nie jest kod QR płatności.';

  @override
  String get deskQrScannedName => 'Zeskanowany kod QR';

  @override
  String get deskQrPastedName => 'Wklejony tekst';

  @override
  String get deskSetTxQrHint =>
      'Płać i odbieraj płatności, pokazując i skanując transakcję jako animowany kod QR, bez sieci. Na tym komputerze działa razem z Przesyłaniem pliku: przyciski „Pokaż kod QR” i „Zeskanuj kod” są obok przycisków plików.';

  @override
  String get deskQrScanImport =>
      'Albo zeskanuj płatność lub fakturę jako kod QR.';

  @override
  String get deskScanStarting => 'Uruchamianie kamery…';

  @override
  String get deskScanAim => 'Trzymaj kod przed kamerą.';

  @override
  String get deskScanTryAgain => 'Spróbuj ponownie';

  @override
  String get deskScanDeniedWindows =>
      'Dostęp do kamery jest wyłączony w Ustawieniach systemu Windows › Prywatność i zabezpieczenia › Aparat.';

  @override
  String get deskScanDeniedMac =>
      'Dostęp do kamery jest wyłączony w Ustawieniach systemowych › Prywatność i ochrona › Kamera.';

  @override
  String get deskScanDeniedLinux =>
      'Ta aplikacja nie ma zgody na otwarcie kamery.';

  @override
  String get deskScanUnsupportedLinux =>
      'Brakuje obsługi kamery (GStreamer) w tym systemie.';

  @override
  String get deskScanUnsupportedWindows =>
      'Brakuje funkcji multimediów systemu Windows.';

  @override
  String get deskScanUnsupportedOther =>
      'Brakuje obsługi kamery w tym systemie.';

  @override
  String get deskScanBusy => 'Kamery używa inna aplikacja.';

  @override
  String get deskScanFailed => 'Kamera się nie uruchomiła.';

  @override
  String get deskScanNoPicture => 'Kamera nie przesyła obrazu.';

  @override
  String get deskScanDark =>
      'Obraz z kamery jest czarny. Osłona może być zamknięta.';

  @override
  String get deskScanUnplugged => 'Kamera została odłączona.';

  @override
  String get deskScanReaderFailed => 'Czytnik QR się nie uruchomił.';

  @override
  String get deskScanNoCamera =>
      'Nie znaleziono kamery. Zamiast tego wklej kod.';

  @override
  String get phoneKitReady => 'Gotowy';

  @override
  String get phoneKitReconnecting => 'Ponowne łączenie';

  @override
  String get phoneKitAvailable => 'Dostępne';

  @override
  String phoneKitLeaves(String amount, String fee) {
    return 'Zostaje $amount po opłacie $fee';
  }

  @override
  String get phoneKitBack => 'Wstecz';

  @override
  String get phoneKitDeleteDigit => 'Usuń ostatnią cyfrę';

  @override
  String phoneKitPinDigits(int count, int total) {
    return 'Wpisano $count z $total cyfr';
  }

  @override
  String get phoneKitSwapCurrency => 'Zmień walutę';

  @override
  String get phoneKitStepDone => 'Gotowe';

  @override
  String get phoneKitStepNow => 'W toku';

  @override
  String get phoneKitStepLater => 'Nierozpoczęte';

  @override
  String get phoneSettingsSearchHint => 'Szukaj w ustawieniach';

  @override
  String get phoneSettingsNoMatch => 'Nic nie znaleziono';

  @override
  String get phoneSettingsPhraseLine =>
      'Otwiera ten portfel na każdym urządzeniu';

  @override
  String get phoneSettingsBackedUp => 'Zapisana';

  @override
  String get phoneSettingsPhraseBackedUp => 'Fraza odzyskiwania zapisana';

  @override
  String get phoneSettingsUnlocking => 'Odblokowanie';

  @override
  String get phoneSettingsBiometrics => 'Biometria';

  @override
  String get phoneSettingsBiometricsLine => 'Twarz lub odcisk palca';

  @override
  String get phoneSettingsPinWord => 'PIN';

  @override
  String phoneSettingsLocksAfter(String time) {
    return 'autoblokada: $time';
  }

  @override
  String phoneSettingsAutoLockFootnote(String time) {
    return 'Portfel sam się blokuje, gdy aplikacja nie jest używana. Czas do blokady: $time.';
  }

  @override
  String get phoneSettingsLockNow => 'Zablokuj teraz';

  @override
  String phoneSettingsMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuty',
      many: '$count minut',
      few: '$count minuty',
      one: '$count minuta',
    );
    return '$_temp0';
  }

  @override
  String get phoneSettingsOneHour => '1 godzina';

  @override
  String get phoneSettingsAutoLockSub =>
      'Zablokuj portfel po takim czasie poza aplikacją.';

  @override
  String get phoneSettingsPickerNote =>
      'Dotknięcie opcji zapisuje ją i zamyka ten arkusz.';

  @override
  String get phoneSettingsPassphrase => 'Hasło';

  @override
  String get phoneSettingsPassphraseLine => 'Dłuższe hasło zamiast PIN-u';

  @override
  String get phoneSettingsSecurityHelp1 =>
      'PIN lub biometria odblokowują portfel na tym urządzeniu.';

  @override
  String get phoneSettingsSecurityHelp2 =>
      'Fraza odzyskiwania otwiera portfel na innym urządzeniu.';

  @override
  String get phoneSettingsSecurityHelp3 =>
      'Hasło zmienia portfel, który otwiera fraza. Bez niego fraza otwiera pusty portfel.';

  @override
  String get phoneSettingsNetworkHelp =>
      'Tryb połączenia określa, jaka część ruchu portfela jest ukryta i z których serwerów portfel korzysta.';

  @override
  String get phoneSettingsWalletHelp1 =>
      'Eksport zapisuje dane portfela w pliku, który przechowujesz.';

  @override
  String get phoneSettingsWalletHelp2 =>
      'Opcja „Usuń portfel” usuwa go z tego urządzenia. Przywraca go tylko fraza odzyskiwania.';

  @override
  String get phoneSettingsPayments => 'Płatności';

  @override
  String get phoneSettingsPayWays => 'Sposoby płacenia i odbierania';

  @override
  String get phoneSettingsPaymentsHelp1 =>
      'Wyłączony sposób płatności nie jest oferowany przy wysyłaniu ani prośbie o kwotę.';

  @override
  String get phoneSettingsPaymentsHelp2 =>
      'Serwer Epicbox przechowuje płatność, aż portfel odbiorcy będzie online. Sposoby Osobiście i Plikiem działają bez serwera.';

  @override
  String get phoneSettingsPaymentsHelp3 =>
      'Wybór monet określa, które monety wydaje płatność.';

  @override
  String get phoneSettingsEpicboxLine =>
      'Odbiera ze starych adresów Epicbox i wysyła na nie. Kontakty, połączone urządzenia, linki epic1 i parowanie używają skrzynek i działają dalej, gdy ta opcja jest wyłączona.';

  @override
  String get phoneSettingsInPerson => 'Osobiście';

  @override
  String get phoneSettingsInPersonLine => 'Dwa urządzenia pokazują sobie kod';

  @override
  String get phoneSettingsWithFile => 'Plikiem';

  @override
  String get phoneSettingsWithFileLine =>
      'Plik płatności przekazywany tam i z powrotem';

  @override
  String get phoneSettingsTorAddress => 'Adres Tor';

  @override
  String get phoneSettingsTorAddressLine =>
      'Prosto na to urządzenie. Wymaga Tora.';

  @override
  String get phoneSettingsSplitLine => 'Dzieli resztę na kilka monet';

  @override
  String get phoneSettingsInvoicesLine =>
      'Kto może prosić cię o zapłatę i jak długo';

  @override
  String get phoneSettingsFailoverLine =>
      'Gdy węzeł przestaje odpowiadać, użyj innego';

  @override
  String get phoneSettingsServerStatus => 'Stan serwerów';

  @override
  String phoneSettingsServerStatusLine(String host) {
    return 'Sprawdź na stronie $host, które serwery działają';
  }

  @override
  String get phoneSettingsExport => 'Eksportuj dane portfela';

  @override
  String get phoneSettingsExportLine =>
      'Historia, kontakty i ustawienia w jednym pliku';

  @override
  String get phoneSettingsImport => 'Importuj dane portfela';

  @override
  String get phoneSettingsCsv => 'Eksportuj arkusz';

  @override
  String get phoneSettingsCsvLine => 'Płatności jako plik CSV';

  @override
  String get phoneSettingsUpkeep => 'Konserwacja';

  @override
  String get phoneSettingsRecheckLine =>
      'Przeszukaj łańcuch ponownie pod kątem monet tego portfela';

  @override
  String get phoneSettingsOutputsLine => 'Monety, z których składa się saldo';

  @override
  String get phoneSettingsRestore => 'Przywróć inny portfel';

  @override
  String get phoneSettingsRestoreLine =>
      'Zastępuje ten portfel po sprawdzeniu frazy';

  @override
  String get phoneSettingsAdvancedLine =>
      'Wyjścia, szczegóły techniczne, wybór monet';

  @override
  String get phoneSettingsAdvOutputsLine =>
      'Monety, z których składa się saldo; dziel je lub łącz';

  @override
  String get phoneSettingsAdvTechnicalLine =>
      'Kernel, ID slate i wysokość bloku przy płatności';

  @override
  String get phoneSettingsAdvSendLine =>
      'Wybieraj, które monety wydaje płatność i jak jest publikowana';

  @override
  String get phoneSettingsAdvServersLine =>
      'Hosty, opóźnienie i wysokość bloku na listach serwerów';

  @override
  String get phoneSettingsAdvRecheckLine =>
      'Zacznij sprawdzanie salda od bloku lub daty';

  @override
  String get phoneSettingsAdvFilesLine =>
      'Pokaż pliki płatności do zapisania lub otwarcia';

  @override
  String get phoneSettingsShowPricesLine =>
      'Wartość w wybranej walucie pod każdą kwotą';

  @override
  String get phoneSettingsHideAmounts => 'Ukryj kwoty';

  @override
  String get phoneSettingsHideAmountsLine =>
      'Kropki zamiast każdej liczby, dopóki nie dotkniesz';

  @override
  String get phoneSettingsAppearanceHelp1 =>
      'Motyw, język i waluta dotyczą tylko tego urządzenia.';

  @override
  String get phoneSettingsAppearanceHelp2 =>
      'Ceny są szacunkowe i pochodzą z zewnętrznego źródła. Nigdy nie zmieniają płatności.';

  @override
  String get phoneSettingsHubInPerson => 'osobiście';

  @override
  String get phoneSettingsHubFile => 'plik';

  @override
  String get phoneSettingsHubTor => 'Tor';

  @override
  String get phoneSettingsConnected => 'połączono';

  @override
  String get phoneSettingsNotConnected => 'brak połączenia';

  @override
  String get phoneSettingsNoneLinked => 'Brak połączonych';

  @override
  String get phoneSettingsOneLinked => '1 połączone';

  @override
  String get phoneSettingsHelpLine =>
      'Poradniki, przewodnik, zgłaszanie problemu';

  @override
  String get phoneSettingsMadeBy => 'Autor';

  @override
  String get phoneSettingsEngine => 'Silnik';

  @override
  String get phoneSettingsAboutRow => 'O BT Wallet';

  @override
  String get phoneSettingsHelpHelp1 =>
      'Poradniki wyjaśniają, jak działa portfel. Wyszukiwanie przeszukuje je wszystkie.';

  @override
  String get phoneSettingsHelpHelp2 =>
      'Poradniki można pokazać w innym języku niż język aplikacji. Wybierz go flagą pod polem wyszukiwania.';

  @override
  String get phoneSettingsDevicesEmpty => 'Brak połączonych urządzeń';

  @override
  String get phoneSettingsLinkDevice => 'Połącz urządzenie';

  @override
  String get phoneProgSent => 'Wysłano';

  @override
  String get phoneProgNetwork => 'W sieci, czeka na blok';

  @override
  String get phoneProgPayerPending => 'Czeka na płacącego';

  @override
  String phoneProgPayerPendingNamed(String name) {
    return 'Czeka, aż $name zapłaci';
  }

  @override
  String get phoneProgSenderPending => 'Czeka, aż nadawca dokończy płatność';

  @override
  String phoneProgSenderPendingNamed(String name) {
    return 'Czeka, aż $name dokończy płatność';
  }

  @override
  String get phoneProgReported => 'Nadawca zgłasza, że płatność jest w sieci';

  @override
  String phoneProgReportedNamed(String name) {
    return '$name zgłasza, że płatność jest w sieci';
  }

  @override
  String get phoneProgPostElsewhere =>
      'Gotowa, ale nieopublikowana. Opublikuj ją przez inne połączenie.';

  @override
  String get phoneProgPosting => 'Publikowanie w sieci';

  @override
  String get phoneProgKillSwitch =>
      'Wstrzymana, dopóki wszystkie połączenia są wyłączone';

  @override
  String get phoneProgNotPosted =>
      'Jeszcze nieopublikowana. Opublikuj ją ponownie.';

  @override
  String get phoneProgNoNewBlock =>
      'Nie ma jeszcze nowego bloku. Sieć działa teraz wolno.';

  @override
  String get phoneProgNotInBlock =>
      'W sieci, ale żaden blok jej jeszcze nie zawiera';

  @override
  String get phoneProgInNetwork => 'W sieci. Wkrótce trafi do bloku.';

  @override
  String get phoneProgAnswersEpicbox =>
      'Portfel odbiorcy odpowie, gdy następnym razem zostanie otwarty.';

  @override
  String phoneProgAnswersEpicboxNamed(String who) {
    return 'Portfel kontaktu $who odpowie, gdy następnym razem zostanie otwarty.';
  }

  @override
  String get phoneProgAnswersFile =>
      'Płatność ruszy dalej, gdy wróci plik odpowiedzi.';

  @override
  String phoneProgAnswersFileNamed(String who) {
    return 'Płatność ruszy dalej, gdy $who odeśle plik odpowiedzi.';
  }

  @override
  String get phoneProgAnswersLive =>
      'Portfel odbiorcy jeszcze nie odpowiedział.';

  @override
  String phoneProgAnswersLiveNamed(String who) {
    return 'Portfel kontaktu $who jeszcze nie odpowiedział.';
  }

  @override
  String phoneProgSetAside(String amount) {
    return 'Kwota $amount jest odłożona do tego czasu.';
  }

  @override
  String get phoneActSearchHint => 'Nazwa, notatka lub kwota';

  @override
  String get phoneActNeedsYou => 'Czeka na ciebie';

  @override
  String get phoneActInProgress => 'W toku';

  @override
  String get phoneActSealed => 'Zapieczętowana';

  @override
  String get phoneActCancelledNothing => 'Anulowano · monety wróciły';

  @override
  String get phoneActReview => 'Sprawdź';

  @override
  String phoneActInvoiceFor(String amount) {
    return 'Faktura na $amount';
  }

  @override
  String get phoneActEmptyTitle => 'Brak płatności';

  @override
  String get phoneActNoneTitle => 'Nic do pokazania';

  @override
  String get phoneActMenu => 'Więcej';

  @override
  String get phoneActHelpTitle => 'Aktywność';

  @override
  String get phoneActHelp1 =>
      'Tu widać każdą wysłaną i odebraną płatność, najnowsze na górze.';

  @override
  String get phoneActHelp2 =>
      'Płatności, które jeszcze się nie zakończyły, pozostają na górze, w sekcji W toku.';

  @override
  String get phoneActHelp3 =>
      'Dotknij płatności, aby zobaczyć, na jakim jest etapie i co możesz z nią zrobić.';

  @override
  String get phonePayHelpTitle => 'O płatności';

  @override
  String get phonePayHelp1 =>
      'Kroki pokazują, na jakim etapie jest płatność i dlaczego.';

  @override
  String get phonePayHelp2 =>
      'Gdy płatność czeka, jej monety są odłożone. Jeśli nigdy się nie zakończy, możesz ją anulować.';

  @override
  String get phonePayHelp3 =>
      'W sekcji „Więcej szczegółów” są adres, blok i ID płatności.';

  @override
  String phonePayTo(String name) {
    return 'Odbiorca: $name';
  }

  @override
  String phonePayFrom(String name) {
    return 'Nadawca: $name';
  }

  @override
  String get phonePayCompleted => 'Zakończona';

  @override
  String phonePayCompletedOn(String date) {
    return 'Zakończona $date';
  }

  @override
  String get phonePayNever => 'A jeśli nigdy się nie zakończy?';

  @override
  String get phonePayNeverSend =>
      'Gdy płatność czeka, jej monety są zablokowane i nic nie ginie. Jeśli nigdy się nie zakończy, anuluj ją, a monety wrócą do salda.';

  @override
  String get phonePayNeverReceive =>
      'Nic nie zostanie dodane do salda przed potwierdzeniem płatności. Jeśli nigdy się nie zakończy, anuluj ją tutaj, a zostanie usunięta.';

  @override
  String get phonePayNote => 'Notatka';

  @override
  String get phonePayAddNote => 'Dodaj notatkę';

  @override
  String get phonePayLabel => 'Etykieta';

  @override
  String get phonePayAddLabel => 'Dodaj etykietę';

  @override
  String get phonePayFee => 'Opłata sieciowa';

  @override
  String get phonePayMore => 'Więcej szczegółów';

  @override
  String get phonePaySentThrough => 'Sposób wysłania';

  @override
  String get phonePayReceivedThrough => 'Sposób odbioru';

  @override
  String get phonePayTotal => 'Razem z opłatą';

  @override
  String get phonePayBlock => 'Blok';

  @override
  String get phonePayId => 'ID płatności';

  @override
  String get phonePayCoins => 'Użyte monety';

  @override
  String get phonePayOutputsOne => '1 wyjście';

  @override
  String phonePayOutputsMany(String count) {
    return 'Wyjść: $count';
  }

  @override
  String phonePayViaSent(String route) {
    return 'Sposób wysłania: $route';
  }

  @override
  String phonePayViaReceived(String route) {
    return 'Sposób odbioru: $route';
  }

  @override
  String get phonePayRouteEpicbox => 'Epicbox';

  @override
  String get phonePayRouteEpic1 => 'Link epic1';

  @override
  String get phonePayRouteInPerson => 'Osobiście';

  @override
  String get phonePayRouteFile => 'Plik';

  @override
  String get phonePayRouteTor => 'Link · Tor';

  @override
  String get phonePayRouteHttp => 'Link';

  @override
  String phonePayViaEpicboxOutNamed(String name) {
    return 'Płatność czekała na serwerze Epicbox, aż odebrał ją portfel kontaktu $name. Kontakt $name nie musiał być wtedy online.';
  }

  @override
  String get phonePayViaEpicboxOut =>
      'Płatność czekała na serwerze Epicbox, aż odebrał ją drugi portfel. Drugi portfel nie musiał być wtedy online.';

  @override
  String get phonePayViaEpicboxIn =>
      'Płatność czekała na serwerze Epicbox, aż odebrał ją ten portfel. Ten portfel nie musiał być wtedy online.';

  @override
  String get phonePayViaEpic1 =>
      'Płatność została zapieczętowana w linku i przekazana przez ciebie. Odebrała ją osoba, która otworzyła link w aplikacji BT Wallet.';

  @override
  String get phonePayViaInPerson =>
      'Oba urządzenia pokazały sobie nawzajem kod. Nic nie czekało na serwerze.';

  @override
  String get phonePayViaFile =>
      'Płatność była przekazywana tam i z powrotem jako plik. Nic nie czekało na serwerze.';

  @override
  String get phonePayViaTor =>
      'Płatność poszła prosto do drugiego portfela przez Tor. Oba portfele musiały być online.';

  @override
  String get phonePayViaHttp =>
      'Płatność poszła prosto do drugiego portfela przez bezpośrednie połączenie. Oba portfele musiały być online.';

  @override
  String get phonePayViaServer => 'Serwer';

  @override
  String get phonePayViaOther => 'Inne drogi płatności';

  @override
  String get phonePayRouteSubEpic1 => 'Zapłacono z linku płatności';

  @override
  String get phonePayRouteSubInPerson => 'Dwa urządzenia pokazują sobie kod';

  @override
  String get phonePayRouteSubFile =>
      'Plik płatności przekazywany tam i z powrotem';

  @override
  String get phonePayRouteSubTor => 'Prosto do drugiego portfela, przez Tor';

  @override
  String get phonePinChooseHint =>
      'Odblokowuje portfel i zatwierdza płatności.';

  @override
  String get phonePinBiometricsBody =>
      'Twarz lub odcisk palca, zależnie od urządzenia. PIN nadal działa.';

  @override
  String get phoneUnlockResetBody =>
      'Usuń ten portfel z urządzenia, a potem przywróć go z frazy odzyskiwania.';

  @override
  String get phoneWelcomeTorLine => 'Łącz się przez Tor od pierwszej sekundy';

  @override
  String get phoneStartPinHelpTitle => 'O kodzie PIN';

  @override
  String get phoneStartPinHelpUnlock =>
      'PIN odblokowuje portfel na tym urządzeniu i zatwierdza każdą płatność. Nigdy nie opuszcza urządzenia.';

  @override
  String get phoneStartPinHelpLost =>
      'Z frazą odzyskiwania przywrócisz portfel i ustawisz nowy PIN.';

  @override
  String get phoneRestoreHelpTitle => 'Przywracanie portfela';

  @override
  String get phoneRestoreHelpPhrase =>
      'Fraza odzyskiwania przywraca saldo. Wpisz jej słowa, wklej je lub zeskanuj jej kod.';

  @override
  String get phoneRestoreHelpStart =>
      'Wybierz miesiąc utworzenia portfela. Nie wiesz? Wcześniejszy miesiąc znajdzie więcej i potrwa dłużej.';

  @override
  String get phoneRestoreScan => 'Skanuj';

  @override
  String get phoneRestoreStartGroup => 'Od kiedy szukać';

  @override
  String get phoneRestoreCreated => 'Portfel utworzony';

  @override
  String get phoneRestoreRestoring => 'Przywracanie';

  @override
  String get phoneRestoreScanTitle => 'Wyszukiwanie monet';

  @override
  String get phoneRestoreScanBody =>
      'Nie zamykaj aplikacji, dopóki wyszukiwanie się nie skończy. Ekran pozostaje włączony.';

  @override
  String get phoneRestoreLookingFrom => 'Wyszukiwanie od';

  @override
  String get phoneRestoreScanNote =>
      'Wysyłanie i odbieranie włączą się po zakończeniu wyszukiwania. Jeśli je przerwiesz, będzie kontynuowane z ekranu Start.';

  @override
  String get phoneRestoreStoppedTitle => 'Wyszukiwanie zatrzymane';

  @override
  String get phoneRestoreDoneBody =>
      'Fraza odzyskiwania przywróciła saldo. Historia, kontakty i ustawienia wracają z pliku danych portfela, jeśli go wyeksportowano.';

  @override
  String phoneStepOf(int n, int total, String title) {
    return 'Krok $n z $total: $title';
  }

  @override
  String get phoneStepPayShow => 'Pokaż kod płatności';

  @override
  String get phoneStepPayScan => 'Zeskanuj odpowiedź';

  @override
  String get phoneStepPayFileSend => 'Wyślij plik';

  @override
  String get phoneStepPayFileReply => 'Otwórz plik odpowiedzi';

  @override
  String get phoneStepRecvScan => 'Zeskanuj kod płacącego';

  @override
  String get phoneStepRecvShow => 'Pokaż odpowiedź';

  @override
  String get phoneStepRecvFileOpen => 'Otwórz plik płatności';

  @override
  String get phoneStepRecvFileReply => 'Wyślij plik odpowiedzi';

  @override
  String get phoneQrTitlePay => 'Zapłać osobiście';

  @override
  String get phoneQrTitleReceive => 'Odbierz osobiście';

  @override
  String phoneQrHidesIn(int seconds) {
    return 'Ukryje się za $seconds s';
  }

  @override
  String get phoneQrScanAnswer => 'Zeskanuj kod odpowiedzi';

  @override
  String get phoneQrHelpTitle => 'Płacenie osobiście';

  @override
  String get phoneQrDoneTitlePaid => 'Zapłacono osobiście';

  @override
  String get phoneQrDoneTitleReceived => 'Odebrano osobiście';

  @override
  String phoneQrPaidWhen(String amount) {
    return 'Kwota $amount zostanie zapłacona po odczytaniu odpowiedzi.';
  }

  @override
  String get phoneQrShowMine => 'Pokaż kod ponownie';

  @override
  String get phoneFileTitleReceive => 'Odbierz plikiem';

  @override
  String get phoneFilePayCard => 'Plik płatności';

  @override
  String phoneFileMadeSub(String amount, String time) {
    return 'Na $amount · utworzono $time';
  }

  @override
  String get phoneFileReplyCard => 'Plik odpowiedzi';

  @override
  String phoneFileReplySub(String amount, String time) {
    return 'Dla płatności $amount · utworzono $time';
  }

  @override
  String get phoneFileCopyText => 'Kopiuj jako tekst';

  @override
  String get phoneFileShare => 'Udostępnij plik';

  @override
  String get phoneFileShareReply => 'Udostępnij odpowiedź';

  @override
  String get phoneFileSendHint =>
      'Wyślij go w dowolnej aplikacji. Odbiorca otwiera go i odsyła plik odpowiedzi.';

  @override
  String get phoneFileReplyHint =>
      'Odeślij go tą samą drogą, którą przyszedł. Płatność nastąpi, gdy płacący go otworzy.';

  @override
  String get phoneFileWhenReply => 'Gdy nadejdzie plik odpowiedzi';

  @override
  String get phoneFileOpenReplySub => 'Plik lub wklejony tekst';

  @override
  String phoneFileHeld(String amount) {
    return 'Kwota $amount jest odłożona do tego czasu. Możesz opuścić ten ekran; płatność czeka w Aktywności.';
  }

  @override
  String get phoneFileOpenIntro =>
      'Ktoś wysłał ci plik płatności. Otwórz go tutaj, aby zobaczyć płatność i ją przyjąć.';

  @override
  String get phoneFileOpenFile => 'Otwórz plik';

  @override
  String get phoneFileOpenFileSub => 'Z Plików lub innej aplikacji';

  @override
  String get phoneFilePasteText => 'Wklej tekst';

  @override
  String get phoneFilePasteTextSub => 'Jeśli dotarł jako wiadomość';

  @override
  String get phoneFileOpenNote =>
      'Otwarcie pliku niczego jeszcze nie przyjmuje. Najpierw widzisz, od kogo jest i na jaką kwotę.';

  @override
  String get phoneAcceptTitle => 'Ktoś ci płaci';

  @override
  String get phoneAcceptNote => 'Notatka';

  @override
  String get phoneAcceptHintQr =>
      'Przyjmij ją, a potem pokaż płacącemu kod odpowiedzi. Nic nie dotrze, dopóki płacący go nie zeskanuje.';

  @override
  String get phoneAcceptHintFile =>
      'Przyjmij ją, a potem odeślij plik odpowiedzi. Nic nie dotrze, dopóki płacący go nie otworzy.';

  @override
  String get phoneAcceptAccept => 'Przyjmij';

  @override
  String get phoneAcceptNotNow => 'Nie teraz';

  @override
  String get phoneAboutProtocol => 'Protokół płatności';

  @override
  String get phoneAboutWhatsNew => 'Co nowego';

  @override
  String get phoneAboutHelpTitle => 'O BT Wallet';

  @override
  String get phoneAboutHelp1 =>
      'BT Wallet tworzy BT Labs. Działa na własnym silniku, LEPIC, i wysyła płatności protokołem epic1.';

  @override
  String get phoneAboutHelp2 =>
      'Linki na tej stronie są kopiowane, więc możesz je otworzyć w przeglądarce, której ufasz.';

  @override
  String phoneAboutNotesTitle(String version) {
    return 'Co nowego w $version';
  }

  @override
  String get phoneLinkScanSub => 'Zeskanuj kod QR na drugim urządzeniu';

  @override
  String get phoneLinkShowSub => 'Drugie urządzenie go zeskanuje';

  @override
  String get phoneLinkPasteSub => 'Wklej otrzymane zaproszenie';

  @override
  String get phoneContactsSearchHint => 'Szukaj lub wklej adres';

  @override
  String get phoneContactsAtoZ => 'Od A do Z';

  @override
  String get phoneContactsNoPayments => 'Jeszcze brak płatności';

  @override
  String phoneContactsAsks(String amount) {
    return 'Prosi o $amount';
  }

  @override
  String get phoneContactsFaces => 'Kontakty';

  @override
  String get phoneContactPaired => 'Sparowany · płatności są zapieczętowane';

  @override
  String get phoneContactRequest => 'Poproś';

  @override
  String get phoneTabHome => 'Start';

  @override
  String get phoneTabScan => 'Skanuj';

  @override
  String get phoneReview => 'Sprawdź';

  @override
  String get phoneLater => 'Później';

  @override
  String get phoneHomeRecent => 'Ostatnie';

  @override
  String get phoneHomeSeeAll => 'Zobacz wszystkie';

  @override
  String phoneHomeArriving(String amount) {
    return '+$amount nadchodzi';
  }

  @override
  String phoneHomeInSends(String amount) {
    return '$amount w wysyłkach';
  }

  @override
  String phoneHomeSyncing(String percent) {
    return 'Synchronizacja $percent%';
  }

  @override
  String get phoneHomeOffline => 'Offline';

  @override
  String phoneHomeInvoiceTitle(String name) {
    return 'Faktura od kontaktu $name';
  }

  @override
  String phoneHomeInvoiceBody(String amount) {
    return '$amount. Nic nie zostanie zapłacone, dopóki nie zatwierdzisz.';
  }

  @override
  String get phoneHomeBalanceLastKnown => 'Dostępne · ostatnio znane';

  @override
  String get phoneHomeBalanceSheetHint => 'Szczegóły salda';

  @override
  String get phoneRecvTitle => 'Odbierz';

  @override
  String get phoneRecvHelpTitle => 'Odbieranie';

  @override
  String get phoneRecvHelp1 =>
      'Udostępnij adres lub kod tego portfela. Każdy, kto go ma, może zapłacić temu portfelowi.';

  @override
  String get phoneRecvHelp2 =>
      'Opcja „Poproś o kwotę” tworzy kod, który prosi o określoną kwotę.';

  @override
  String get phoneRecvHelp3 =>
      'Inne sposoby odbierania przydają się, gdy płacący nie może użyć adresu tego portfela.';

  @override
  String get phoneRecvListening => 'Czeka na płatności';

  @override
  String get phoneRecvAsk => 'Poproś o kwotę';

  @override
  String get phoneRecvAskLine => 'Płacący widzi kwotę i to, za co jest';

  @override
  String get phoneRecvAskLineLink => 'Tworzy link, który o nią prosi';

  @override
  String get phoneRecvOther => 'Inne sposoby odbierania';

  @override
  String get phoneRecvOtherLine => 'Osobiście lub plikiem';

  @override
  String get phoneRecvOtherSheetLine =>
      'Gdy płacący nie może użyć adresu tego portfela.';

  @override
  String get phoneRecvInPersonLine =>
      'Zeskanuj kod płacącego, potem pokaż kod odpowiedzi';

  @override
  String get phoneRecvFileLine => 'Otwórz plik płatności lub wklej jego tekst';

  @override
  String get phoneRecvTorLine => 'Prosto na to urządzenie, przez Tor';

  @override
  String get phoneRecvOff => 'Wył.';

  @override
  String get phoneRecvFromAnyone => 'Od każdego';

  @override
  String phoneRecvFromName(String name) {
    return 'Od kontaktu $name';
  }

  @override
  String get phoneRecvWho => 'Kto płaci?';

  @override
  String get phoneRecvAnyoneCode => 'Każdy, kodem';

  @override
  String get phoneRecvAnyoneCodeLine => 'Płacący skanuje kod z tego ekranu';

  @override
  String get phoneRecvAnyoneFile => 'Każdy, plikiem';

  @override
  String get phoneRecvAnyoneFileLine => 'Zapisuje plik do przekazania';

  @override
  String phoneRecvAskFor(String amount) {
    return 'Poproś o $amount';
  }

  @override
  String phoneRecvCodeLead(String amount) {
    return 'Pokaż ten kod lub go udostępnij. Kto go otworzy, zostanie poproszony o $amount.';
  }

  @override
  String get phoneRecvWaitingPaid => 'Czeka na zapłatę';

  @override
  String get phoneRecvViewPayment => 'Zobacz płatność';

  @override
  String phoneRecvArrivalFrom(String name) {
    return 'nadawca: $name';
  }

  @override
  String get phoneQrHoldHint =>
      'Skieruj aparat drugiego urządzenia na ten kod.';

  @override
  String get phoneQrReplyShowing =>
      'Płatność nastąpi, gdy płacący go zeskanuje. Potem pojawi się w Aktywności.';

  @override
  String get phoneQrAimAnswer =>
      'Skieruj aparat na kod odpowiedzi na drugim urządzeniu.';

  @override
  String get phoneSendSearchHint => 'Nazwa, adres lub link';

  @override
  String get phoneSendNewToYou => 'Nowy dla ciebie';

  @override
  String phoneSendNotSavedPaid(Object date) {
    return 'Niezapisany · zapłacono $date';
  }

  @override
  String get phoneSendNoAddressSub => 'Zapłać osobiście lub plikiem';

  @override
  String get phoneSendNoAddressTitle => 'Zapłać bez adresu';

  @override
  String get phoneSendNoAddressBody =>
      'Utwórz płatność tutaj, odbiorca na nią odpowiada i gotowe. Można ją anulować, dopóki nie wróci odpowiedź.';

  @override
  String get phoneSendInPerson => 'Osobiście';

  @override
  String get phoneSendInPersonSub => 'Pokaż kod urządzeniu obok';

  @override
  String get phoneSendWithFile => 'Plikiem';

  @override
  String get phoneSendWithFileSub =>
      'Wyślij w dowolnej aplikacji; odbiorca odeśle plik';

  @override
  String get phoneSendAddContact => 'Zapisz jako kontakt';

  @override
  String get phoneSendAddressCheck =>
      'Sprawdź pierwsze i ostatnie sześć znaków z osobą, której płacisz.';

  @override
  String get phoneSendReviewTitle => 'Sprawdź';

  @override
  String get phoneSendMoreDetails => 'Więcej szczegółów';

  @override
  String phoneSendOver(Object amount) {
    return 'O $amount więcej, niż możesz wysłać. Dotknij „Maks.”, by wysłać wszystko.';
  }

  @override
  String phoneSendMaxNote(Object fee) {
    return 'Wszystko, co masz, minus opłata $fee';
  }

  @override
  String get phoneSendViewPayment => 'Zobacz płatność';

  @override
  String phoneSendOnItsWayTo(Object name) {
    return 'W drodze, odbiorca: $name';
  }

  @override
  String get phoneSendTheirOffline => 'portfel odbiorcy może być offline';

  @override
  String get phoneSendTheirOnline => 'portfel odbiorcy musi być otwarty';

  @override
  String get phoneTourOffer => 'Chcesz krótki przewodnik po portfelu?';

  @override
  String get phoneQrDoneScanned => 'Odbiorca zeskanował ten kod';

  @override
  String get phoneQrDoneAnswerRead => 'Odczytano odpowiedź';

  @override
  String get phoneQrDoneCodeRead => 'To urządzenie zeskanowało kod płacącego';

  @override
  String get phoneQrDoneAnswerSeen => 'Płacący zeskanował kod odpowiedzi';

  @override
  String get phoneQrDoneFinishes =>
      'Zakończy się samo. Możesz schować urządzenie.';

  @override
  String get phoneProgWaitingAnswer => 'Czeka, aż portfel odbiorcy odpowie';

  @override
  String phoneProgWaitingAnswerNamed(String name) {
    return 'Czeka, aż portfel kontaktu $name odpowie';
  }

  @override
  String get phoneContactsYouPaid => 'Zapłacono';

  @override
  String get phoneContactsPaidYou => 'Odebrano';

  @override
  String phoneContactsArriving(int count) {
    return '$count płatności w drodze';
  }

  @override
  String get phoneContactsNow => 'Teraz';

  @override
  String phoneContactsWaitingAnswer(String who) {
    return 'Czeka, aż odpowie portfel kontaktu $who';
  }

  @override
  String phoneProgAtTime(String time) {
    return 'o $time';
  }

  @override
  String get phoneSettingsFailover => 'Automatyczna zmiana węzła';

  @override
  String get phoneSettingsModeNormalLine =>
      'Łączy się bezpośrednio z węzłem, skrzynkami, serwerem Epicbox i innymi usługami';

  @override
  String get phoneSettingsModeTorLine => 'Wszystko idzie przez Tor. Wolniej.';

  @override
  String get phoneSettingsModeNodeLine =>
      'Łączy się tylko węzeł. Skrzynki, Epicbox, linki i sprawdzanie cen są wyłączone.';

  @override
  String get phoneSettingsModeKillLine =>
      'Nic się nie łączy. Płatności są dokańczane offline i publikowane z innego urządzenia.';

  @override
  String get phoneSettingsAdvIntro =>
      'Każdy przełącznik pokazuje kolejną część portfela, na jej miejscu. Nic zapisanego się nie zmienia.';

  @override
  String get phoneSettingsAdvShows => 'Pokaż więcej';

  @override
  String get phoneSettingsConfirmationsLine =>
      'Liczba bloków, po której płatność można wydać';

  @override
  String get phoneHelpSecStart => 'Pierwsze kroki';

  @override
  String get phoneHelpSecHow => 'Jak działają płatności';

  @override
  String get phoneHelpSecNetwork => 'Sieci i prywatność';

  @override
  String get phoneHelpSecSafety => 'Bezpieczeństwo';

  @override
  String get phoneHelpSecMaintenance => 'Konserwacja';

  @override
  String get phoneHelpSecTrouble => 'Gdy coś jest nie tak';

  @override
  String get phoneRestoreTitle => 'Przywróć portfel';

  @override
  String phoneRestoreWordsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dotąd $count słowa.',
      many: 'Dotąd $count słów.',
      few: 'Dotąd $count słowa.',
      one: 'Dotąd $count słowo.',
    );
    return '$_temp0 Fraza odzyskiwania ma 12, 15, 18, 21 lub 24.';
  }

  @override
  String get phoneRestoreStartNote =>
      'Wyszukiwanie monet zaczyna się od tego miesiąca. Jeśli nie masz pewności, wybierz wcześniejszy: późniejszy może pominąć monety. Starszy miesiąc oznacza dłuższe wyszukiwanie.';

  @override
  String get phoneSendRouteEpicbox => 'Adres Epicbox';

  @override
  String get phoneSendNoteLabel => 'Notatka';

  @override
  String phoneSendReviewHintOffline(String name) {
    return 'Portfel kontaktu $name może być offline. Płatność zakończy się, gdy zostanie otwarty.';
  }

  @override
  String get phoneSendHelpTitle => 'Jak działa wysyłanie';

  @override
  String get phoneSendHelpStep1 => 'Wybierasz, do kogo i ile';

  @override
  String get phoneSendHelpStep1Sub =>
      'Nic nie opuszcza tego portfela przed sprawdzeniem i wpisaniem PIN-u.';

  @override
  String get phoneSendHelpStep2 => 'Portfel odbiorcy odpowiada';

  @override
  String get phoneSendHelpStep2Sub =>
      'Płatność wymaga obu portfeli. Przez Epicbox portfel odbiorcy może odpowiedzieć później, przy następnym otwarciu.';

  @override
  String get phoneSendHelpStep3 => 'Sieć ją potwierdza';

  @override
  String get phoneSendHelpStep3Sub =>
      'Po kilku potwierdzeniach odbiorca może ją wydać.';

  @override
  String get phoneProgArrived => 'Dotarła';

  @override
  String get phoneProgFinishesByItself =>
      'Zakończy się samo. Możesz opuścić ten ekran.';

  @override
  String get phoneProgReadyToSpend => 'Gotowe do wydania';

  @override
  String get phoneKitPickerSaveFailed => 'Nie zapisano. Spróbuj ponownie.';

  @override
  String get phoneTxCancelledByUser =>
      'Monety wróciły do salda. Nic nie zostało zapłacone.';

  @override
  String get phoneTxCancelledIncoming =>
      'Jeśli nadawca opublikuje płatność później, i tak dotrze.';

  @override
  String get phoneHomeFirstPayment => 'Pierwsza płatność';

  @override
  String get phoneHomeFirstPaymentHint => 'Pojawi się tutaj, gdy dotrze';

  @override
  String get deskOvRequest => 'Poproś';

  @override
  String get deskOvInMotion => 'W toku';

  @override
  String deskOvSendTo(String name) {
    return 'Wyślij do: $name';
  }

  @override
  String get deskOvFieldHint => 'Wpisz nazwę, kwotę, adres lub kod płatności';

  @override
  String get deskOnbWelcomeFactAccount => 'Bez rejestracji';

  @override
  String get deskOnbWelcomeFactAccountText =>
      'Portfel działa bez konta, adresu e-mail ani numeru telefonu.';

  @override
  String get deskOnbWelcomeFactLink => 'Płać jednym linkiem';

  @override
  String get deskOnbWelcomeFactLinkText =>
      'Linki epic1 i Epicbox dostarczają płatności, zapieczętowane między sparowanymi kontaktami.';

  @override
  String get deskOnbWelcomeFactNode => 'Własny węzeł, opcjonalnie';

  @override
  String get deskOnbWelcomeFactNodeText =>
      'Portfel może uruchomić go na tym komputerze. Publiczny węzeł też działa.';

  @override
  String get deskOnbUnlockLead => 'Wpisz hasło, aby otworzyć ten portfel.';

  @override
  String get deskOvLast30 => 'Ostatnie 30 dni';

  @override
  String get deskOvIn => 'wpłynęło';

  @override
  String get deskOvOut => 'wypłynęło';

  @override
  String deskSendSummaryTo(String name) {
    return 'odbiorca: $name';
  }

  @override
  String get deskPairNameTitle => 'Nazwa pokazywana po sparowaniu';

  @override
  String get deskPairNameDesc =>
      'Sparowany portfel pokazuje tę nazwę przy zapieczętowanych płatnościach i fakturach. Zostaw puste, aby sparować bez nazwy.';

  @override
  String get deskPairNameField => 'Pokazywana nazwa';

  @override
  String get deskSendPickSendTitle => 'Wyślij do kontaktu';

  @override
  String get deskSendPickSendDesc =>
      'Sparowane kontakty dostają zapieczętowaną płatność. Pozostałym płatność idzie na zapisany adres.';

  @override
  String deskSendPickSendTo(String name) {
    return 'Wyślij do: $name';
  }

  @override
  String deskSendPickChooseName(String name) {
    return 'Wybierz: $name';
  }

  @override
  String get deskSendPickChoose => 'Wybierz';

  @override
  String get deskLicTitle => 'Teksty licencji';

  @override
  String get deskLicDesc =>
      'BT Wallet i części, z których jest zbudowany, każda ze swoją licencją. Otwórz jedną, aby przeczytać ją w całości.';

  @override
  String deskLicSearch(int count) {
    return 'Szukaj wśród $count pakietów';
  }

  @override
  String get deskLicNone => 'Żaden pakiet nie ma tego w nazwie.';

  @override
  String get deskSetLndMoveFrom => 'Skąd';

  @override
  String get deskSetLndMoveTo => 'Dokąd';

  @override
  String get deskSetLndMoveFree => 'Wolne tam';

  @override
  String get deskSetLndMoveFreshNote =>
      'Opcja „Zacznij tam od nowa” zamiast tego pobiera łańcuch ponownie do nowego folderu.';

  @override
  String deskSetRecvEpboxOffSent(String time) {
    return 'Wysłano $time · czeka na odpowiedź';
  }

  @override
  String get deskSetRecvEpboxOffNote =>
      'Płatności wysłane na stary adres Epicbox czekają na serwerze, aż zostanie włączony.';

  @override
  String get deskSetRecvEpboxKeepOn => 'Zostaw włączony';

  @override
  String get deskFinCardTitle => 'Dokończ płatność';

  @override
  String get deskFinCardLead =>
      'Otwórz plik odpowiedzi odesłany przez odbiorcę. Portfel dokończy płatność i opublikuje ją w sieci.';

  @override
  String get deskFinScanLink => 'Zeskanuj kod QR odpowiedzi';

  @override
  String get deskFinPasteLink => 'Wklej jako tekst';

  @override
  String get deskFinPasteEmpty =>
      'Nie ma czego wkleić: najpierw skopiuj odpowiedź';

  @override
  String get deskSetLnodePortsHint =>
      'Przycisk „Zapisz” włączy się, gdy zmieni się port.';

  @override
  String get deskSendPickKeyMove => 'Wybór';

  @override
  String get deskSendPickKeySend => 'Wyślij do wybranego';

  @override
  String get deskSendPickKeyTake => 'Użyj wybranego';

  @override
  String get deskLicEmpty => 'Ta wersja nie zawiera tekstów licencji.';

  @override
  String get deskLicKeyOpen => 'Otwórz pakiet';

  @override
  String get deskOnbKeyNextCreate => 'Następne pole, potem utwórz';

  @override
  String get deskOnbKeyNextRestore => 'Następne pole, potem przywróć';

  @override
  String get deskOnbKeyNextSet => 'Następne pole, potem ustaw';

  @override
  String get deskOnbKeyNextImport => 'Następne pole, potem importuj';

  @override
  String get errorCancelledOnRelay =>
      'Druga strona anulowała tę płatność, więc jest anulowana także tutaj.';

  @override
  String get phoneSendMaxNoteNoFee => 'Wszystko, co masz, minus opłata';

  @override
  String get phoneSendReviewHintOfflineNoName =>
      'Portfel odbiorcy może być offline. Płatność zakończy się, gdy portfel zostanie otwarty.';

  @override
  String get phoneRestoreUseHeight => 'Zamiast tego podaj wysokość bloku';

  @override
  String get phoneRestoreUseMonth => 'Zamiast tego wybierz miesiąc';

  @override
  String phonePairUnnamedShort(String code) {
    return 'Portfel $code';
  }

  @override
  String phonePairSeenAsEmptyShows(String label) {
    return 'Gdy pole jest puste, kontakt widzi: $label.';
  }

  @override
  String get phoneBalanceAvailableNow => 'Dostępne teraz';

  @override
  String get phoneBalanceArriving => 'Nadchodzące';

  @override
  String phoneBalanceChangeNote(int target) {
    return 'Płatność zużywa całe monety. Reszta wraca do salda po $target potwierdzeniach od chwili, gdy płatność trafi do bloku, czyli po ok. $target min. Jeśli płatność zostanie anulowana, wraca cała kwota.';
  }

  @override
  String get deskRecvAskOpen => 'Poproś o kwotę';

  @override
  String get deskRecvAskAmount => 'Kwota';

  @override
  String get deskRecvAskNote => 'Notatka';

  @override
  String get deskRecvAskHint =>
      'Kod zawiera teraz adres tego portfela i tę kwotę. Kto go zeskanuje lub wklei, płaci temu portfelowi jak zwykle, z wpisaną kwotą.';

  @override
  String get deskRecvAskCopy => 'Kopiuj link';

  @override
  String get deskRecvAskClose => 'Wróć do adresu';

  @override
  String get phoneRecvAnyoneAddress => 'Każdy, z tym adresem';

  @override
  String get phoneRecvAnyoneAddressLine =>
      'Kod z adresem tego portfela i kwotą';

  @override
  String phoneRecvLinkLead(String amount) {
    return 'Pokaż ten kod lub udostępnij link. Kto go zeskanuje lub wklei, płaci temu portfelowi jak zwykle, z wpisaną kwotą $amount.';
  }

  @override
  String get phoneRecvLinkQrLabel => 'Adres tego portfela z kwotą jako kod QR';

  @override
  String get announcementsTitle => 'Ogłoszenia';

  @override
  String get announcementsHint =>
      'Krótkie wiadomości od BT Labs między wersjami, podpisane przez BT Labs. Wyłączone: nie są sprawdzane.';

  @override
  String get announcementDismiss => 'Zamknij';

  @override
  String get announcementOpensInBrowser => 'otwiera się w przeglądarce';

  @override
  String get deskSetGrpAnnouncements => 'Od BT Labs';

  @override
  String get deskSetSynAnnouncements =>
      'ogłoszenia, ogloszenia, nowości, wiadomości, komunikaty, bt labs';

  @override
  String get deskE1ErrCodeWrongNetwork => 'Ten kod dotyczy innej sieci.';

  @override
  String get deskE1ErrNotInPerson =>
      'Portfel nie może opłacić ani sprawdzić tego kodu.';

  @override
  String get pairRefusesInvoices => 'Portfel tego kontaktu nie opłaca faktur.';

  @override
  String pairRefusesInvoicesTitle(String name) {
    return 'Portfel kontaktu $name nie opłaca faktur.';
  }

  @override
  String get pairRefusesInvoicesBody =>
      'Nic nie zostało wysłane. Zamiast tego poproś o płatność na adres tego portfela.';

  @override
  String get pairNotVerified => 'Ten kontakt nie jest jeszcze zweryfikowany.';

  @override
  String pairNotVerifiedTitle(String name) {
    return 'Kontakt $name nie jest jeszcze zweryfikowany.';
  }

  @override
  String get pairNotVerifiedBody =>
      'Nic nie zostało wysłane. Faktury można wysyłać tylko między zweryfikowanymi kontaktami. Najpierw zweryfikujcie się nawzajem.';

  @override
  String reqSealedNotVerified(String name) {
    return 'Kontakt $name nie jest zweryfikowany. Zweryfikuj kontakt $name, aby mieć pewność, że faktura pochodzi od kontaktu $name.';
  }

  @override
  String get deskInvIssuerFailed =>
      'Faktura nie została wysłana. Nic się nie zmieniło; spróbuj ponownie.';

  @override
  String get deskKitQrEnlarge => 'Powiększ kod QR';

  @override
  String get deskKitQrCode => 'Kod QR';

  @override
  String get deskConJoinButton => 'Otwórz książkę adresową';

  @override
  String get deskConJoinDesc =>
      'Wpisz hasło innego portfela, który korzysta z książki adresowej.';

  @override
  String get deskConJoinWallet => 'Portfel';

  @override
  String get deskConJoinPassword => 'Hasło';

  @override
  String get deskConJoinDone => 'Książka adresowa otwarta';

  @override
  String deskHomeSendTo(String amount, String name) {
    return 'Wyślij $amount do: $name';
  }

  @override
  String deskHomeSendAmount(String amount) {
    return 'Wyślij $amount';
  }

  @override
  String get deskHomeSendOnly => 'Wyślij';

  @override
  String deskHomeRequestFrom(String amount, String name) {
    return 'Poproś o $amount: $name';
  }

  @override
  String deskHomeRequestAmount(String amount) {
    return 'Poproś o $amount';
  }

  @override
  String deskHomeRequestName(String name) {
    return 'Poproś: $name';
  }

  @override
  String get deskHomeRequestOnly => 'Poproś';

  @override
  String deskHomeMaxAmount(String amount) {
    return '$amount (maks.)';
  }

  @override
  String get deskHomeMaxWord => 'maks.';

  @override
  String get deskHomeOpenCode => 'Otwórz ten kod w Wyślij';

  @override
  String deskHomeNoMatch(String text) {
    return 'Żaden kontakt ani adres nie pasuje do „$text”';
  }

  @override
  String deskHomeOver(String spendable) {
    return 'Więcej niż dostępne ($spendable)';
  }

  @override
  String deskHomeFee(String fee, String after) {
    return 'Opłata $fee · Saldo po: $after';
  }

  @override
  String deskHomeMessage(String text) {
    return 'Wiadomość: $text';
  }

  @override
  String get deskHomeRequestsOff => 'Faktury są wyłączone.';

  @override
  String deskHomeNotPayer(String name) {
    return '$name nie ma sparowanego portfela, do którego można wysłać prośbę. Prośba otworzy się bez płacącego.';
  }

  @override
  String get deskSysNoticeTitle => 'Otrzymano płatność';

  @override
  String get deskSysNoticeOpen => 'Otwórz';

  @override
  String get deskSetSystemNotices => 'Powiadomienia systemowe';

  @override
  String get deskSetSynSystemNotices =>
      'powiadomienia, alert, komunikat, baner, wyskakujące, płatność otrzymana, pulpit';

  @override
  String get deskE1PhSetLine => 'Linki, kody osobiste i pliki';

  @override
  String get deskPaySentTitle => 'Płatność wysłana';

  @override
  String get deskPaySentBody =>
      'Widać ją na ekranie Start i w Aktywności, aż się zakończy.';

  @override
  String get deskPaySentWaiting => 'Oczekiwanie na portfel odbiorcy';

  @override
  String get deskPaySentPosted => 'Opublikowana w sieci, czeka na blok';

  @override
  String deskPairDomainChecking(String domain) {
    return 'Sprawdzanie $domain…';
  }

  @override
  String deskPairDomainVerifiedBody(String name, String domain) {
    return '$domain potwierdza, że to portfel kontaktu $name. Nie trzeba porównywać słów.';
  }

  @override
  String deskPairVerifiedByDomain(String domain) {
    return 'Zweryfikowano przez $domain';
  }

  @override
  String get deskBarPublicNode => 'Węzeł publiczny';

  @override
  String get deskNodeUsingPublic => 'W użyciu węzeł publiczny';

  @override
  String deskNodeTipCatchingUp(String host) {
    return 'W użyciu $host · węzeł lokalny nadrabia';
  }

  @override
  String deskNodeTipNotSyncing(String host) {
    return 'W użyciu $host · węzeł lokalny się nie synchronizuje';
  }

  @override
  String get deskNodeCatchingUp => 'węzeł lokalny nadrabia';

  @override
  String deskNodeCatchingUpPct(String percent) {
    return 'węzeł lokalny nadrabia $percent';
  }

  @override
  String get deskNodeCatchingUpNote =>
      'Węzeł lokalny nadrabia. Portfel sam do niego wróci, gdy będzie zsynchronizowany.';

  @override
  String deskNodeCatchingUpNotePct(String percent) {
    return 'Węzeł lokalny nadrabia $percent. Portfel sam do niego wróci, gdy będzie zsynchronizowany.';
  }

  @override
  String get deskNodeNotSyncing => 'Węzeł lokalny się nie synchronizuje';

  @override
  String deskNodeNotSyncingNote(int minutes) {
    return 'Węzeł lokalny się nie synchronizuje: brak postępu od $minutes min. Ponowne uruchomienie często pomaga.';
  }

  @override
  String deskSetLnodeNotSyncingText(int minutes) {
    return 'Brak postępu od $minutes min. Ponowne uruchomienie często pomaga.';
  }

  @override
  String get deskNodeRestart => 'Restartuj węzeł';

  @override
  String get deskNodeMarkerNotSyncing => 'brak synchronizacji';

  @override
  String deskPairDomainCheckingNote(String domain) {
    return 'Jeśli $domain potwierdzi ten portfel, nie trzeba porównywać słów.';
  }

  @override
  String deskPairDomainRefused(String domain) {
    return '$domain nie potwierdza tego portfela.';
  }

  @override
  String get deskRecvCopyEpic1 => 'Kopiuj adres epic1';

  @override
  String get deskE1FromLink => 'Z linku';

  @override
  String deskE1SendLinkAsks(String amount) {
    return 'Link prosi o $amount';
  }

  @override
  String get deskE1PaymentLink => 'Link płatności';

  @override
  String get deskE1RequestLink => 'Link z prośbą o płatność';

  @override
  String get deskRecvRequestQrLabel => 'Kod QR linku z prośbą o płatność';

  @override
  String get deskRecvInvoiceLine => 'Do sparowanego kontaktu';

  @override
  String get deskRecvAskHelper =>
      'Wypełnia ekran Wyślij płacącego. Płacący może zmienić oba pola.';

  @override
  String get deskRecvClearRequestSem => 'Wyczyść kwotę i wiadomość';

  @override
  String get deskRecvQrPayment => 'link płatności';

  @override
  String get deskRecvQrRequest => 'link z prośbą o płatność';

  @override
  String get deskE1AddrChangedPhTitle => 'Adres epic1 się zmienił';

  @override
  String get deskE1AddrChangedText =>
      'Linki i kody udostępnione przed tą aktualizacją już nie działają. Udostępnij adres ponownie.';

  @override
  String get deskMbTitle => 'Skrzynki';

  @override
  String get deskMbHelpSem => 'O skrzynkach';

  @override
  String get deskMbFieldLabel => 'Skrzynka';

  @override
  String get deskMbReadsAll => 'Ten portfel czyta każdą skrzynkę z listy.';

  @override
  String get deskMbProbeTls => 'Bezpieczne połączenie';

  @override
  String get deskMbProbeGreeting => 'Powitanie Epicmail';

  @override
  String get deskMbProbePush => 'Push';

  @override
  String get deskMbProbeOk => 'OK';

  @override
  String get deskMbProbeNoAnswer => 'Brak odpowiedzi';

  @override
  String get deskMbProbeNotOffered => 'Nieoferowany';

  @override
  String get deskMbProbeNotChecked => 'Nie sprawdzono';

  @override
  String deskMbProbeLine(String step, String result) {
    return '$step: $result';
  }

  @override
  String deskMbProbeFailedTitle(String host) {
    return 'Skrzynka $host nie przeszła testu';
  }

  @override
  String get deskMbProbeFailedText =>
      'Można ją mimo to dodać. Jej stan widać na liście.';

  @override
  String get deskMbAddAnyway => 'Dodaj mimo to';

  @override
  String get deskMbStateOk => 'Połączono · push włączony';

  @override
  String get deskMbStateNoPush => 'Połączono · bez push';

  @override
  String deskMbStateDown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n błędu',
      many: '$n błędów',
      few: '$n błędy',
      one: '$n błąd',
    );
    return 'Nie odpowiada · $_temp0';
  }

  @override
  String get deskMbStateConnecting => 'Łączenie…';

  @override
  String deskMbLastSuccess(String when) {
    return 'Ostatni udany odczyt $when';
  }

  @override
  String deskMbLastSuccessBy(String operator, String when) {
    return '$operator · Ostatni udany odczyt $when';
  }

  @override
  String get deskMbNoSuccessYet => 'Jeszcze bez udanego odczytu';

  @override
  String get deskMbNotAnAddress =>
      'To nie jest adres skrzynki. Użyj host lub host:port.';

  @override
  String get deskMbRefusedLocal =>
      'Nie dodano: inne portfele nie połączą się ze skrzynką pod adresem lokalnym lub prywatnym.';

  @override
  String get deskMbFull => 'Lista jest pełna. Najpierw usuń jedną skrzynkę.';

  @override
  String get deskMbLastDefaultTitle => 'Usunąć ostatnią domyślną skrzynkę?';

  @override
  String get deskMbLastDefaultText =>
      'Bez domyślnej skrzynki zapłacić temu portfelowi mogą tylko portfele, które mają na liście jedną z jego skrzynek. Przy płatności linkiem epic1 trzeba wtedy podać skrzynkę odbiorcy.';

  @override
  String get deskMbNoneReachableTitle =>
      'Nie można połączyć się z żadną skrzynką';

  @override
  String get deskMbNoneReachableText =>
      'Płatności i wiadomości czekają, aż któraś odpowie.';

  @override
  String get deskMbHelp1 =>
      'Skrzynka to serwer, który przechowuje płatności i wiadomości, dopóki ten portfel ich nie odczyta.';

  @override
  String get deskMbHelp2 =>
      'Portfel sam wybiera z tej listy. Dwa portfele potrzebują jednej wspólnej skrzynki, aby się połączyć.';

  @override
  String get deskMbHelp3 =>
      'Skrzynka, która przestaje odpowiadać, zostaje na liście. W tym czasie pocztę obsługują pozostałe skrzynki.';

  @override
  String get deskMbHelp4 =>
      'Bez push: skrzynka nie zaproponowała powiadamiania portfela o nowej poczcie. Portfel zapyta ponownie później.';

  @override
  String get deskMbHelp5 => 'Stary adres Epicbox ma własne ustawienie serwera.';

  @override
  String get deskRecvNoMailbox => 'Nie można połączyć się z żadną skrzynką.';

  @override
  String get deskNsmTitle => 'Brak wspólnej skrzynki';

  @override
  String get deskNsmBody =>
      'Nic nie wysłano. Ten portfel nie ma na liście domyślnej skrzynki. Płacący i odbiorca potrzebują jednej wspólnej skrzynki.';

  @override
  String get deskNsmFieldLabel => 'Skrzynka odbiorcy';

  @override
  String get deskNsmFieldHint => 'host lub host:port';

  @override
  String get deskNsmFieldHelp =>
      'Zostanie dodana do listy skrzynek tego portfela.';

  @override
  String get deskNsmDefaults => 'Domyślne skrzynki';

  @override
  String get deskNsmAddAndPay => 'Dodaj i zapłać';

  @override
  String get deskNsmAddAnywayAndPay => 'Dodaj mimo to i zapłać';

  @override
  String get deskMbStateNoMux => 'Bez push · nieużywana';

  @override
  String get deskE1ErrOlderVersion =>
      'Utworzono w starszej wersji aplikacji i nie da się już odczytać. Użyj starego adresu Epicbox albo adresu lub linku epic1 z zaktualizowanej aplikacji.';

  @override
  String deskErrNotDeliveredRefused(String relay) {
    return 'Nie dostarczono: serwer $relay jej nie przyjął. Płatność czeka w Aktywności; anuluj ją tam, aby odblokować monety.';
  }

  @override
  String deskErrRelayRefused(String relay) {
    return 'Serwer $relay jej nie przyjął.';
  }

  @override
  String get deskInvNoticeSendDeclined =>
      'Monety wróciły do salda. Odbiorca odrzucił płatność.';

  @override
  String get deskInvNoticePaymentRefused =>
      'Płatność przychodząca nie została przyjęta: w tym portfelu zbyt wiele płatności czeka, aż nadawcy je dokończą. Można ją wysłać ponownie, gdy część z nich się zakończy.';

  @override
  String get deskInvNoticePaymentRefusedSender =>
      'Płatność przychodząca nie została przyjęta: zbyt wiele płatności od tego samego nadawcy czeka, aż je dokończy. Można ją wysłać ponownie, gdy część z nich się zakończy.';

  @override
  String deskInvNoticePaymentRefusedFrom(String who) {
    return 'Nie przyjęto płatności (nadawca: $who): w tym portfelu zbyt wiele płatności czeka, aż nadawcy je dokończą. Można ją wysłać ponownie, gdy część z nich się zakończy.';
  }

  @override
  String deskInvNoticePaymentRefusedSenderFrom(String who) {
    return 'Nie przyjęto płatności (nadawca: $who): zbyt wiele płatności od tego nadawcy czeka, aż je dokończy. Można ją wysłać ponownie, gdy część z nich się zakończy.';
  }

  @override
  String deskMbCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n skrzynki',
      many: '$n skrzynek',
      few: '$n skrzynki',
      one: '$n skrzynka',
    );
    return '$_temp0';
  }

  @override
  String get deskFinPostedBeforeText =>
      'Ta płatność została już wcześniej sfinalizowana i opublikowana. Nic nie wysłano ponownie. Śledź ją w Aktywności.';

  @override
  String deskImpSignedBeforeText(String file) {
    return 'Ten plik płatności został już wcześniej podpisany. Tę samą odpowiedź zapisano ponownie jako $file. Odeślij ją nadawcy, jeśli jeszcze jej nie ma.';
  }

  @override
  String deskTfSignedBefore(String path) {
    return 'Podpisano już wcześniej. Odpowiedź zapisano ponownie w $path';
  }

  @override
  String get deskCoTitle => 'Prośba o płatność';

  @override
  String deskCoRequestedBy(String domain) {
    return 'Prośba od $domain';
  }

  @override
  String get deskCoUnknownRequester => 'Nadawca prośby nieznany';

  @override
  String get deskCoDomainChecked => 'Domena sprawdzona';

  @override
  String deskCoApproveOnlyAt(String domain) {
    return 'Zatwierdź tylko wtedy, gdy właśnie płacisz w $domain.';
  }

  @override
  String get deskCoCaution =>
      'Ta prośba nie dowodzi, która strona ją utworzyła. Zatwierdź tylko wtedy, gdy ta płatność wyszła od Ciebie.';

  @override
  String get deskCoAmount => 'Kwota';

  @override
  String get deskCoNetworkFee => 'Opłata sieciowa';

  @override
  String deskCoExpiresIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wygasa za około $count minuty',
      many: 'Wygasa za około $count minut',
      few: 'Wygasa za około $count minuty',
      one: 'Wygasa za około $count minutę',
    );
    return '$_temp0';
  }

  @override
  String deskCoAnswerGoesTo(String host) {
    return 'Odpowiedź trafi do $host';
  }

  @override
  String get deskCoShopCompletes =>
      'Sklep dokończy płatność. Możesz już zamknąć portfel.';

  @override
  String get deskCoApprove => 'Zatwierdź';

  @override
  String get deskCoDecline => 'Odrzuć';

  @override
  String deskCoChecking(String domain) {
    return 'Sprawdzanie $domain…';
  }

  @override
  String deskCoKeyChanged(String domain) {
    return '$domain podpisała tę prośbę nowym kluczem. Strona może zmienić klucz, ale ktoś może też się pod nią podszywać.';
  }

  @override
  String get deskCoKeyChangedConfirm => 'Zatwierdzić z nowym kluczem?';

  @override
  String deskCoKeyChangedConfirmBody(String domain) {
    return 'Zatwierdź tylko wtedy, gdy właśnie płacisz w $domain. Portfel zapamięta wtedy nowy klucz.';
  }

  @override
  String get deskCoExpired => 'Ta prośba wygasła. Nic nie zostało zapłacone.';

  @override
  String get deskCoNotOpened => 'Prośba nie została otwarta';

  @override
  String get deskCoWhyNoClaim =>
      'Link musi wskazywać, która strona utworzyła prośbę. Ten tego nie robi. Nic nie zostało zapłacone.';

  @override
  String deskCoWhyNotChecked(String domain) {
    return 'Portfel nie mógł sprawdzić $domain. Nic nie zostało zapłacone. Spróbuj ponownie lub poproś sklep o nowy link.';
  }

  @override
  String deskCoWhyFalseClaim(String domain) {
    return '$domain nie potwierdziła tej prośby. Ktoś może podszywać się pod tę stronę. Nic nie zostało zapłacone.';
  }

  @override
  String get deskCoWhyBadLink =>
      'Ten link nie jest prośbą o płatność, którą portfel potrafi odczytać. Nic nie zostało zapłacone.';

  @override
  String deskCoApproved(String domain) {
    return 'Zatwierdzono. Czekamy, aż $domain dokończy płatność.';
  }

  @override
  String get deskCoApprovedUnknown =>
      'Zatwierdzono. Czekamy, aż sklep dokończy płatność.';

  @override
  String deskCoReference(String code) {
    return 'Numer $code';
  }

  @override
  String get deskCoRefusedTitle => 'Płatność odrzucona';

  @override
  String get deskCoRefusedFinalized =>
      'Sklep przyjął już inną odpowiedź dla tego zamówienia.';

  @override
  String get deskCoRefusedExpired =>
      'Prośba wygasła, zanim sklep otrzymał odpowiedź.';

  @override
  String get deskCoRefusedSpent =>
      'Monety tej płatności zostały wydane gdzie indziej.';

  @override
  String get deskCoRefusedBad => 'Sklep nie mógł użyć tej odpowiedzi.';

  @override
  String get deskCoRefusedOther => 'Sklep odrzucił płatność.';

  @override
  String get deskCoCancelFailed =>
      'Portfel nie mógł odzyskać monet. Spróbuj „Odzyskaj monety” w Aktywności albo poczekaj: monety wrócą do salda, gdy płatność wygaśnie.';

  @override
  String deskCoPaymentTo(String domain) {
    return 'Płatność dla $domain';
  }

  @override
  String get deskCoPaymentToUnknown => 'Płatność dla nieznanego nadawcy prośby';

  @override
  String get txCheckoutMethod => 'Sklep';

  @override
  String get deskCoStatusWaiting => 'Czeka na sklep';

  @override
  String get deskCoStatusPosted => 'Opublikowana przez sklep';

  @override
  String deskCoPosted(String domain) {
    return 'Płatność opublikowana przez $domain. Czekamy, aż trafi do bloku.';
  }

  @override
  String get deskCoPostedUnknown =>
      'Płatność opublikowana przez sklep. Czekamy, aż trafi do bloku.';

  @override
  String get deskCoStatusRefused => 'Odrzucona';

  @override
  String get deskCoStatusExpired => 'Wygasła';

  @override
  String get deskCoExpiredDetail =>
      'Monety wróciły do salda. Sklep nie dokończył płatności na czas.';

  @override
  String get deskCoRefusedDetail =>
      'Monety wróciły do salda. Sklep odrzucił płatność.';

  @override
  String get deskCoCancelPayment => 'Anuluj płatność';

  @override
  String get deskCoCancelled =>
      'Twoja płatność została anulowana. Nic nie zostało zapłacone.';

  @override
  String get deskCoTorOnly =>
      'Sklep jest nieosiągalny, gdy portfel używa tylko Tor. „Odzyskaj monety” uwalnia środki od razu za opłatą sieciową, inaczej wrócą, gdy płatność wygaśnie.';

  @override
  String get deskCoRefusedCancelled => 'Sklep anulował tę prośbę.';

  @override
  String get phoneHomeShowPrice => 'Pokaż cenę 1 EPIC';

  @override
  String get phoneHomeShowValue => 'Pokaż wartość salda';

  @override
  String get deskConBtLabsNote => 'BT Labs, twórcy tego portfela.';

  @override
  String get deskOvEmptyHintEpic1 =>
      'Udostępnij adres epic1, aby odebrać pierwsze EPIC.';

  @override
  String deskKitPasswordShow(String keys) {
    return 'Pokaż hasło ($keys)';
  }

  @override
  String deskKitPasswordHide(String keys) {
    return 'Ukryj hasło ($keys)';
  }

  @override
  String get deskRecvCodeSwitch => 'Pokazywany adres';

  @override
  String get phoneRecvOtherCodeLine => 'Pokaż jego kod QR';

  @override
  String get deskSetAcctPayPassword => 'Pytaj o hasło przy płatnościach';

  @override
  String get deskSetAcctPayPasswordHint =>
      'Przed każdym wysłaniem i płatnością. Tylko ten portfel.';

  @override
  String get deskSetAcctPayOffTitle => 'Płacić bez hasła?';

  @override
  String get deskSetAcctPayOffBody =>
      'Każdy przy tym komputerze, gdy portfel jest odblokowany, może wysłać Twoje EPIC. Odblokowanie nadal wymaga hasła.';

  @override
  String get deskSetAcctPayOffKeep => 'Nadal pytaj';

  @override
  String get deskSetAcctPayOffConfirm => 'Wyłącz';

  @override
  String get phoneSettingsPayPin => 'Pytaj o PIN przy płatnościach';

  @override
  String get phoneSettingsPayPassphrase => 'Pytaj o hasło przy płatnościach';

  @override
  String get phoneSettingsPayPinLine => 'Przed każdym wysłaniem i płatnością';

  @override
  String get phoneSettingsPayOffTitle => 'Płacić bez PIN-u?';

  @override
  String get phoneSettingsPayOffTitlePassphrase => 'Płacić bez hasła?';

  @override
  String get phoneSettingsPayOffBody =>
      'Płatności wychodzą bez PIN-u. Odblokowanie nadal go wymaga.';

  @override
  String get phoneSettingsPayOffBodyPassphrase =>
      'Płatności wychodzą bez hasła. Odblokowanie nadal go wymaga.';

  @override
  String get phoneSettingsPayOffKeep => 'Nadal pytaj';

  @override
  String get phoneSettingsPayOffConfirm => 'Wyłącz';

  @override
  String get phoneSettingsPayOffPinReason =>
      'Wpisz PIN, aby przestać o niego pytać przy płatnościach.';

  @override
  String get phoneSettingsPayOffPassphraseReason =>
      'Wpisz hasło, aby przestać o nie pytać przy płatnościach.';

  @override
  String get deskSetSynPayPassword =>
      'pin, hasło, potwierdź, wyślij, zapłać, zatwierdź, bez hasła';

  @override
  String deskInvPayerApproveTextNoPassword(String total) {
    return '$total EPIC opuszcza ten portfel.';
  }

  @override
  String get linkSetupTitle => 'Połącz z innym urządzeniem';

  @override
  String get linkSetupSub => 'Używaj tu także portfela z innego urządzenia';

  @override
  String get linkSetupLead =>
      'Używaj tego samego portfela na dwóch urządzeniach, na przykład na telefonie i komputerze. Płać z każdego z nich. Oba pokazują każdą płatność.';

  @override
  String get linkSetupLimit =>
      'Połączenie działa dla dwóch urządzeń: tego i jednego innego.';

  @override
  String get linkSetupStepsTitle => 'Kroki';

  @override
  String get linkSetupStepPhrase =>
      'Wpisz frazę odzyskiwania portfela z drugiego urządzenia';

  @override
  String get linkSetupStepLink => 'Połącz oba urządzenia kodem QR';

  @override
  String get linkSetupPhraseLead =>
      'To ten sam portfel, więc otwiera go ta sama fraza odzyskiwania. Drugie urządzenie pokazuje frazę w Ustawieniach.';

  @override
  String get linkSetupLater => 'Połącz później';

  @override
  String devicesLinkedTo(String name) {
    return 'Połączony z: $name';
  }

  @override
  String get devicesExampleDrawing =>
      'Komputer ma Oszczędności i Wydatki. Telefon ma tylko Wydatki. Wydatki są połączone między nimi.';

  @override
  String get devicesExampleDesktop => 'Komputer';

  @override
  String get devicesExamplePhone => 'Telefon';

  @override
  String get devicesExampleSavings => 'Oszczędności';

  @override
  String get devicesExampleSpending => 'Wydatki';

  @override
  String get devicesExampleNotLinked => 'Nie połączono';

  @override
  String get devicesExampleNotHere => 'Oszczędności tu nie ma';

  @override
  String get devicesExampleLinked => 'Połączony';

  @override
  String get deskLinkSetupStepPassword => 'Wybierz hasło dla tego komputera';

  @override
  String get deskLinkSetupPasswordLead =>
      'Odblokowuje ten portfel na tym komputerze.';

  @override
  String get deskLinkSetupStepLink => 'Połączenie';

  @override
  String get phoneLinkSetupStepPin => 'Wybierz PIN dla tego urządzenia';

  @override
  String get phoneLinkSetupPinNote =>
      'Odblokowuje ten portfel na tym urządzeniu.';

  @override
  String get sendWaitNotificationTitle => 'Kończenie płatności';

  @override
  String get sendWaitNotificationText =>
      'Czekanie na odpowiedź portfela odbiorcy.';

  @override
  String get sendWaitNotificationChannel => 'Oczekiwanie na płatności';

  @override
  String get receiveWatchNotificationTitle => 'Czekam na płatność';

  @override
  String get receiveWatchNotificationText =>
      'Sprawdza przychodzące płatności przez maksymalnie 15 minut.';

  @override
  String get holdNotificationStop => 'Zatrzymaj';

  @override
  String get sendWaitingKeepOpen =>
      'Czekam na portfel odbiorcy. Nie zamykaj aplikacji, dopóki nie potwierdzi.';

  @override
  String get txDetailsCheckingAnswer => 'Sprawdzam, czy odbiorca odpowiedział…';

  @override
  String get txDetailsAnswerCame =>
      'Portfel odbiorcy odpowiedział. Płatność jest realizowana, więc nie można jej anulować.';

  @override
  String get txDetailsMailboxNotRead =>
      'Nie udało się odczytać skrzynki. Odpowiedź może tam nadal czekać.';

  @override
  String get deskErrInputsReorged =>
      'Niedawny blok w sieci został zastąpiony. Twoja płatność zostanie zrealizowana, gdy zostanie ponownie potwierdzona, zwykle w ciągu kilku minut.';

  @override
  String phoneChangeInMinutes(int minutes) {
    return 'Dostępne za ok. $minutes min';
  }

  @override
  String phoneChangeAmountInMinutes(String amount, int minutes) {
    return '$amount dostępne za ok. $minutes min';
  }

  @override
  String get phoneTxCancelsAtBlock => 'Anulowanie w bloku';

  @override
  String get phoneTxCoinsUsed => 'Pobrano z salda';

  @override
  String get phoneTxReturnedToBalance => 'Wróciło do salda';

  @override
  String deskOvAvailableIn(String amount, int minutes) {
    return '$amount do wydania za ok. $minutes min';
  }

  @override
  String deskSendAvailableIn(String amount, int minutes) {
    return '$amount EPIC będzie można wysłać za ok. $minutes min.';
  }

  @override
  String deskSendAvailableInHidden(int minutes) {
    return 'Część salda będzie można wysłać za ok. $minutes min.';
  }

  @override
  String get deskTxFactCoinsUsed => 'Pobrano z salda';

  @override
  String get deskTxFactReturned => 'Wróciło do salda';

  @override
  String get deskTxNowCancelledSend =>
      'Monety wróciły do salda. Nic nie zostało zapłacone.';

  @override
  String get deskTxStatusCancelledReturned => 'Anulowana · monety wróciły';

  @override
  String get deskInvNoticeSendDeclinedTitle =>
      'Płatność odrzucona przez odbiorcę';

  @override
  String deskInvNoticeSendDeclinedNote(String note) {
    return 'Notatka odbiorcy: „$note”. Monety wróciły do salda.';
  }

  @override
  String get phoneStepPaidScan => 'Zeskanuj kod faktury';

  @override
  String get phoneQrDonePayerScanned => 'Płacący zeskanował ten kod';

  @override
  String get phoneQrDoneRequestRead => 'To urządzenie zeskanowało kod faktury';

  @override
  String get phoneQrDoneRecipientScanned =>
      'Odbiorca zeskanował kod odpowiedzi';

  @override
  String get phoneStepRequestShow => 'Pokaż kod faktury';

  @override
  String get deskSetCurrencyHint =>
      'Waluta wartości i ceny EPIC. Ulubione są na górze listy i na stronie ceny EPIC.';

  @override
  String get deskSetShowPricesHint =>
      'Pokazuje wartość w wybranej walucie pod kwotami i cenę EPIC na pasku stanu. Ceny zbiera i podpisuje BT Labs. Portfel pobiera jedną listę dla wszystkich walut.';

  @override
  String get deskBarNoPrice => 'Brak ceny';

  @override
  String get deskCurKeyMove => 'Przejdź';

  @override
  String get deskCurKeyChoose => 'Wybierz';

  @override
  String get deskCurKeyClose => 'Zamknij';

  @override
  String get deskPriceKeyRead => 'Odczytaj wykres';

  @override
  String deskPriceMarkets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rynku',
      many: '$count rynków',
      few: '$count rynki',
      one: '1 rynek',
    );
    return '$_temp0';
  }

  @override
  String get deskCurSearchLabel => 'Szukaj walut';

  @override
  String get deskSetSynCurrency =>
      'waluta, fiat, pieniądze, kurs wymiany, dolar, euro, funt, jen, złoty, bitcoin';

  @override
  String get deskSetSynShowPrices => 'cena, wartość, kurs, fiat';

  @override
  String get deskRestoreAddrText =>
      'Adres Epicbox się zmienił. Zmień go tam, gdzie go zapisano.';

  @override
  String get deskRestoreAddrLink => 'Pokaż';

  @override
  String deskOvWaitingAnswer(String amount) {
    return '$amount czeka na odpowiedź';
  }

  @override
  String deskOvWaitingBlock(String amount) {
    return '$amount czeka na blok';
  }

  @override
  String phoneChangeWaitingFor(String name) {
    return 'Czeka na odpowiedź od $name';
  }

  @override
  String phoneChangeAmountWaitingFor(String amount, String name) {
    return '$amount czeka na odpowiedź od $name';
  }

  @override
  String get phoneChangeWaitingAnswer => 'Czeka na odpowiedź';

  @override
  String phoneChangeAmountWaitingAnswer(String amount) {
    return '$amount czeka na odpowiedź';
  }

  @override
  String phoneChangeWaitingAnswers(int count) {
    return 'Czeka na odpowiedzi: $count';
  }

  @override
  String phoneChangeAmountWaitingAnswers(String amount, int count) {
    return '$amount czeka na odpowiedzi: $count';
  }

  @override
  String get phoneChangeWaitingBlock => 'Czeka na blok';

  @override
  String phoneChangeAmountWaitingBlock(String amount) {
    return '$amount czeka na blok';
  }

  @override
  String deskErrNodeAnswered(String answer) {
    return 'Odpowiedź węzła: $answer';
  }

  @override
  String get deskFinPosting => 'Publikowanie płatności';

  @override
  String get deskFinPostingText =>
      'Płatność jest sfinalizowana. Węzeł jeszcze jej nie przyjął. Śledź ją w Aktywności.';

  @override
  String deskInvPaySaysPosted(String name) {
    return '$name zgłasza publikację';
  }

  @override
  String get phoneProgWaitingPost =>
      'Czeka, aż nadawca prośby opublikuje płatność';

  @override
  String phoneProgWaitingPostNamed(String name) {
    return 'Czeka, aż $name opublikuje płatność';
  }

  @override
  String get deskSetRowPostWayHint =>
      '„Najpierw po cichu” przekazuje ją od węzła do węzła; „Od razu” ogłasza ją natychmiast.';

  @override
  String get deskSetRowPostWayInfo =>
      '„Najpierw po cichu” ukrywa, od którego węzła wyszła płatność.';

  @override
  String get deskSetSynPostWay =>
      'dandelion, stem, fluff, broadcast, relay, prywatność, publikowanie, publikacja, rozgłaszanie';

  @override
  String get deskCoCoinsBackAtExpiry =>
      'Jeśli ich nie odzyskasz, monety wrócą do salda, gdy płatność wygaśnie.';

  @override
  String get firstPaymentReceived => 'Otrzymano płatność';

  @override
  String get paymentSent => 'Wysłano płatność';

  @override
  String paymentAmountTo(String amount, String name) {
    return '$amount, odbiorca: $name';
  }

  @override
  String get paymentApproveTitle => 'Zatwierdź płatność';

  @override
  String get settingsPaymentAnimations => 'Animacje płatności';

  @override
  String get settingsPaymentSound => 'Dźwięk';

  @override
  String get settingsPaymentHaptics => 'Wibracje';

  @override
  String get screenLockTitle => 'Potwierdź, że to ty';

  @override
  String get screenLockFailed =>
      'Blokada ekranu nie odpowiedziała. Spróbuj ponownie.';

  @override
  String get screenLockShowPhrase => 'Pokaż frazę odzyskiwania';

  @override
  String get screenLockDelete => 'Usuń ten portfel';

  @override
  String get setPinTitle => 'Ustaw PIN';

  @override
  String get setPinNewTitle => 'Nowy PIN';

  @override
  String get setPinHint =>
      'Sześć cyfr do otwierania portfela i zatwierdzania płatności na tym telefonie.';

  @override
  String get setPinBiometrics => 'Następnym razem użyj biometrii';

  @override
  String setPinBiometricsNamed(String name) {
    return 'Następnym razem użyj $name';
  }

  @override
  String get unlockRestoreTitle => 'Przywróć ten portfel';

  @override
  String get unlockRestoreBody =>
      'Wpisz frazę odzyskiwania, aby otworzyć go na tym telefonie.';

  @override
  String get restorePhraseOther =>
      'Te słowa są z innego portfela. Wpisz frazę odzyskiwania portfela z tego telefonu.';

  @override
  String get welcomeName => 'Epic Wallet';

  @override
  String get welcomeLine => 'Prywatna cyfrowa gotówka.';

  @override
  String get welcomeCreate => 'Utwórz mój portfel';

  @override
  String get welcomeCreating => 'Tworzenie portfela';

  @override
  String get firstReceiveTitle => 'Twój portfel jest gotowy';

  @override
  String get firstReceiveBody => 'Odbierz swoją pierwszą płatność.';

  @override
  String get firstReceiveHint => 'Poproś nadawcę o zeskanowanie tego kodu.';

  @override
  String get firstReceiveWaiting => 'Oczekiwanie na płatność';

  @override
  String get firstReceiveComing => 'Płatność nadchodzi';

  @override
  String get firstReceiveGo => 'Przejdź do portfela';

  @override
  String homeReceivedConfirming(String count, String target) {
    return 'Otrzymano. Potwierdzanie $count z $target.';
  }

  @override
  String get setupTitle => 'Dokończ konfigurację';

  @override
  String setupProgress(String done, String total) {
    return 'Dokończ konfigurację, $done z $total';
  }

  @override
  String get setupPhrase => 'Zapisz frazę odzyskiwania';

  @override
  String get setupPhraseLine =>
      '24 słowa, które otwierają portfel na każdym telefonie.';

  @override
  String get deskMbNotEpicmail => 'Ten serwer nie obsługuje Epicmail.';

  @override
  String get deskMbNoMatch => 'Brak pasujących skrzynek.';

  @override
  String deskSlMovesAll(String server) {
    return 'Wszystkie portfele na tym komputerze będą używać serwera $server.';
  }

  @override
  String get deskSignInTitle => 'Zalogować się na tej stronie?';

  @override
  String get deskSignInAsks => 'Prosi o zalogowanie';

  @override
  String deskSignInSameAccount(String primary) {
    return 'To samo konto co $primary';
  }

  @override
  String get deskSignInLead =>
      'Strona otrzymuje poniższy klucz strony. Nie widzi salda ani żadnej płatności.';

  @override
  String get deskSignInSiteKey => 'Klucz strony';

  @override
  String get deskSignInKeyThisSite => 'Utworzony tylko dla tej strony';

  @override
  String deskSignInKeyFor(String primary) {
    return 'Utworzony dla $primary';
  }

  @override
  String deskSignInFromQr(String site) {
    return 'Sprawdź, czy strona otwarta w przeglądarce to $site.';
  }

  @override
  String get deskSignInLocalDev => 'Lokalna strona testowa';

  @override
  String get deskSignInChecking => 'Sprawdzanie prośby…';

  @override
  String get deskSignInAction => 'Zaloguj';

  @override
  String get deskSignInSending => 'Logowanie…';

  @override
  String get deskSignInTryAgain => 'Spróbuj ponownie';

  @override
  String get deskSignInDone => 'Zalogowano';

  @override
  String deskSignInDoneAt(String site) {
    return 'Zalogowano na $site';
  }

  @override
  String get deskSignInBrowserFailed =>
      'Przeglądarka się nie otworzyła. Zacznij od nowa na stronie.';

  @override
  String get deskSignInUnavailable =>
      'Logowanie nie jest dostępne w tym portfelu.';

  @override
  String get deskSignInErrBadLink => 'Ten link logowania jest nieprawidłowy.';

  @override
  String get deskSignInErrExpired =>
      'Ta prośba o logowanie wygasła. Zacznij od nowa na stronie.';

  @override
  String get deskSignInErrWrongNetwork =>
      'Ta prośba o logowanie dotyczy innej sieci.';

  @override
  String deskSignInErrNotRelated(String site, String primary) {
    return '$site nie ma powiązania z $primary. Nic nie wysłano.';
  }

  @override
  String get deskSignInErrNotRelatedPlain =>
      'Strona nie ma powiązania z kontem, o które prosi. Nic nie wysłano.';

  @override
  String deskSignInErrRelatedDown(String site, String primary) {
    return 'Nie udało się sprawdzić $site w $primary. Spróbuj ponownie.';
  }

  @override
  String get deskSignInErrRelatedDownPlain =>
      'Nie udało się sprawdzić strony. Spróbuj ponownie.';

  @override
  String get deskSignInErrRefused =>
      'Strona nie przyjęła logowania. Zacznij od nowa na stronie.';

  @override
  String get deskSignInErrUnreachable =>
      'Strona nie odpowiedziała. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get deskSignInSites => 'Strony';

  @override
  String get deskSignInSitesLead => 'Strony, na które logował się ten portfel.';

  @override
  String get deskSignInSitesEmpty =>
      'Brak stron. Strona pojawi się tutaj po pierwszym logowaniu.';

  @override
  String get deskSignInSignedToday => 'Logowanie dzisiaj';

  @override
  String deskSignInSignedOn(String date) {
    return 'Logowanie $date';
  }

  @override
  String get deskSignInFirst => 'Pierwsze logowanie';

  @override
  String get deskSignInLast => 'Ostatnie logowanie';

  @override
  String get deskSignInRemove => 'Usuń stronę';

  @override
  String get deskSignInRemoveShort => 'Usuń';

  @override
  String get deskSignInRemoveNote =>
      'Usunięcie zdejmuje stronę tylko z tej listy. Strona zachowuje własny zapis i przy następnym logowaniu zapyta ponownie.';

  @override
  String get deskSignInRemoved => 'Usunięto';

  @override
  String deskSignInRemovedSite(String site) {
    return 'Usunięto $site';
  }

  @override
  String get deskSignInSitesHelpKey =>
      'Każda strona dostaje własny klucz strony. Dwie strony nie rozpoznają po kluczach, że należą do tego samego portfela.';

  @override
  String get deskSignInSitesView => 'Pokaż';

  @override
  String get deskSignInSitesSynonyms =>
      'logowanie, zaloguj, login, strona, witryna, klucz strony';

  @override
  String get deskSignInBrowserOff =>
      'Ta strona przyjmuje logowanie przez przeglądarkę. W tym trybie sieci przeglądarka jest wyłączona.';
}
