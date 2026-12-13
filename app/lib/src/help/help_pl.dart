// SPDX-License-Identifier: Apache-2.0
/// Polish help: the topics and sections of help_content.dart in Polish, by the same ids. A topic or
/// section missing here shows in English.
library;

import 'help_content.dart';
import 'help_devices.dart';
import '../models.dart' show defaultMinimumConfirmations, maxMinimumConfirmations, minMinimumConfirmations;
import '../settings_file/host_settings.dart' show appConfig, hostSettings;

const List<HelpSection> helpSectionsPl = [
  (id: 'start', title: 'Pierwsze kroki', lede: 'Odbieranie, wysyłanie i płacenie plikiem.', art: 'help-start'),
  (id: 'how', title: 'Jak działa Epic Cash', lede: 'Udział obu portfeli. Potwierdzenia, prywatność, reszta i opłaty.', art: 'help-how'),
  (id: 'safety', title: 'Bezpieczeństwo portfela', lede: 'Fraza odzyskiwania to kopia zapasowa i klucz.', art: 'help-safety'),
  (id: 'network', title: 'Węzły i Epicbox', lede: 'Z czym łączy się portfel, oraz Tor.', art: 'help-network'),
  (id: 'trouble', title: 'Gdy coś nie działa', lede: 'Typowe przyczyny i co zrobić.', art: 'help-trouble'),
  (id: 'maintenance', title: 'Konserwacja', lede: 'Stare foldery portfeli na dysku i plik ustawień.', art: 'help-maintenance'),
];

List<HelpTopic> helpTopicsPl(int confirmations, {required HelpPlatform platform, bool tor = true}) {
  final phone = platform == HelpPlatform.phone;
  // The words that differ between a computer and a phone.
  final device = phone ? 'tym urządzeniu' : 'tym komputerze';
  final secret = phone ? 'swój PIN lub hasło' : 'hasło portfela';
  final nodePlace = phone ? '[[Ustawienia › Sieć i prywatność › Węzeł|Settings › Network & privacy › Node]]' : '[[Ustawienia › Węzeł|Settings › Node]]';
  final epicboxPlace = phone ? '[[Ustawienia › Sieć i prywatność › Stary Epicbox|Settings › Network & privacy › Legacy Epicbox]]' : '[[Ustawienia › Transakcje › Stary adres Epicbox|Settings › Transactions › Legacy Epicbox address]]';
  final torPlace = phone ? '[[Ustawienia › Sieć i prywatność › Tylko Tor|Settings › Network & privacy › Tor only]]' : '[[Ustawienia › Sieć i prywatność › Tylko Tor|Settings › Network & privacy › Tor only]]';
  final netPlace = '[[Ustawienia › Sieć i prywatność|Settings › Network & privacy]]';
  final cancelPlace = '[[Aktywność|Activity]] (otwórz płatność, potem **Anuluj płatność**)';
  final historyBackupPlace = phone
      ? '[[Ustawienia › Ten portfel › Eksportuj dane portfela|Settings › This wallet › Export wallet data]]'
      : '[[Ustawienia › Portfel › Eksportuj dane portfela|Settings › Wallet › Export wallet data]]';
  final restorePlace = phone
      ? '**Przywróć z frazy** (na pierwszym ekranie lub w [[Ustawienia › Ten portfel|Settings › This wallet]])'
      : '**Przywróć z frazy** (na pierwszym ekranie, w Odblokuj › Dodaj portfel lub w [[Ustawienia › Portfele|Settings › Wallets]])';
  final recheckPlace = phone ? '[[Ustawienia › Ten portfel › Sprawdź saldo|Settings › This wallet › Recheck balance]]' : '[[Ustawienia › Portfel › Sprawdź saldo|Settings › Wallet › Recheck balance]]';
  final payPlace = '[[Ustawienia › Transakcje|Settings › Transactions]]';
  final sendPlace = phone ? '[[Ustawienia › Płatności|Settings › Payments]]' : '[[Ustawienia › Transakcje › Wysyłanie|Settings › Transactions › Sending]]';
  final filesPlace = '[[Ustawienia › Pliki i logi|Settings › Files & logs]]';
  final phrasePlace = phone ? '[[Ustawienia › Bezpieczeństwo › Zabezpiecz frazę odzyskiwania|Settings › Security › Back up recovery phrase]]' : '[[Ustawienia › Bezpieczeństwo › Fraza odzyskiwania|Settings › Security › Recovery phrase]]';
  return <HelpTopic>[
    if (!phone)
      HelpTopic(
        'start',
        'Start',
        'Saldo, przyciski do wysyłania, odbierania i skanowania, płatności w toku i ostatnia aktywność.',
        [
          const HelpBlock.ul([
            '**Saldo**: to, co ma ten portfel. Pod nim to, co można wydać teraz, i części jeszcze w drodze: potwierdzane, czekające na nadawcę, zablokowane w wysyłanej płatności. **Ukryj kwoty** na pasku tytułu ukrywa każdą kwotę.',
            '**Wyślij**, **Odbierz** i **Skanuj**: trzy sposoby na początek. Skanuj czyta kod kamerą albo przyjmuje wklejony.',
            '**Wpisz nazwę, kwotę, adres lub kod płatności**: pole pod saldem. Nazwa kontaktu, adres albo wklejony kod otwiera Wyślij z wypełnionymi danymi. Ctrl K przenosi do niego.',
            '**W toku**: płatności w trakcie, każda ze swoimi krokami, od rozpoczęcia do zakończenia.',
            '**Ostatnia aktywność**: najnowsze płatności; **Zobacz wszystkie** otwiera kartę Aktywność.',
          ]),
          const HelpBlock.p('Odśwież, obok salda, pyta węzeł ponownie. Saldo wymaga zsynchronizowanego węzła; dopóki węzeł się synchronizuje, wysyłanie czeka.'),
        ],
        id: HelpId.home,
      ),
    HelpTopic(
      'start',
      'Odbierz EPIC',
      'Otwórz Odbierz, skopiuj adres epic1 i przekaż go nadawcy. Płatność dotrze sama.',
      [
        const HelpBlock.p('Adres epic1 to kod pokazywany jako pierwszy w Odbierz; zaczyna się od **epic1**. Można go bezpiecznie udostępniać: inni potrzebują go, aby zapłacić, i nikt nie może nim nic zabrać.'),
        const HelpBlock.ol(['Otwórz [[Odbierz|Receive]].', 'Skopiuj adres epic1 i wyślij go płacącemu albo daj płacącemu zeskanować jego kod QR.', 'Płatność sama pojawi się w Aktywności.']),
        if (phone)
          const HelpBlock.p('Odbieranie działa, gdy aplikacja jest otwarta, a węzeł zsynchronizowany. Płatność wysłana przy zamkniętej aplikacji czeka w skrzynce, czyli na serwerze działającym jak skrytka pocztowa, i dociera po następnym odblokowaniu.')
        else
          const HelpBlock.p('Odbieranie włącza się samo po odblokowaniu, gdy węzeł jest zsynchronizowany. Jeśli portfel jest zamknięty, gdy ktoś płaci, płatność przechowuje serwer skrzynki, a portfel odbiera ją po następnym odblokowaniu.'),
        HelpBlock.p('**Stary adres Epicbox** jest dla płacącego, którego portfel nie może zapłacić na adres epic1. To długi kod, który kończy się znakiem **@** i nazwą serwera Epicbox, na przykład **…@${hostSettings.epicboxUse}**. ${phone ? 'Odbierz pokazuje go w wierszu pod adresem epic1' : 'Odbierz pokazuje go w sekcji **Inne sposoby odbierania**'}, dopóki jego przełącznik jest włączony (zobacz „Metody płatności i domyślne ustawienia wysyłki”). Gdy epic1 jest wyłączone, Odbierz pokazuje zamiast niego adres Epicbox. Przy przywracaniu portfela wybierz serwer, którym kończy się stary adres, aby zachować ten adres.'),
        HelpBlock.p('Nowa płatność ma stan **Czeka na nadawcę**, dopóki portfel nadawcy jej nie zakończy, a potem **Potwierdzanie**. Po osiągnięciu wymaganej liczby potwierdzeń ($confirmations) można ją wydać.'),
        if (!phone) ...[
          HelpBlock.p('**Inne sposoby odbierania**, obok adresu, zawiera Link. Przez Link portfel nadawcy płaci prosto do tego portfela, bez serwera pośrodku, ale tylko gdy ten portfel jest otwarty. **Ustawienia** w tym miejscu otwierają $payPlace.'),
          HelpBlock.ul([
            '**Link · HTTP**${tor ? ' jest widoczny, gdy Tor jest wyłączony' : ''}. Wyłączony to jeden wiersz z przełącznikiem do włączenia. Włączony ma dwie części, każdą z przełącznikiem. **Sieć lokalna** włącza lub wyłącza odbieranie i pokazuje adres. **Internet** pozwala płacić także portfelom z internetu; do tego router musi przekierować podany tam port na ten komputer.',
            if (tor) '**Link · Tor** jest widoczny, gdy jego przełącznik w $payPlace jest włączony: adres Tor kończący się na **.onion**, do którego inne portfele docierają przez Tor.',
          ]),
        ],
      ],
      id: HelpId.receive,
    ),
    HelpTopic(
      'start',
      'Wyślij komuś',
      'Otwórz Wyślij, wklej adres epic1 odbiorcy, wpisz kwotę, sprawdź opłatę i wyślij.',
      [
        HelpBlock.ol(['Otwórz [[Wyślij|Send]] i wklej adres odbiorcy lub wybierz kontakt.', 'Wpisz kwotę. Opłata jest widoczna przed wysłaniem.', phone ? 'Dotknij **Dalej**, sprawdź dane, potem **Wyślij … EPIC**.' : 'Naciśnij **Sprawdź**. **Sprawdź i wyślij** pokazuje płatność: wpisz hasło portfela, potem naciśnij **Wyślij … EPIC**.']),
        const HelpBlock.p('Adres epic1 odbiorcy zaczyna się od **epic1**; odbiorca znajdzie go jako pierwszy w Odbierz. Odbiorca, którego portfel nie może przyjąć płatności na adres epic1, podaje zamiast niego **Stary adres Epicbox**: długi kod, który kończy się znakiem **@** i nazwą serwera Epicbox. Wysyłanie na niego wymaga włączonego przełącznika Stary adres Epicbox (zobacz „Metody płatności i domyślne ustawienia wysyłki”).'),
        const HelpBlock.p('Sparowany kontakt ma w Wyślij dwie opcje, opisane w „Płatności po sparowaniu”; płatność z opcją sparowaną jest zapieczętowana. Każdy inny kontakt dostaje płatność na zapisany dla niego adres epic1 lub Epicbox.'),
        const HelpBlock.p('Teraz musi odpowiedzieć portfel odbiorcy (zobacz „Dlaczego płatność wymaga obu portfeli?”). Odbiorca nie musi być teraz online: płatność na adres epic1 czeka w skrzynce, a na adres Epicbox na serwerze Epicbox, aż portfel odbiorcy się otworzy. W tym czasie użyte monety są zablokowane, więc nie da się ich wydać dwa razy.'),
        HelpBlock.p('Gdy odpowiedź wróci, portfel sam zakończy płatność i opublikuje ją w sieci. Staje się ostateczna po osiągnięciu wymaganej liczby potwierdzeń ($confirmations).'),
        HelpBlock.p('**Brak odpowiedzi?** Stan zmienia się na **Czeka na odbiorcę**. Poproś odbiorcę o otwarcie portfela. Jeśli odpowiedź nigdy nie przyjdzie, anuluj płatność w $cancelPlace, aby odblokować monety. Płatność, na którą nikt nie odpowie, anuluje się sama po około jednym dniu.'),
        if (phone)
          HelpBlock.p('Wysyłanie wymaga zsynchronizowanego węzła. Adres epic1 wymaga też odpowiadającego serwera skrzynki, a stary adres Epicbox odpowiadającego serwera Epicbox; adres Link (${tor ? 'http lub .onion' : 'http'}) wymaga, by portfel odbiorcy był w tej chwili otwarty i osiągalny.')
        else
          HelpBlock.p('Wysyłanie wymaga zsynchronizowanego węzła. Adres epic1 wymaga też odpowiadającego serwera skrzynki, a stary adres Epicbox włączonego odbierania przez Epicbox; adres Link (${tor ? 'http lub .onion' : 'http'}) wymaga, by portfel odbiorcy był w tej chwili otwarty i osiągalny.'),
      ],
      id: HelpId.send,
    ),
    HelpTopic(
      'start',
      'Wyślij plikiem',
      'Sposób ręczny: zapisz plik płatności, przekaż go odbiorcy, a potem otwórz plik odpowiedzi, który odeśle.',
      [
        const HelpBlock.p('Bezpośrednio · Przesyłanie pliku to ten sam uścisk dłoni co przez Epicbox, tylko wiadomości przekazujesz ręcznie, na przykład na czacie lub na pendrivie. Działa to bez Epicbox i bez tego, by oba portfele były online w tym samym czasie.'),
        if (phone)
          const HelpBlock.ol(['**Nadawca:** w Wyślij wybiera **Bezpośrednio · Przesyłanie pliku**, wpisuje kwotę i udostępnia plik (kończy się na .tx). Od teraz monety są zablokowane.', '**Odbiorca:** otwiera plik w [[Odbierz › Bezpośrednio · Plik|Receive › Direct · File]]. Jego portfel podpisuje go i udostępnia plik odpowiedzi (kończy się na .response). Ten plik odsyła.', '**Nadawca:** otwiera plik odpowiedzi w [[Odbierz › Bezpośrednio · Plik|Receive › Direct · File]]. Portfel kończy płatność i publikuje ją.'])
        else
          const HelpBlock.ol(['**Nadawca:** w [[Wyślij|Send]] wybiera **Zapłać plikiem** w polu Do (albo naciska **Utwórz plik płatności** w Odbierz), wpisuje kwotę i zapisuje plik (kończy się na .tx). Od teraz monety są zablokowane.', '**Odbiorca:** w [[Odbierz|Receive]], w karcie **Pliki płatności**, naciska **Otwórz** i wybiera plik. Portfel podpisuje go i zapisuje plik odpowiedzi (kończy się na .response) do odesłania.', '**Nadawca:** otwiera plik odpowiedzi w ten sam sposób. W **Dokończ płatność** można go też zeskanować jako kod albo wkleić jako tekst. Portfel kończy płatność i publikuje ją.']),
        HelpBlock.p('Inne portfele Epic Cash nazywają te kroki po swojemu. Jeśli plik odpowiedzi nigdy nie przyjdzie, anuluj płatność w $cancelPlace, aby odblokować monety.'),
      ],
      id: HelpId.file,
    ),
    const HelpTopic(
      'start',
      'Nazwy plików',
      'Jak po nazwie odróżnić plik płatności od odpowiedzi.',
      [
        HelpBlock.p('Każdy plik zapisany przez portfel ma nazwę, z której w liście folderu widać, czym jest, na przykład 26-12-01-ab12cd34-payment.tx.'),
        HelpBlock.ul(['26-12-01: dzień utworzenia płatności lub faktury (rok, miesiąc, dzień).', 'ab12cd34: początek ID transakcji, widocznego też w historii.', 'payment, invoice lub finished: czym jest plik (płatność, faktura, zakończona). Plik zakończony to płatność gotowa, ale jeszcze nie wysłana do sieci.', 'Końcówka to format. .tx działa z każdym portfelem Epic Cash. .epictx to płatność epic1. .epicsealed jest zapieczętowany, więc otworzy go tylko sparowany kontakt.']),
        HelpBlock.p('**Odpowiedzi.** Odpowiedź na plik dostaje tę samą nazwę z dopisanym .response: 26-12-01-ab12cd34-payment.tx.response. Leży tuż pod plikiem, na który odpowiada. Inne portfele Epic Cash nazywają odpowiedzi tak samo.'),
        HelpBlock.p('**Kopie.** Jeśli w folderze jest już plik o tej nazwie, nowy dostaje -2, -3 i tak dalej: 26-12-01-ab12cd34-payment-2.tx.'),
        HelpBlock.p('**Otwieranie plików.** Portfel czyta plik po zawartości, więc plik o zmienionej nazwie też się otworzy. Otwierają się też pliki ze starszych wersji i z innych portfeli.'),
      ],
      id: HelpId.fileNames,
    ),
    if (phone)
      const HelpTopic(
        'start',
        'Płatność osobiście: Bezpośrednio · Płatność QR',
        'Dwa urządzenia obok siebie płacą animowanym kodem QR, bez połączenia między nimi.',
        [
          HelpBlock.p('Płatność wędruje jako animowany kod QR, który drugie urządzenie skanuje aparatem. Nic nie jest szyfrowane, więc pokazuj kod tylko osobie, której płacisz.'),
          HelpBlock.ol(['**Nadawca:** w Wyślij wybiera **Bezpośrednio · Płatność QR**, wpisuje kwotę, dotyka **Utwórz kod QR płatności**, a potem **Pokaż kod QR**. Kod pozostaje ukryty, dopóki go nie pokażesz, odlicza 3, 2, 1 i sam znika po 40 sekundach.', '**Odbiorca:** w [[Odbierz › Bezpośrednio · QR|Receive › Direct · QR]] dotyka **Zeskanuj kod**, przyjmuje płatność i pokazuje odpowiedź w ten sam sposób.', '**Nadawca:** dotyka **Skanuj odpowiedź**. Portfel publikuje płatność, a śledzenie pokazuje jej postęp.']),
          HelpBlock.p('Trzymaj kod w kadrze, aż wszystkie części zostaną odczytane: pierścień i licznik pokazują postęp. Kod, który nie jest kodem płatności, jest pomijany, z komunikatem. Na ekranie z kodem zrzuty ekranu są zablokowane.'),
        ],
        id: HelpId.qr,
      ),
    HelpTopic(
      'start',
      'Metody płatności i domyślne ustawienia wysyłki',
      'Każda metoda to przełącznik; Stary adres Epicbox jest domyślnie włączony. Wyślij otwiera się z metodą domyślną.',
      [
        HelpBlock.p('$payPlace zawiera trzy rzeczy.'),
        HelpBlock.ul([
          '${phone ? '**Metody płatności.**' : '**Metody.**'} Po jednym przełączniku. **Stary adres Epicbox** jest domyślnie włączony; wyłączony, portfel nie odbiera ani nie wysyła na stare adresy Epicbox, a Odbierz ukrywa ten adres (płatności wysłane na niego czekają na serwerze). Kontakty, połączone urządzenia, linki epic1 i parowanie używają skrzynek i działają dalej. ${tor ? "**Link · HTTP** (na adresy internetowe), **Link · Tor** (na adresy .onion oraz z adresem Tor ${phone ? 'tego urządzenia' : 'tego komputera'}, na który można ci płacić) i ${phone ? '**Bezpośrednio · Płatność QR** oraz ' : ''}**Bezpośrednio · Przesyłanie pliku**" : "**Link · HTTP** (na adresy internetowe)${phone ? ', **Bezpośrednio · Płatność QR**' : ''} i **Bezpośrednio · Przesyłanie pliku**"} nie potrzebują serwera Epicbox. Wyłączona metoda nie pojawia się w Wyślij i Odbierz.${phone ? ' Na telefonie lub tablecie **Link · HTTP** nie ma przełącznika: tylko wysyła, na każdy wklejony adres http(s).' : ''}',
          if (phone) '**Domyślna metoda.** Metoda, z którą otwiera się ekran Wyślij; na ekranie Wyślij można wybrać inną.' else '**Domyślna metoda**, w grupie **Wysyłanie**: metoda, z którą otwiera się ekran Wyślij; na ekranie Wyślij można wybrać inną.',
          if (phone) '**Domyślne ustawienia wysyłki.** Które wyjścia wydaje płatność, Najmniejsze czy Wszystkie, czy jej reszta jest dzielona i jak płatności są publikowane. Widać je tylko wtedy, gdy w Zaawansowanych włączone są **Opcje wysyłki**.' else '**Strategia wysyłek**, **Podziel resztę** i **Publikowanie płatności**, w grupie **Wysyłanie**: które wyjścia wydaje płatność, Najmniejsze czy Wszystkie, czy jej reszta jest dzielona i jak płatności są publikowane. Widać je, gdy w Zaawansowanych włączone są **Opcje wysyłki**.',
        ]),
      ],
      id: HelpId.methods,
    ),
    HelpTopic(
        'start',
        'Jak wygląda adres',
        tor ? 'Adres epic1 zaczyna się od epic1. Stary adres Epicbox zaczyna się od es i kończy znakiem @ i nazwą serwera. Adres Link to adres internetowy lub kończy się na .onion.' : 'Adres epic1 zaczyna się od epic1. Stary adres Epicbox zaczyna się od es i kończy znakiem @ i nazwą serwera. Adres Link to adres internetowy.',
        [
          HelpBlock.ul([
            '**epic1**: zaczyna się od **epic1**; to adres pokazywany jako pierwszy w Odbierz. Domyślny sposób; odbiorca może być offline.',
            '**Stary adres Epicbox**: około 52 znaków zaczynających się od **es**, potem **@** i serwer, na przykład **esXXXX…XXXX@${hostSettings.epicboxUse}**. Dla portfela, który nie może przyjąć płatności na adres epic1; odbiorca może być offline.',
            if (tor)
              '**Link · HTTP** i **Link · Tor**: własny portfel odbiorcy, otwarty w tej chwili. Adres internetowy, np. **http://host:${appConfig.httpListenPort}**, idzie przez Link · HTTP; adres Tor z 56 znaków kończący się na **.onion** — przez Link · Tor, czyli przez Tor.'
            else
              '**Link · HTTP**: własny portfel odbiorcy, otwarty w tej chwili. Adres internetowy, np. **http://host:${appConfig.httpListenPort}**, idzie przez Link · HTTP.',
          ]),
          HelpBlock.p('Wyślij wybiera metodę na podstawie adresu wklejonego w pole Do. Gdy odczytujesz adres na głos, porównaj pierwsze sześć i ostatnie sześć znaków.'),
        ],
        id: HelpId.addresses,
      ),
    HelpTopic(
      'how',
      'Dlaczego płatność wymaga obu portfeli?',
      'W Epic Cash portfel odbiorcy pomaga zbudować każdą transakcję, więc oba portfele muszą wziąć w niej udział.',
      [
        HelpBlock.p('Epic Cash używa Mimblewimble. Zamiast zapisywać w łańcuchu adres i kwotę, oba portfele budują każdą transakcję razem, jak w uścisku dłoni:'),
        HelpBlock.ol(['Portfel nadawcy ją rozpoczyna i blokuje wysyłane wyjścia.', 'Portfel odbiorcy dodaje swoją część i podpisuje.', 'Portfel nadawcy też podpisuje, kończy transakcję i publikuje ją w sieci.']),
        HelpBlock.p('Coś musi przenosić wiadomości między portfelami. Serwer **Epicbox** przechowuje każdą wiadomość, gdy drugi portfel jest offline, więc oba nie muszą być online jednocześnie. ${tor ? '**Link · HTTP** i **Link · Tor** trafiają prosto' : '**Link · HTTP** trafia prosto'} do drugiego portfela, gdy jest otwarty. **Bezpośrednio · Przesyłanie pliku**, z plikiem płatności, to sposób ręczny.'),
      ],
      handshake: true,
      id: HelpId.handshake,
    ),
    HelpTopic(
      'how',
      'Potwierdzenia',
      'Płatność jest ostateczna po osiągnięciu wymaganej liczby potwierdzeń ($confirmations).',
      [
        const HelpBlock.p('Gdy sieć przyjmie transakcję, górnik umieszcza ją w bloku. Blok z transakcją to pierwsze potwierdzenie, a każdy kolejny blok dodaje następne i utrudnia cofnięcie transakcji.'),
        HelpBlock.p('Ten portfel uznaje transakcję za ostateczną, gdy liczba potwierdzeń osiągnie **$confirmations**. Do tego czasu ma ona stan **Potwierdzanie**, a odebranych wyjść nie można jeszcze wydać. Tę liczbę można zmienić w ustawieniach: domyślnie $defaultMinimumConfirmations, od $minMinimumConfirmations do $maxMinimumConfirmations. Mniej potwierdzeń to szybciej, ale mniej bezpiecznie: od czasu do czasu łańcuch zastępuje swoje najnowsze bloki (reorganizacja) i płatność z małą liczbą potwierdzeń może zostać przez to cofnięta.'),
        const HelpBlock.ul(['**Czeka na odbiorcę** lub **Czeka na nadawcę**: oba portfele muszą podpisać płatność. Przez Epicbox dzieje się to samoczynnie.', '**Potwierdzanie**: płatność jest w łańcuchu i zbiera potwierdzenia.', '**Do wydania**: potwierdzenia są, a monety można wydać.']),
        const HelpBlock.p('Trwa dłużej niż zwykle? Portfel widzi nowe bloki tylko przez swój węzeł: sprawdź, czy węzeł jest zsynchronizowany.'),
      ],
      id: HelpId.confirmations,
    ),
    HelpTopic(
      'how',
      'Co pokazuje łańcuch',
      'Żadnych adresów ani kwot: tylko zapisy monet, które sieć może sprawdzić, nie widząc, kto ani ile.',
      [
        const HelpBlock.p('W wielu łańcuchach bloków każdy może wyszukać adres i zobaczyć jego saldo i historię. Epic Cash działa inaczej:'),
        HelpBlock.ul(['**Brak adresów w łańcuchu.** Adres epic1 lub Epicbox mówi tylko serwerowi, dokąd dostarczać wiadomości. Nigdy nie jest zapisywany w łańcuchu.', '**Brak kwot w łańcuchu.** Kwoty są ukryte kryptograficznie, a sieć i tak może sprawdzić, że żadne monety nie powstały z niczego.', '**Wiadomości i notatki poza łańcuchem.** Wiadomość dodana do płatności trafia tylko do drugiego portfela. Notatki, kontakty i nazwy portfeli zostają na $device.']),
        HelpBlock.p('Czego nie ukrywa: węzeł, serwery skrzynek i serwer Epicbox widzą adres IP portfela, a węzeł publiczny może zobaczyć, o które wyjścia portfel pyta. ${tor ? 'W trybie **Tylko Tor** portfel łączy się z nimi wszystkimi przez Tor. ' : ''}VPN ukrywa adres IP.'),
      ],
      id: HelpId.privacy,
    ),
    HelpTopic(
      'how',
      'Zablokowane kwoty i reszta',
      'Saldo składa się z osobnych wyjść. Płatność wydaje całe wyjścia, a nadwyżkę zwraca jako resztę.',
      [
        const HelpBlock.p('Saldo to zbiór wyjść. Aby wysłać 3 EPIC z wyjścia o wartości 5 EPIC, portfel wydaje całe wyjście: 3 EPIC trafiają do odbiorcy, niewielka opłata do górników, a pozostała kwota wraca jako nowe wyjście, czyli **reszta**.'),
        const HelpBlock.p('Dlatego po wysłaniu część salda może być niedostępna:'),
        HelpBlock.ul(['**Zablokowane w wysyłkach**: wyjścia w płatności, która nie jest jeszcze zakończona. Zostaną odblokowane, jeśli płatność zostanie anulowana.', '**Czeka na nadawcę**: płatność do tego portfela, której portfel nadawcy jeszcze nie zakończył.', '**Potwierdzanie**: wyjścia w bloku, który nie ma jeszcze wymaganej liczby potwierdzeń ($confirmations), w tym reszta.']),
        const HelpBlock.p('Wyjścia są wymienione na stronie [[Wyjścia|Outputs]].'),
      ],
      id: HelpId.locked,
    ),
    HelpTopic(
      'how',
      'Najmniejsze czy Wszystkie: które wyjścia wydaje płatność',
      'Najmniejsze (domyślnie) używa jak najmniej małych wyjść, a resztę zostawia do wydania. Wszystkie używa każdego wyjścia.',
      [
        const HelpBlock.p('**Najmniejsze** sortuje wyjścia do wydania według wartości i bierze najmniejsze, aż pokryją kwotę i opłatę. Tylko one są zablokowane, dopóki płatność się potwierdza; resztę można od razu wysłać.'),
        HelpBlock.p('**Wszystkie** wydaje każde wyjście do wydania i zwraca jedno wyjście reszty. Wszystko jest zablokowane do osiągnięcia wymaganej liczby potwierdzeń ($confirmations), portfel ma potem mniej, ale większych wyjść, a opłata jest nieco wyższa, bo każde wejście kosztuje. Wysłanie całego salda zawsze używa Wszystkie.'),
        HelpBlock.p('Domyślny sposób ustawisz w $sendPlace, gdy w Zaawansowanych włączone są Opcje wysyłki.'),
      ],
      id: HelpId.strategy,
    ),
    HelpTopic(
      'how',
      'Jak płatność trafia do sieci',
      'Płatność jest domyślnie najpierw przekazywana po cichu albo od razu ogłaszana każdemu węzłowi.',
      [
        const HelpBlock.p('Gdy płatność jest gotowa, portfel ją publikuje: przekazuje płatność swojemu węzłowi, a węzeł podaje ją dalej, aż dotrze do każdego węzła. Potem górnicy umieszczają ją w bloku.'),
        const HelpBlock.p('**Najpierw po cichu** (domyślnie) przez krótki czas przekazuje płatność od jednego węzła do następnego. Każdy węzeł podaje ją tylko jednemu innemu węzłowi. Potem jeden z nich ogłasza ją każdemu węzłowi. Dla reszty sieci płatność wygląda tak, jakby zaczynała się w tym węźle, co ukrywa węzeł, z którego przyszła. Może minąć do około trzech minut więcej, zanim sieć pokaże płatność.'),
        const HelpBlock.p('**Od razu** ogłasza płatność każdemu węzłowi natychmiast. Sieć pokazuje ją szybciej. Łatwiej rozpoznać węzeł, z którego wyszła.'),
        HelpBlock.p('W obu przypadkach płatność, jej kwota i opłata są takie same i potwierdza się ona tak samo. Ustawienie obejmuje płatności, które publikuje ten portfel: płatności, które wysyła, i opłacone faktury, które wystawił. Działa dla płatności publikowanych od teraz. Ustawisz je w $sendPlace, gdy w Zaawansowanych włączone są Opcje wysyłki.'),
        const HelpBlock.h('Dla zaawansowanych', anchor: HelpAnchor.advanced),
        const HelpBlock.p('Najpierw po cichu to faza stem w Dandelion: węzeł przekazuje transakcję po jednym peerze naraz, a po kilku przeskokach albo gdy minie licznik czasu, któryś węzeł robi fluff: publikuje ją do wszystkich swoich peerów. Od razu pomija fazę stem i publikuje transakcję z ustawionym fluff.'),
      ],
      id: HelpId.posting,
    ),
    HelpTopic(
      'how',
      'Podział i scalanie',
      'Podziel tworzy więcej wyjść, aby płatności mogły iść jedna po drugiej; Scal łączy je w jedno.',
      [
        HelpBlock.p('Oba to zwykłe transakcje sieciowe z tego portfela do niego samego, ostateczne po osiągnięciu wymaganej liczby potwierdzeń ($confirmations) jak każda płatność, i oba do tego czasu blokują każde wyjście do wydania.'),
        const HelpBlock.ul(['**Podziel** bierze saldo do wydania i tworzy od 2 do 10 wyjść o prawie równej wartości.', '**Scal** bierze każde wyjście do wydania i tworzy jedno.', '**Podziel resztę** (domyślnie włączone) robi to samo w zwykłej płatności, gdy zostałoby mało wyjść, za 0,004 EPIC za każde dodatkowe wyjście.']),
        const HelpBlock.p('Aktywność pokazuje każde z nich jako dwa wpisy, wysłanie i odbiór, oba z tym portfelem. Oba znajdziesz w [[Wyjścia › Zarządzaj wyjściami|Outputs › Manage outputs]].'),
      ],
      id: HelpId.split,
    ),
    HelpTopic(
      'how',
      'Opłaty',
      'Każda transakcja płaci niewielką opłatę sieciową, widoczną przed wysłaniem. Trafia ona do górników.',
      [
        const HelpBlock.p('Opłata zależy od tego, ile wyjść transakcja wydaje i tworzy, a nie od kwoty. Zwykle to mały ułamek jednego EPIC.'),
        HelpBlock.p('Przed wysłaniem jest widoczna jako **Opłata sieciowa**. **Maks.** obok kwoty wpisuje całe saldo do wydania pomniejszone o dokładną opłatę, więc nie zostaje reszta.'),
      ],
      id: HelpId.fees,
    ),
    HelpTopic(
      'safety',
      'Fraza odzyskiwania',
      'Te słowa to jedyny sposób, by odzyskać EPIC. Zapisz je na papierze i nigdy nikomu ich nie udostępniaj.',
      [
        HelpBlock.p('Fraza odzyskiwania (24 słowa w nowym portfelu) to klucz do pieniędzy. Dzięki niej portfel można przywrócić na dowolnym ${phone ? 'telefonie, tablecie lub komputerze' : 'komputerze'}, a każdy inny, kto ją ma, może zabrać EPIC.'),
        const HelpBlock.ul(['Zapisz słowa na papierze w tej kolejności i przechowuj go w bezpiecznym miejscu, offline.', 'Nigdy nie przechowuj ich jako zdjęcia, zrzutu ekranu ani pliku. Nigdy nie wpisuj ich na stronie internetowej ani na czacie.', 'Nikt z Epic Cash ani z tego portfela nigdy o nie nie poprosi.']),
        if (phone)
          HelpBlock.p('Aby znów zobaczyć słowa, otwórz $phrasePlace i wpisz $secret. Aplikacja nigdzie ich nie wysyła. Lepiej ich nie kopiować: po skopiowaniu portfel czyści schowek po 60 sekundach oraz gdy portfel się zablokuje lub zamknie.')
        else
          HelpBlock.p('Aby znów zobaczyć słowa, otwórz $phrasePlace i wpisz $secret. Lepiej ich nie kopiować: po skopiowaniu portfel czyści schowek po 60 sekundach oraz gdy portfel się zablokuje lub zamknie.'),
      ],
      id: HelpId.phrase,
    ),
    if (phone)
      const HelpTopic(
        'safety',
        'PIN lub hasło',
        'PIN lub hasło odblokowuje ten portfel na tym urządzeniu. Monety przywraca tylko fraza odzyskiwania.',
        [
          HelpBlock.p('PIN lub hasło odblokowuje ten portfel na tym urządzeniu; monety przywraca tylko fraza odzyskiwania. Hasło jest dłuższe i trudniejsze do odgadnięcia: co najmniej 10 znaków, nie same cyfry. Włączysz je w [[Ustawienia › Bezpieczeństwo|Settings › Security]].'),
          HelpBlock.p('Czas łamania pokazywany przy wyborze hasła to oszacowanie dla tego urządzenia.'),
          HelpBlock.p('**Nie pamiętasz?** Przywróć portfel z jego frazy odzyskiwania i wybierz nowe.'),
        ],
        id: HelpId.passphrase,
      ),
    HelpTopic(
      'safety',
      'Kopie zapasowe i przywracanie',
      'Fraza odzyskiwania to kopia zapasowa. Aby przywrócić portfel, wpisz jej słowa w „Przywróć z frazy”.',
      [
        const HelpBlock.p('Fraza odzyskiwania przywraca wszystko, co jest w łańcuchu, czyli saldo.'),
        HelpBlock.p('**Aby przywrócić** portfel na nowym ${phone ? 'urządzeniu' : 'komputerze'} lub po utracie: otwórz $restorePlace, wpisz słowa i wybierz ${phone ? 'PIN' : 'hasło'}. Po otwarciu portfel skanuje łańcuch w poszukiwaniu swoich wyjść. Saldo pojawi się po tym pierwszym skanowaniu; znalezione płatności są oznaczone jako **Przywrócono**.'),
        HelpBlock.p('**Czego przywracanie nie odtworzy:** tego, czego nigdy nie było w łańcuchu, np. kto ile zapłacił, notatek i etykiet, kontaktów, faktur, ustawień i nazw portfeli. Plik danych portfela je zachowuje: $historyBackupPlace.${phone ? ' Trzymaj ten plik poza tym urządzeniem, na przykład w chmurze lub na pendrivie.' : ''}'),
        const HelpBlock.p('**Plik danych portfela to nie fraza odzyskiwania.** Nie zawiera słów i sam nie przywróci portfela. Aby przywrócić: najpierw wpisz frazę odzyskiwania, potem zaimportuj plik; portfel zaproponuje to zaraz po przywróceniu.'),
        HelpBlock.p('**Saldo wygląda na błędne?** Uruchom $recheckPlace. Portfel jeszcze raz przeszukuje cały łańcuch w poszukiwaniu swoich wyjść.'),
        if (!phone)
          const HelpBlock.p('**Eksportuj CSV** zapisuje listę płatności jako plik arkusza o nazwie **epic-payments-<portfel>-<data>.csv**, z kolumnami: data, typ, stan, kwota, opłata, druga strona, notatka, ID slate, kernel i wysokość bloku. Plik nie jest szyfrowany: każdy, kto go ma, odczyta kwoty, daty, adresy i notatki. Nie można go ponownie zaimportować; do tego służy **Eksportuj dane portfela**.'),
        if (!phone)
          const HelpBlock.p('**Pliki portfela** są w [[Ustawienia › Pliki i logi › Folder portfela|Settings › Files & logs › Wallet folder]]. Zachowaj frazę odzyskiwania nawet przy ich kopii: zadziała, gdy pliki zginą.'),
      ],
      id: HelpId.backup,
    ),
    const HelpTopic(
      'safety',
      'Zanim zaimportujesz',
      'Import tylko odczytuje starsze portfele i pliki. Najpierw zrób kopię zapasową każdego portfela; importujesz na własne ryzyko.',
      [
        HelpBlock.p('To wczesna wersja nowej aplikacji.'),
        HelpBlock.p('Import tylko odczytuje stare portfele i pliki; nigdy ich nie usuwa ani nie zmienia.'),
        HelpBlock.p('Najpierw zrób kopię zapasową każdego portfela: jego frazy odzyskiwania oraz plików portfela, jeśli są.'),
        HelpBlock.p('Importujesz na własne ryzyko; za ewentualne straty nie przyjmuje się odpowiedzialności.'),
      ],
      id: HelpId.importWarning,
    ),
    if (!phone)
      HelpTopic(
        'network',
        'Pasek stanu',
        'Światła u dołu okna: węzeł, Epicbox i inne sposoby odbierania, każdy ze swoim stanem.',
        [
          HelpBlock.p('Każde światło to jedna usługa: **Węzeł**, **Epicbox**, a gdy są włączone, **Link · HTTP**${tor ? ' i **Tor**' : ''}. Kolor pokazuje stan; po wskazaniu kursorem widać nazwę i stan słowami.'),
          HelpBlock.p('Kliknięcie światła pokazuje jego stan, używany serwer i przycisk do jego ustawień.'),
          HelpBlock.p('Obok świateł: to, co dzieje się teraz, na przykład wysyłana płatność, potem cena EPIC i tryb połączenia. Wąskie okno zostawia światła, a pomija nazwy i cenę.'),
        ],
        id: HelpId.statusBar,
      ),
    HelpTopic(
      'network',
      phone ? 'Węzły' : 'Węzły: publiczny lub lokalny',
      phone
          ? 'Węzeł łączy portfel z siecią Epic Cash. Portfel używa węzła publicznego; wybierz inny, gdy zostaje w tyle.'
          : 'Węzeł łączy portfel z siecią Epic Cash. Węzeł publiczny jest najszybszy; lokalny działa na tym komputerze.',
      [
        const HelpBlock.p('Portfel potrzebuje węzła, aby czytać łańcuch (saldo i potwierdzenia) i publikować transakcje w sieci.'),
        if (phone)
          HelpBlock.p('**Węzeł publiczny** to jeden z węzłów prowadzonych przez innych. Działa od razu. Kto go prowadzi, widzi adres IP portfela i o które wyjścia portfel pyta${tor ? '; w trybie **Tylko Tor** portfel łączy się z nim przez Tor' : ''}.')
        else
          const HelpBlock.ul(['**Węzeł publiczny** (domyślnie): jeden z publicznych węzłów prowadzonych przez innych. Działa od razu. Kto go prowadzi, widzi adres IP portfela i o które wyjścia portfel pyta.', '**Węzeł lokalny**: działa na tym komputerze jako osobny program, który uruchamia się i zatrzymuje razem z aplikacją. Najpierw pobiera cały łańcuch, potem codziennie trochę; na dysku zajmuje około 5 GB i powoli rośnie. Gdy się synchronizuje, portfel pokazuje jego postęp i używa węzła publicznego. Zobacz „Uruchamianie węzła lokalnego”.']),
        if (phone)
          HelpBlock.p('Dotknij ikony węzła na karcie Portfel, aby zobaczyć stan węzła i przełączyć się na inny. Wysyłanie wymaga zsynchronizowanego węzła; przy stanie takim jak **12 w tyle** lub **Nie odpowiada** portfel sam przechodzi na inny węzeł z listy, chyba że Automatyczna zmiana węzła jest wyłączona: wtedy trzeba wybrać inny. Aby dodać węzeł po adresie, otwórz $nodePlace i wpisz adres w polu nad listą.')
        else
          HelpBlock.p('Zmienisz go w $nodePlace: każdy węzeł jest wymieniony ze swoim stanem. Kliknij jednego, aby od razu przełączyć się na niego, albo wpisz adres, aby przefiltrować listę lub dodać węzeł. Wysyłanie wymaga zsynchronizowanego węzła; gdy węzeł zostaje w tyle, portfel proponuje inny. **Węzeł** na pasku stanu pokazuje jego stan.'),
      ],
      id: HelpId.node,
    ),
    if (!phone)
      HelpTopic(
        'network',
        'Uruchamianie węzła lokalnego',
        'Porty, peery, dane łańcucha i dostęp właściciela węzła, który działa na tym komputerze.',
        [
          HelpBlock.p('Węzeł lokalny to osobny program dołączony do aplikacji. Ma własną kopię łańcucha, więc portfel nie pyta nikogo innego. Zajmuje na dysku około 5 GB i powoli rośnie; najpierw pobiera cały łańcuch, potem codziennie trochę. Dopóki nie jest zsynchronizowany, nic nie da się przez niego wysłać ani odebrać, a portfel może w tym czasie używać węzła publicznego.'),
          HelpBlock.ul([
            '**Uruchamiaj z aplikacją** uruchamia węzeł przy starcie i synchronizuje go, dopóki aplikacja jest otwarta. Zatrzymuje się, gdy aplikacja się zamyka.',
            '**Porty.** Port API (3413) to ten, z którym rozmawia portfel; port P2P (3414) to ten, przez który inne węzły łączą się z tym. Zmieniaj je tylko wtedy, gdy inny węzeł na tym komputerze lub w tej sieci już ich używa. Węzeł uruchamia się ponownie z nowymi portami.',
            '**Peery.** Węzeł sam znajduje peery. Preferowane peery są dodawane najpierw. Maks. przychodzących i Maks. wychodzących przyjmują liczbę od 8 do 500. Peery można zablokować i odblokować na karcie Peery.',
            '**Dane łańcucha.** **Użyj istniejących** pozwala węzłowi czytać dane łańcucha, które zostawił inny węzeł Epic na tym komputerze, zamiast je pobierać; nic nie jest kopiowane, a Usuń dane łańcucha jest dla tego folderu wyłączone. **Usuń** kasuje dane łańcucha tego węzła; cały łańcuch pobierze się ponownie przy następnym uruchomieniu. Klucze i historia zostają.',
            '**Dostęp właściciela.** Etap synchronizacji i peery pochodzą z API właściciela węzła. Jego sekret to pierwsza linia pliku **.api_secret** w folderze danych węzła. Portfel trzyma sekret w pęku kluczy tego komputera, nigdy w ustawieniach ani w pliku danych portfela. Do węzła na innym komputerze sekret idzie jawnie przez http, czytelny w tej sieci: w sieci współdzielonej użyj VPN lub https.',
          ]),
        ],
        id: HelpId.localNode,
      ),
    if (!phone)
      HelpTopic(
        'network',
        'Czy ten komputer powinien uruchamiać węzeł?',
        'Węzeł lokalny pasuje do portfela otwartego przez godziny. Węzeł publiczny pasuje do krótkich wizyt.',
        [
          HelpBlock.p('Węzeł lokalny jest zsynchronizowany tylko wtedy, gdy aplikacja jest otwarta. Po przerwie najpierw nadrabia pominięte bloki, więc im dłużej portfel pozostaje otwarty, tym większa część tego czasu przypada na stan, w którym węzeł jest zsynchronizowany, utrzymuje prywatność zapytań i przekazuje bloki innym węzłom.'),
          HelpBlock.ul([
            '**Większość dnia.** Dobry wybór: węzeł jest zsynchronizowany prawie cały czas.',
            '**Godzina lub dwie.** Działa, z nadrabianiem na początku każdej wizyty.',
            '**Kilka minut.** Większość każdej wizyty schodzi na nadrabianie. Węzeł publiczny jest szybszy.',
            '**Z limitem lub mobilne.** Pierwsza synchronizacja pobiera cały łańcuch, około 5 GB. Uruchom ją na połączeniu bez limitu danych.',
          ]),
          HelpBlock.p('Sprawdzenie dopasowania zadaje te dwa pytania, gdy w $nodePlace wybrano węzeł lokalny. Podpowiada odpowiedź na podstawie tego, jak długo portfel był otwarty w ostatnich dniach; czas liczony jest tylko na tym komputerze i nigdzie nie jest wysyłany. W Windows sprawdza też, czy połączenie ma limit danych.'),
        ],
        id: HelpId.nodeFit,
      ),
    HelpTopic(
      'network',
      'Epicbox',
      'Serwer Epicbox przenosi płatności między portfelami i przechowuje je, gdy drugi portfel jest offline.',
      [
        const HelpBlock.p('Oba portfele biorą udział w każdej transakcji, więc wiadomości między nimi potrzebują miejsca spotkań. Serwer Epicbox jest takim miejscem: przechowuje płatność wysłaną do tego portfela, aż portfel będzie online, i przekazuje odpowiedź portfela. Wiadomości są szyfrowane, a Epicbox nie może wydać monet.'),
        const HelpBlock.p('Adres Epicbox to klucz publiczny portfela, potem **@** i nazwa jego serwera Epicbox.'),
        const HelpBlock.p('**Stary adres Epicbox.** Ten adres kończy się nazwą serwera. Portfel używa serwera wybranego przez Ciebie i zmienia go tylko wtedy, gdy wybierzesz inny. Inny serwer to inny adres.'),
        const HelpBlock.p('**Skrzynki.** Płatności na Twój adres epic1 idą przez Epicmail, za pośrednictwem skrzynek. Portfel sam wybiera skrzynki ze swojej listy. W razie potrzeby dodaj kolejne.'),
        if (phone)
          HelpBlock.p('Serwer ustawisz, dotykając ikony Epicbox na karcie Portfel lub w $epicboxPlace: każdy serwer jest wymieniony ze swoim stanem. Dotknij jednego i potwierdź albo wpisz adres, aby przefiltrować listę lub dodać serwer. Wybór innego serwera zmienia część po @, więc przekaż nowy adres osobom, które płacą. Inne portfele Epic Cash też używają Epicbox; dwa portfele mogą używać różnych serwerów.')
        else
          HelpBlock.p('Serwer ustawisz w $epicboxPlace: każdy serwer jest wymieniony ze swoim stanem. Kliknij jednego i potwierdź albo wpisz adres, aby przefiltrować listę lub dodać serwer. Wybór innego serwera zmienia część po @, więc przekaż nowy adres osobom, które płacą. Inne portfele Epic Cash też używają Epicbox; dwa portfele mogą używać różnych serwerów.'),
      ],
      id: HelpId.epicbox,
    ),
    if (tor && phone)
      HelpTopic(
        'network',
        'Tor',
        'Tryb połączenia Tylko Tor kieruje połączenia portfela przez Tor i daje mu adres .onion. Wolniej. Domyślnie wyłączony.',
        [
          HelpBlock.p('W trybie $torPlace połączenie z Epicbox idzie przez Tor, płatność na adres .onion idzie przez Tor, a portfel ma własny adres Tor (kończy się na .onion), na który inne portfele mogą płacić bezpośrednio.'),
          const HelpBlock.ul([
            'Węzeł, serwer Epicbox i adresy pozostają te same.',
            'Płatność Link na adres onion idzie przez Tor; Wyślij pokazuje, czy płatność idzie przez Tor.',
            'Wolniej niż bez Tora. W niektórych krajach Tor jest blokowany; tam się nie połączy.',
            'Odbieranie na adres .onion działa, gdy aplikacja jest otwarta; Epicbox działa obok.',
          ]),
          const HelpBlock.p('**Uruchamianie…** oznacza, że Tor się łączy; objęte nim połączenia czekają i nigdy nie idą inną drogą. **Brak połączenia** oznacza niepowodzenie: Ponów lub wybierz inny tryb. Niektóre portfele pokazują adres Tor bez .onion; to ten sam adres.'),
        ],
        id: HelpId.tor,
      )
    else if (tor)
      const HelpTopic(
        'network',
        'Tor',
        'Tryb połączenia Tylko Tor kieruje połączenia portfela przez Tor, bez otwierania portów. Wolniej. Domyślnie wyłączony.',
        [
          HelpBlock.p('Z włączonym Torem połączenie z serwerem Epicbox idzie przez Tor, a portfel ma adres Tor (kończy się na .onion), na który inne portfele mogą płacić bezpośrednio, z dowolnego miejsca, bez przekierowywania czegokolwiek na routerze. Włączenie Tora nie zmienia adresu Epicbox.'),
          HelpBlock.ul([
            'Włącz go w [[Ustawienia › Sieć i prywatność › Tylko Tor|Settings › Network & privacy › Tor only]] albo w menu trybu połączenia na pasku stanu. **Tor** na pasku stanu pokazuje jego stan.',
            'Gdy Tor się uruchamia lub nie jest połączony, to, co idzie przez Tor, czeka; nic nie idzie obok. Ponów lub wybierz inny tryb połączenia.',
            'Płatności Link na adres http(s) nie idą przez Tor; Wyślij o tym informuje.',
            'Odbieranie przez Link · HTTP jest wyłączone, gdy Tor jest włączony: płatności prosto z innego portfela docierają na adres Link · Tor.',
            'W niektórych krajach Tor jest blokowany lub niedozwolony; tam się nie połączy.',
          ]),
          HelpBlock.p('Niektóre portfele pokazują adres bez .onion; to ten sam adres.'),
        ],
        id: HelpId.tor,
      ),
    HelpTopic(
      'network',
      'Tryby połączenia',
      tor
          ? 'Wszystkie połączenia, Tylko Tor, Tylko węzeł lub Wyłącznik awaryjny: z czym łączy się każdy z nich i jak płacić z portfela, który nigdy nie wchodzi online.'
          : 'Wszystkie połączenia, Tylko węzeł lub Wyłącznik awaryjny: z czym łączy się każdy z nich i jak płacić z portfela, który nigdy nie wchodzi online.',
      [
        HelpBlock.p('To, ile internetu używa portfel, to jeden wybór, tryb połączenia, w $netPlace, a portfel go zapamiętuje. ${phone ? 'Poza trybem **Wszystkie połączenia** oznaczenie na karcie Portfel podaje tryb; dotknij go, by go zmienić.' : 'Menu trybu połączenia na pasku stanu pokazuje tryb; kliknij je, by go zmienić.'}'),
        HelpBlock.ul([
          '**Wszystkie połączenia**: wszystko, do czego portfel jest skonfigurowany: węzeł, Epicbox, Link, stan serwerów, cena i sprawdzanie aktualizacji.',
          if (tor)
            '**Tylko Tor**: każde połączenie idzie przez Tor, także z węzłem i Epicbox. Dopóki Tor nie jest gotowy, nic się nie łączy, a ikony stanu mówią **Oczekiwanie na Tor**. Odbieranie przez Link · HTTP zostaje wyłączone.',
          '**Tylko węzeł**: portfel rozmawia tylko z używanym węzłem, pierwszym na liście węzłów. Wyłączone są Epicbox, Link, stan serwerów, cena, sprawdzanie aktualizacji, linki do eksploratora, zgłoszenia problemów, parowanie i połączone urządzenia. ${phone ? '**Bezpośrednio · Płatność QR** i **Bezpośrednio · Przesyłanie pliku**' : '**Bezpośrednio · Przesyłanie pliku**'} działają.${tor ? ' Gdy Tor jest włączony, z węzłem łączy się przez Tor.' : ''}',
          '**Wyłącznik awaryjny**: nic się nie łączy, także węzeł. Portfel otwiera się z ostatnio znanym saldem i historią. Możesz tworzyć, podpisywać i kończyć płatności przez ${phone ? '**Bezpośrednio · Przesyłanie pliku** i **Bezpośrednio · Płatność QR**' : '**Bezpośrednio · Przesyłanie pliku**'}, pokazywać adres, robić kopię zapasową i eksportować. Płatności czekające na odbiorcę są wstrzymane i wznawiają się po wyjściu z Wyłącznika awaryjnego.',
        ]),
        const HelpBlock.h('Jaki węzeł w trybie Tylko węzeł', anchor: HelpAnchor.ownNode),
        HelpBlock.p('Używany węzeł widzi każde zapytanie portfela. Węzeł na $device lub w sieci lokalnej zachowuje to w tajemnicy i odpowiada szybko. Działa każdy węzeł. Wybierz go w $nodePlace.'),
        const HelpBlock.h('Płacenie przy Wyłączniku awaryjnym', anchor: HelpAnchor.coldStorage),
        HelpBlock.ol([
          'Utwórz płatność jak zwykle przez ${phone ? '**Bezpośrednio · Przesyłanie pliku** lub **Bezpośrednio · Płatność QR**' : '**Bezpośrednio · Przesyłanie pliku**'} i dokończ ją, gdy wróci odpowiedź.',
          'Portfel pokaże **Gotowa, nieopublikowana**: płatność jest kompletna, ale opublikować ją może tylko urządzenie online.',
          '**Zapisz plik** lub ${phone ? '**Pokaż kod QR**' : '**Skopiuj** tekst'}, a potem zanieś na urządzenie online.',
          phone
              ? 'Tam w menu Aktywności wybierz **Opublikuj gotową płatność**, wczytaj plik lub zeskanuj kod i naciśnij **Opublikuj**. Zrobi to każdy portfel Epic Cash; klucz nie jest potrzebny.'
              : 'Tam w Odbierz, w karcie **Pliki płatności**, naciśnij **Otwórz** i wybierz plik: portfel go publikuje. Zrobi to każdy portfel Epic Cash; klucz nie jest potrzebny.',
          'Tutaj płatność pokaże **Do opublikowania gdzie indziej**, a po wyjściu z Wyłącznika awaryjnego i gdy portfel zobaczy ją w łańcuchu, **Potwierdzanie**.',
        ]),
        HelpBlock.p('Usługi wyłączone przez tryb są szare jako **Wyłączone (Tylko węzeł)**: to tryb, nie błąd. Przy przełączaniu nic nie jest anulowane; płatność czekająca na odbiorcę przez Epicbox wznawia się, gdy tryb znów pozwoli połączyć się z Epicbox.'),
        HelpBlock.p('**Automatyczna zmiana węzła** jest domyślnie włączona. Gdy wybrany węzeł przestaje odpowiadać lub zostaje w tyle, portfel przechodzi na najlepszy działający węzeł z listy, tylko na czas tej sesji: wybrany węzeł zostaje zapisany, a portfel wraca na niego przy następnym uruchomieniu albo gdy węzeł zostanie wybrany ręcznie. Gdy żaden węzeł z listy nie odpowiada, portfel próbuje dalej i łączy się, gdy tylko któryś odpowie. Nigdy nie zmienia węzła w trybach Tylko węzeł i Wyłącznik awaryjny${phone ? '' : ' ani nie odchodzi od węzła na tym komputerze'}${tor ? ', a przy Tylko Tor przechodzi tylko na węzeł osiągalny przez Tor' : ''}.'),
      ],
      id: HelpId.modes,
    ),
    HelpTopic(
      'network',
      'Zaawansowane',
      'Na początku wyłączone. Każdy przełącznik pokazuje kolejną część portfela w miejscu, do którego należy.',
      [
        const HelpBlock.p('**Zaawansowane** to strona w ustawieniach z częściami, których większość osób nigdy nie potrzebuje. Wszystko na niej jest na początku wyłączone, żeby portfel pozostał prosty. Przełącznik dodaje swoją część tam, gdzie jej miejsce, a **Ukryj wszystko ponownie** wyłącza je wszystkie.'),
        HelpBlock.ul([
          '**Wyjścia**: strona Wyjścia z monetami, z których składa się saldo, i to, co można z nimi zrobić.',
          '**Szczegóły techniczne**: ID slate, kernel, commitmenty i wysokość bloku w ${phone ? 'szczegółach płatności' : 'transakcji'}. Bez tego link **Więcej** przy transakcji pokazuje je jednorazowo.',
          if (phone)
            '**Opcje wysyłki**: Strategia, Podziel resztę i Publikowanie płatności, w $sendPlace: które wyjścia wydaje płatność, czy jej reszta jest dzielona i jak jest publikowana.'
          else
            '**Opcje wysyłki**: sekcja w Wyślij, w której płatność wybiera Najmniejsze lub Wszystkie i czy dzielić resztę. W $sendPlace pokazują domyślne ustawienia obu i **Publikowanie płatności**.',
          '**Szczegóły serwerów**: hosty, opóźnienie, wersja i wysokość bloku na listach węzłów i Epicbox oraz na karcie stanu.',
          if (phone)
            '**Sprawdź od wysokości**: pozwala funkcji Sprawdź saldo zacząć od wysokości bloku lub daty zamiast od pierwszego bloku. Przywracanie zawsze daje taki wybór.'
          else
            '**Sprawdź od wysokości**: pozwala funkcji Sprawdź saldo odrzucić także niepotwierdzone transakcje. Przywracanie każdemu daje wybór bloku początkowego.',
          if (phone) '**Bezpośrednio · Przesyłanie pliku**: Przesyłanie pliku w $payPlace, aby płacić lub dostawać płatności plikiem, który przekazujesz sam.',
          if (!phone) '**Węzeł lokalny**: pozwala temu komputerowi uruchomić własny węzeł, w $nodePlace.',
          if (!phone) '**Logi**: grupa Logi w $filesPlace, by otworzyć folder logów lub wyczyścić logi. Zgłoszenie problemu i tak dołącza log.',
          '**Parowanie**: włączone w każdym portfelu, więc nie ma tu przełącznika. Zobacz „Czym jest parowanie”.',
          '**Faktury**: tu nie ma przełącznika. Każdy sparowany kontakt ma własny przełącznik **Zezwól na faktury**. Zobacz „Faktury od sparowanych kontaktów”.',
          '**Połączone urządzenia**: włączone w każdym portfelu, więc nie ma tu przełącznika. Nadal są oznaczone jako eksperyment. Zobacz „Jak działają połączone urządzenia”.',
        ]),
        HelpBlock.p('**Potwierdzenia** określają, ile bloków odebrana płatność czeka, zanim jej wyjścia będzie można wydać: domyślnie $defaultMinimumConfirmations, od $minMinimumConfirmations do $maxMinimumConfirmations. Mniej potwierdzeń to szybciej, ale mniej bezpiecznie.${phone ? '' : ' Ustawia się je w $payPlace.'}'),
        HelpBlock.p(phone ? 'Tryb połączenia i **Automatyczna zmiana węzła** są w $netPlace: zobacz „Tryby połączenia”.' : 'Tryb połączenia jest w $netPlace: zobacz „Tryby połączenia”. **Automatyczna zmiana węzła** jest w $nodePlace.'),
      ],
      id: HelpId.advanced,
    ),
    HelpTopic(
      'trouble',
      'Rozwiązywanie problemów',
      phone
          ? 'Najczęściej węzeł wciąż się synchronizuje albo odbiorca jeszcze nie odpowiedział.'
          : 'Najczęściej węzeł wciąż się synchronizuje, odbiorca jeszcze nie odpowiedział albo port jest zajęty.',
      [
        if (phone)
          const HelpBlock.p('**„Synchronizacja węzła” lub „Nie można teraz połączyć się z siecią.”** Wysyłanie wymaga węzła, który odpowiada i nadrobił zaległości. Naciśnij **Ponów** w Wyślij, poczekaj chwilę albo dotknij ikony węzła na karcie Portfel i wybierz inny węzeł.')
        else
          const HelpBlock.p('**„Węzeł niezsynchronizowany”: nie można wysłać.** Wysyłanie będzie możliwe, gdy węzeł nadrobi zaległości. Poczekaj chwilę albo wybierz inny węzeł w [[Ustawienia › Węzeł|Settings › Node]].'),
        if (phone)
          const HelpBlock.p('**„… nie odpowiada. Portfel próbuje dalej.”** Portfel nie może połączyć się ze swoim serwerem Epicbox. Poczekaj chwilę; jeśli to nie minie, sprawdź połączenie albo dotknij ikony Epicbox na karcie Portfel i wybierz inny serwer. W tym czasie działa Bezpośrednio · Przesyłanie pliku.')
        else
          HelpBlock.p('**„… nie odpowiada. Portfel próbuje dalej.”** Portfel nie może połączyć się ze swoim serwerem Epicbox. Poczekaj chwilę; jeśli to nie minie, sprawdź połączenie albo wybierz inny serwer w $epicboxPlace. W tym czasie działa Bezpośrednio · Przesyłanie pliku.'),
        HelpBlock.p('**„Ta sieć blokuje …”** Sieć, z której teraz korzystasz, nie przepuszcza połączenia portfela z jego serwerem Epicbox. Pomaga inna sieć${tor ? ' albo **Włącz Tor**' : ''}. Adres się nie zmienia.'),
        HelpBlock.p('**Płatność ma stan „Czeka na odbiorcę”.** Portfel odbiorcy jeszcze nie odpowiedział. Poproś odbiorcę o otwarcie portfela. Jeśli to nigdy nie nastąpi, anuluj płatność w $cancelPlace, aby odblokować monety.'),
        if (phone)
          const HelpBlock.p('**Płatność nie dotarła.** Sprawdź ikony stanu na karcie Portfel: węzeł zsynchronizowany, Epicbox połączony. Po zmianie serwera Epicbox nadawca potrzebuje nowego adresu. Portfel nadawcy musi też zakończyć transakcję; potem czeka na potwierdzenia.')
        else
          const HelpBlock.p('**Płatność nie dotarła.** Sprawdź pasek stanu: **Węzeł** zsynchronizowany, **Epicbox** połączony. Po zmianie serwera Epicbox nadawca potrzebuje nowego adresu. Portfel nadawcy musi też zakończyć transakcję; potem czeka na potwierdzenia.'),
        if (phone && tor)
          const HelpBlock.p('**Tor pokazuje „Brak połączenia”.** Tor nie mógł połączyć się ze swoją siecią. Naciśnij **Ponów** w Odbierz lub Wyślij albo wybierz inny tryb w [[Ustawienia › Sieć i prywatność|Settings › Network & privacy]]; w tym czasie nic nie wychodzi.'),
        if (!phone) ...[
          HelpBlock.p('**„Port ${appConfig.httpListenPort} jest używany przez inny program”.** Inny program, często inny portfel Epic, używa tego portu do płatności Link · HTTP. Zamknij go, potem naciśnij Spróbuj ponownie w Odbierz. ${tor ? 'Epicbox, Link · Tor i Bezpośrednio · Przesyłanie pliku działają' : 'Epicbox i Bezpośrednio · Przesyłanie pliku działają'} w tym czasie dalej.'),
          const HelpBlock.p('**„Inny program Epic używa tego folderu”.** Inny portfel lub węzeł Epic ma otwarte te same pliki. Zamknij go i spróbuj ponownie.'),
        ],
        if (phone)
          const HelpBlock.p('**Zapomniany PIN.** Usuń portfel na ekranie odblokowania i przywróć go z frazy odzyskiwania z nowym PIN-em. Bez frazy EPIC nie da się odzyskać.')
        else
          const HelpBlock.p('**„Nieprawidłowe hasło”.** Sprawdź Caps Lock i układ klawiatury. Zapomniane hasło: przywróć portfel z frazy odzyskiwania i wybierz nowe.'),
        HelpBlock.p(tor
            ? '**Akcja jest wyszarzona i wymienia tryb albo mówi „Oczekiwanie na Tor”.** W $netPlace włączono Tylko Tor, Tylko węzeł lub Wyłącznik awaryjny. Przywróć tam tryb Wszystkie połączenia albo poczekaj, aż Tor się połączy.'
            : '**Akcja jest wyszarzona i wymienia tryb.** W $netPlace włączono Tylko węzeł lub Wyłącznik awaryjny. Przywróć tam tryb Wszystkie połączenia.'),
        HelpBlock.p('**Saldo wygląda na błędne.** Uruchom $recheckPlace.'),
      ],
      id: HelpId.trouble,
    ),
    const HelpTopic(
      'trouble',
      'Płatności z innego urządzenia',
      'Płatność, której to urządzenie nie wykonało ani nie odebrało samo: ten portfel jest też na innym urządzeniu.',
      [
        HelpBlock.p('Wiersz **Wysłano z innego urządzenia** lub **Odebrano na innym urządzeniu** to płatność wykonana lub odebrana na innym urządzeniu z tym portfelem, na przykład na telefonie lub drugim komputerze, na którym przywrócono ten portfel. To urządzenie ją wyświetla, bo sieć pokazuje monety jako wydane lub odebrane.'),
        HelpBlock.p('Tu znana jest tylko kwota. W wysłanej płatności kwota obejmuje opłatę. Komu zapłacono, wie tylko urządzenie, które ją wysłało. Połącz oba urządzenia, aby każde widziało płatności drugiego ze szczegółami: zobacz „Jak działają połączone urządzenia”.'),
        HelpBlock.p('**Żadne inne urządzenie nie ma tego portfela?** Najpierw sprawdź w innym węźle: przełącz węzeł i użyj „Sprawdź saldo”. Węzeł, który pomija monety w odpowiedziach, może sprawić, że wyglądają na wydane. Jeśli płatność nadal widać, ktoś inny może znać frazę odzyskiwania: przenieś EPIC do nowego portfela z nową frazą odzyskiwania.'),
        HelpBlock.h('Dla zaawansowanych', anchor: ''),
        HelpBlock.p('Portfel znajduje te płatności, sprawdzając swoje monety w łańcuchu. Kwota to to, co opuściło ten portfel po odjęciu reszty, która wróciła, albo to, co wpłynęło.'),
        HelpBlock.p('**Płatność, która kończy się komunikatem „Węzeł pokazuje te monety jako już wydane, a to urządzenie ich nie wydało. Najpewniej zrobiło to inne urządzenie z tym portfelem.”**, została zwolniona. Portfel się odświeża; wyślij ponownie, gdy saldo będzie poprawne.'),
      ],
      id: HelpId.otherWallet,
    ),
    HelpTopic(
      'trouble',
      'Anulowanie płatności',
      'Kiedy anulowanie jest pewne, kiedy nie, i co dzieje się z monetami.',
      [
        const HelpBlock.p('Anulowanie zatrzymuje płatność, która jeszcze nie przeszła. Czy jest pewne, zależy od jednej rzeczy: czy druga strona ma już wszystko, czego potrzebuje, by dokończyć płatność. Jeśli nie, anulowanie jest pewne: płatność nie może przejść bez tego portfela, a anulowanie jest bez opłaty. Jeśli tak, druga strona wciąż mogłaby dokończyć płatność, a anulowanie oznacza przeniesienie monet z powrotem do tego portfela.'),
        const HelpBlock.h('Odzyskaj monety', anchor: HelpAnchor.recover),
        const HelpBlock.p('**Odzyskaj monety** odsyła monety płatności z powrotem do tego portfela, za zwykłą opłatą sieciową. Gdy sieć to potwierdzi, stara płatność już nigdy nie przejdzie. Do tego czasu druga strona wciąż mogłaby dokończyć płatność; jeśli to zrobi, pokaże się ona jako zapłacona.'),
        const HelpBlock.h('Wysyłanie', anchor: HelpAnchor.sending),
        const HelpBlock.p('Płatność wysłana z tego portfela najpierw czeka na odpowiedź drugiej strony. Dopóki czeka, anulowanie jest pewne: bez tego portfela nic nie może przejść, a monety są od razu odblokowane. Bez opłaty. Drugi portfel może nadal pokazywać płatność jako oczekującą, ale nie może jej dokończyć.'),
        HelpBlock.p('Gdy odpowiedź wróci, ten portfel kończy płatność i publikuje ją w sieci w jednym kroku. Płatności, która dotarła do sieci, nie da się anulować, cofnąć ani zwrócić; tylko odbiorca może ją odesłać. Jeśli sieć jej nie przyjmie, płatność i tak jest kompletna i wciąż może przejść później. ${phone ? 'Po około dniu portfel proponuje „Odzyskaj monety”: odsyła monety z powrotem do tego portfela, za zwykłą opłatą sieciową.' : 'Portfel proponuje opublikować ją ponownie albo anulować. To anulowanie najpierw sprawdza sieć i odmawia, gdy sieć już ma płatność. W przeciwnym razie proponuje „Odzyskaj monety”: odsyła monety z powrotem do tego portfela, za zwykłą opłatą sieciową.'}'),
        const HelpBlock.p('Płatność, na którą nikt nie odpowiada, anuluje się sama po około 7 dniach (10 080 blokach), a monety są odblokowane. Dotyczy to tak samo płatności Epicbox, Link i Bezpośrednio: anulowanie jest pewne, dopóki odpowiedź drugiej strony nie trafi do tego portfela.'),
        HelpBlock.p('**Płatność wygląda, jakby utknęła.** Zwykle drugi portfel jest offline. Poczekaj albo anuluj ją w $cancelPlace i wyślij ponownie. Anulowana płatność nie może przejść później.'),
        const HelpBlock.h('Odbieranie', anchor: HelpAnchor.receiving),
        const HelpBlock.p('Gdy płatność przychodzi, ten portfel odpowiada od razu i żadne jego monety nie są blokowane. Od tej chwili portfel nadawcy kończy płatność i publikuje ją w sieci. Anulowanie jest niedostępne przez 15 minut, a dłużej, gdy nadawca zgłasza, że ją opublikował.'),
        const HelpBlock.p('Potem anulowanie usuwa płatność, której nadawca nigdy nie opublikował. Nie jest pewne: portfel najpierw sprawdza sieć i odmawia, gdy płatność już tam jest. Anulowana płatność pozostaje pod obserwacją. Jeśli nadawca opublikuje ją później, i tak dotrze i pokaże się jako odebrana.'),
        const HelpBlock.h('Faktury', anchor: HelpAnchor.requests),
        const HelpBlock.p('Faktura wysłana z tego portfela nie trzyma żadnych monet, dopóki nie zostanie opłacona. Do tego czasu można ją wycofać w każdej chwili: płacący nie może już jej opłacić i żadne monety się nie przenoszą. Faktura, której nikt nie opłaci, wygasa po 24 godzinach. Fakturę pokazaną jako kod QR można opłacić raz; drugi skan jest odrzucany, więc nic nie jest płacone dwa razy.'),
        const HelpBlock.p('Faktura opłacona z tego portfela działa odwrotnie: druga strona ma już wszystko, czego potrzebuje, by dokończyć płatność. Anulowanie pojawia się, gdy minie czas faktury, około dnia po opłaceniu, albo wcześniej, gdy druga strona ją wycofa. Anulowanie to tu „Odzyskaj monety”: odsyła monety z powrotem do tego portfela, za zwykłą opłatą sieciową, więc stara płatność nie może już przejść. Jeśli sieć nie odpowie, portfel ponawia próbę, dopóki jest otwarty; jeśli sieć je odrzuci, można ponownie użyć „Odzyskaj monety”. Do tego czasu druga strona wciąż mogłaby dokończyć płatność, a jeśli to zrobi, pokaże się ona jako zapłacona.'),
      ],
      id: HelpId.cancel,
    ),
    if (!phone)
      const HelpTopic(
        'maintenance',
        'Porządkowanie starych folderów portfeli',
        '„Usuń z listy” zostawia folder portfela na dysku. Folder usuwa się ręcznie, mając zapisaną frazę odzyskiwania lub gdy portfel jest pusty.',
        [
          HelpBlock.ul([
            '**Usuń z listy** w [[Ustawienia › Portfele|Settings › Wallets]] zdejmuje portfel z listy. Jego folder zostaje na dysku, a strona proponuje go ponownie w grupie **Usunięte z listy**.',
            '**Usunięcie folderu portfela bez jego frazy odzyskiwania oznacza utratę EPIC, które zawiera.** Usuwaj tylko portfel z zapisaną frazą albo pusty i już niepotrzebny.',
            'Foldery leżą w **wallets** w folderze danych (**Otwórz folder** obok [[Ustawienia › Pliki i logi › Pliki aplikacji|Settings › Files & logs › App files]]), po jednym na portfel, nazwane jego identyfikatorem; **WALLET.txt** w środku podaje nazwę portfela. Przy zamkniętym BT Wallet usuń tylko ten jeden folder identyfikatora, a resztę zostaw bez zmian.',
          ]),
        ],
        id: HelpId.cleanup,
      ),
    HelpTopic(
      phone ? 'network' : 'maintenance',
      phone ? 'Listy serwerów' : 'Plik ustawień',
      phone ? 'Z którego węzła i serwera Epicbox korzysta portfel.' : 'Jeden plik zawiera listy węzłów i serwerów Epicbox. Błąd w nim nigdy nie kosztuje ostatnich dobrych ustawień.',
      [
        if (phone) ...[
          HelpBlock.p(
            'Listy węzłów i serwerów Epicbox zmienia się w $nodePlace i $epicboxPlace.',
          ),
          HelpBlock.ul([
            '**Pierwszy serwer każdej listy jest tym używanym.** Wybrany serwer przechodzi na górę; zmiana kolejności zmienia używany. Gdy pierwszy węzeł nie odpowiada, próbowany jest następny.',
            '**Pierwszy serwer Epicbox jest w adresie Epicbox każdego portfela.** Gdy na górę trafi inny, każdy portfel dostaje nowy adres; płatności wysłane na stary adres nie dochodzą.',
          ]),
        ] else ...[
          HelpBlock.p(
            'Plik **settings.toml** zawiera listy węzłów i serwerów Epicbox oraz trzy przełączniki: stan serwerów, sprawdzanie aktualizacji i ceny. Wszystko inne przychodzi z aplikacją. Leży w folderze danych: **~/.epic_cash_desktop/settings.toml** w Linuksie i macOS, **%USERPROFILE%\\.epic_cash_desktop\\settings.toml** w Windows (**Otwórz folder** obok [[Ustawienia › Pliki i logi › Pliki aplikacji|Settings › Files & logs › App files]]).',
          ),
          HelpBlock.ul([
            'Zmiana w aplikacji jest od razu zapisywana do pliku. Zmiana zapisana w pliku działa także w trakcie pracy aplikacji.',
            '**Pierwszy serwer każdej listy jest tym używanym.** Wybrany serwer przechodzi na górę; zmiana kolejności zmienia używany. Gdy pierwszy węzeł nie odpowiada, próbowany jest następny.',
            '**Pierwszy serwer Epicbox jest w adresie Epicbox każdego portfela.** Gdy na górę trafi inny, każdy portfel dostaje nowy adres; płatności wysłane na stary adres nie dochodzą.',
            '**Błąd w pliku:** ostatnie dobre ustawienia pozostają w użyciu, komunikat wskazuje wiersz, a uszkodzony plik nigdy nie jest nadpisywany.',
            'Plik z błędami aplikacja zostawia bez zmian i pokazuje wiersz do poprawienia.',
            'Usunięty plik jest zapisywany ponownie.',
          ]),
        ],
      ],
      id: HelpId.settingsFile,
    ),
    ...deviceHelpTopics('pl'),
  ];
}
