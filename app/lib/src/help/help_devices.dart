// SPDX-License-Identifier: Apache-2.0
/// Help on linked devices, for the phone and the desktop, in the app's six languages: how linked
/// devices work (with the sync picture and the live status panel, `HelpTopic.devices`), a lost
/// device, money set aside for the other device. Each language's topic list
/// (help_content.dart, help_`<lang>`.dart) ends with these; they show while Linked devices is on
/// ([helpTopicFeature]).
library;

import 'help_content.dart';
import 'help_devices_example.dart';

/// The linked devices topics in [lang] (`en`, `de`, `pl`, `ru`, `zh`, `th`).
/// Example: savings and spending follows How linked devices work.
List<HelpTopic> deviceHelpTopics(String lang) => [
  for (final t in switch (lang) {
    'de' => _de(),
    'pl' => _pl(),
    'ru' => _ru(),
    'zh' => _zh(),
    'th' => _th(),
    _ => _en(),
  }) ...[t, if (t.id == HelpId.linkedDevices) linkExampleTopic(lang)],
];

List<HelpTopic> _en() {
  // Linked devices is a page of Settings itself, on the phone as on the desktop.
  const place = '[[Settings › Linked devices]]';
  return [
    HelpTopic(
      'how',
      'How linked devices work',
      'Use the same wallet on two devices, such as a phone and a computer. Pay from either one. Both show every payment.',
      [
        const HelpBlock.p('**Both devices need the same wallet first**, set up with the same recovery phrase. Linking does not put the wallet on the other device. Two different wallets cannot be linked.'),
        HelpBlock.ol([
          'Open $place on both devices and choose **Link a device**.',
          'One device shows a QR code. Scan it with the other, or copy the invite and paste it there.',
          'Both show the same four pictures while they link. Nothing to tap.',
        ]),
        const HelpBlock.h('What changes', anchor: ''),
        const HelpBlock.ul([
          'A payment made on the linked device shows here as **Sent from** and the device’s name, with who was paid, the fee and the message.',
          'A payment the linked device received shows as **Received on** and the device’s name.',
          'While one device is making a payment, part of the balance cannot be spent on the other until the payment is done. See “Money set aside for the other device”.',
          'A device learns of the other’s payments while its app is open, not in the background.',
          'Without a link, the other device’s payments show as **Sent from another device** or **Received on another device**, with the amount only.',
        ]),
        const HelpBlock.p('Linking works for two devices: this one and one other. To link a different one, remove the linked device first. **Pause sync** stops the devices telling each other about new payments.'),
        const HelpBlock.h('For advanced users', anchor: ''),
        const HelpBlock.p('The recovery phrase opens the same wallet on any device. The chain gives each device the balance and every confirmed payment, so the money always adds up. What the chain does not show is what only the paying device knows: who was paid, the message, and a payment still under way. Linked devices tell each other that, in encrypted notices over the servers. The coins a device spends are held on the other until the chain shows them spent; the change is part of the same row.'),
        const HelpBlock.p('Both devices answer payments to the wallet’s address. The sender takes the first answer; the payment shows once, as received on the device the sender used.'),
        const HelpBlock.h('Security', anchor: HelpAnchor.security),
        const HelpBlock.ul([
          '**Own keys for each link.** They are made when the devices link and cannot be worked out from the recovery phrase alone.',
          '**Encrypted end to end.** Only the linked devices can read a notice. The servers carry it and cannot read it.',
          '**Removing the link cuts it off.** Removing it on either device ends it on both: no more notices pass.',
          '**The link does not protect the money.** A device that holds the recovery phrase can still spend. Linking protects the channel and what is shared.',
        ]),
        const HelpBlock.h('Limits', anchor: HelpAnchor.limits),
        const HelpBlock.ul([
          '**Only while the app is open.** Nothing syncs in the background. The app catches up when it starts, resumes, unlocks or refreshes.',
          '**The chain decides.** A notice is a heads-up. The chain is the source of truth, and a payment counts once the chain shows it.',
          '**A server down delays notices.** With two servers, every notice goes to both, and the second carries it.',
          '**A third device with this wallet cannot be linked.** It hears nothing of the link; its payments show as Sent from another device once the chain confirms them.',
        ]),
        const HelpBlock.p('Notices go through the first one or two servers of the Epicbox list, shown behind the info mark on the Linked devices page. While sync is paused, notices wait on the servers for up to 7 days.'),
      ],
      devices: true,
      id: HelpId.linkedDevices,
    ),
    HelpTopic(
      'safety',
      'Linked devices and a lost device',
      'Remove ends the link with the device. It does not protect the money: for that, move the money to a wallet with a new recovery phrase.',
      [
        HelpBlock.p('If the linked device is lost, sold or given away, open $place, choose it and choose **Remove**. The link ends on both devices: the removed device no longer learns of this wallet’s payments, and money held for its payments can be spent again. The device that did not remove it shows who did.'),
        const HelpBlock.p('**Removing a device does not protect the money.** The device still has the recovery phrase, and a device with the phrase can always pay from the wallet. If it may be in someone else’s hands, make a new wallet with a new recovery phrase and send everything to it.'),
        const HelpBlock.p('A device restored from the phrase is not linked: link it again.'),
      ],
      id: HelpId.lostDevice,
    ),
    HelpTopic(
      'trouble',
      'Money set aside for the other device',
      'The linked device is making a payment with this money. It can be spent here again when that payment ends; Release does it at once.',
      [
        const HelpBlock.p('When the linked device starts a payment, the money it uses is set aside on this device, so the two devices do not pay with the same money. It is left out of payments made here, **Max** and the fee estimates; Send says how much is set aside.'),
        const HelpBlock.ul([
          'It becomes the payment **Sent from** that device once the network confirms it.',
          'It can be spent again when that device cancels the payment, or the payment fails or expires.',
          'With no word from that device, it can be spent again by itself after 7 days at the latest, and at once when the device is removed.',
        ]),
        HelpBlock.p('**Release** beside the amount in $place makes it spendable at once, on this device only. If the other device still finishes its payment, a payment made here with the same money fails; nothing is lost, as only one of the two can go through.'),
      ],
      id: HelpId.heldCoins,
    ),
  ];
}

List<HelpTopic> _de() {
  // Linked devices is a page of Settings itself, on the phone as on the desktop.
  const place = '[[Einstellungen › Verknüpfte Geräte|Settings › Linked devices]]';
  return [
    HelpTopic(
      'how',
      'So funktionieren verknüpfte Geräte',
      'Nutzen Sie dieselbe Wallet auf zwei Geräten, etwa einem Smartphone und einem Computer. Bezahlen Sie mit jedem der beiden. Beide zeigen jede Zahlung.',
      [
        const HelpBlock.p('**Beide Geräte brauchen zuerst dieselbe Wallet**, eingerichtet mit derselben Wiederherstellungsphrase. Die Verknüpfung bringt die Wallet nicht auf das andere Gerät. Zwei verschiedene Wallets lassen sich nicht verknüpfen.'),
        HelpBlock.ol([
          'Öffnen Sie auf beiden Geräten $place und wählen Sie **Gerät verknüpfen**.',
          'Ein Gerät zeigt einen QR-Code. Scannen Sie ihn mit dem anderen, oder kopieren Sie die Einladung und fügen Sie sie dort ein.',
          'Beide zeigen beim Verknüpfen dieselben vier Bilder. Sie müssen nichts antippen.',
        ]),
        const HelpBlock.h('Was sich ändert', anchor: ''),
        const HelpBlock.ul([
          'Eine Zahlung, die auf dem verknüpften Gerät gemacht wurde, erscheint hier als **Gesendet von** mit dem Gerätenamen, dazu wer bezahlt wurde, die Gebühr und die Nachricht.',
          'Eine Zahlung, die das verknüpfte Gerät empfangen hat, erscheint als **Empfangen auf** mit dem Gerätenamen.',
          'Während ein Gerät eine Zahlung macht, kann ein Teil des Guthabens auf dem anderen erst nach Abschluss der Zahlung ausgegeben werden. Siehe „Für das andere Gerät beiseitegelegtes Geld“.',
          'Ein Gerät erfährt von den Zahlungen des anderen, während seine App geöffnet ist, nicht im Hintergrund.',
          'Ohne Verknüpfung erscheinen die Zahlungen des anderen Geräts als **Von einem anderen Gerät gesendet** oder **Auf einem anderen Gerät empfangen**, nur mit dem Betrag.',
        ]),
        const HelpBlock.p('Die Verknüpfung gilt für zwei Geräte: dieses und ein weiteres. Um ein anderes zu verknüpfen, entfernen Sie zuerst das verknüpfte Gerät. **Abgleich pausieren** hält die Meldungen der Geräte über neue Zahlungen an.'),
        const HelpBlock.h('Für Fortgeschrittene', anchor: ''),
        const HelpBlock.p('Die Wiederherstellungsphrase öffnet dieselbe Wallet auf jedem Gerät. Die Blockchain liefert jedem Gerät das Guthaben und jede bestätigte Zahlung, daher stimmt das Geld immer. Was die Blockchain nicht zeigt, weiß nur das Gerät, das bezahlt: wer bezahlt wurde, die Nachricht und eine noch laufende Zahlung. Verknüpfte Geräte teilen sich das in verschlüsselten Meldungen über die Server mit. Die Coins, die ein Gerät verwendet, bleiben auf dem anderen zurückgehalten, bis die Blockchain sie als ausgegeben zeigt; das Wechselgeld gehört zur selben Zeile.'),
        const HelpBlock.p('Beide Geräte beantworten Zahlungen an die Adresse der Wallet. Der Absender nimmt die erste Antwort; die Zahlung erscheint einmal, als auf dem Gerät empfangen, das der Absender genutzt hat.'),
        const HelpBlock.h('Sicherheit', anchor: HelpAnchor.security),
        const HelpBlock.ul([
          '**Eigene Schlüssel für jede Verknüpfung.** Sie entstehen beim Verknüpfen und lassen sich nicht allein aus der Wiederherstellungsphrase ableiten.',
          '**Ende-zu-Ende verschlüsselt.** Nur die verknüpften Geräte können eine Meldung lesen. Die Server tragen sie weiter und können sie nicht lesen.',
          '**Das Entfernen trennt das Gerät ab.** Wird die Verknüpfung auf einem der beiden Geräte entfernt, endet sie auf beiden: Es laufen keine Meldungen mehr.',
          '**Die Verknüpfung schützt das Geld nicht.** Ein Gerät mit der Wiederherstellungsphrase kann weiterhin ausgeben. Die Verknüpfung schützt den Kanal und das, was geteilt wird.',
        ]),
        const HelpBlock.h('Grenzen', anchor: HelpAnchor.limits),
        const HelpBlock.ul([
          '**Nur bei geöffneter App.** Im Hintergrund wird nichts abgeglichen. Die App holt beim Start, beim Fortsetzen, beim Entsperren und beim Aktualisieren nach.',
          '**Die Blockchain entscheidet.** Eine Meldung ist ein Hinweis. Die Blockchain ist die Quelle der Wahrheit, und eine Zahlung zählt, sobald sie dort steht.',
          '**Ein ausgefallener Server verzögert Meldungen.** Mit zwei Servern geht jede Meldung an beide, und der zweite trägt sie weiter.',
          '**Ein drittes Gerät mit dieser Wallet lässt sich nicht verknüpfen.** Es erfährt nichts von der Verknüpfung; seine Zahlungen erscheinen als Von einem anderen Gerät gesendet, sobald die Blockchain sie bestätigt.',
        ]),
        const HelpBlock.p('Meldungen laufen über die ersten ein oder zwei Server der Epicbox-Liste, angezeigt hinter dem Info-Zeichen auf der Seite „Verknüpfte Geräte“. Solange der Abgleich pausiert ist, warten Meldungen bis zu 7 Tage auf den Servern.'),
      ],
      devices: true,
      id: HelpId.linkedDevices,
    ),
    HelpTopic(
      'safety',
      'Verknüpfte Geräte und ein verlorenes Gerät',
      'Entfernen beendet die Verknüpfung mit dem Gerät. Das Geld schützt es nicht: Bringen Sie das Geld dafür in eine Wallet mit neuer Wiederherstellungsphrase.',
      [
        HelpBlock.p('Ist das verknüpfte Gerät verloren, verkauft oder weitergegeben, öffnen Sie $place, wählen Sie das Gerät und dann **Entfernen**. Die Verknüpfung endet auf beiden Geräten: Das entfernte Gerät erfährt nichts mehr von den Zahlungen dieser Wallet, und Geld, das für seine Zahlungen zurückgehalten war, lässt sich wieder ausgeben. Das Gerät, das sie nicht entfernt hat, zeigt, wer es war.'),
        const HelpBlock.p('**Das Entfernen schützt das Geld nicht.** Das Gerät hat weiterhin die Wiederherstellungsphrase, und ein Gerät mit der Phrase kann immer aus der Wallet bezahlen. Könnte es in fremden Händen sein, legen Sie eine neue Wallet mit neuer Wiederherstellungsphrase an und senden Sie alles dorthin.'),
        const HelpBlock.p('Ein aus der Phrase wiederhergestelltes Gerät ist nicht verknüpft: Verknüpfen Sie es erneut.'),
      ],
      id: HelpId.lostDevice,
    ),
    HelpTopic(
      'trouble',
      'Für das andere Gerät beiseitegelegtes Geld',
      'Das verknüpfte Gerät macht mit diesem Geld eine Zahlung. Es kann hier wieder ausgegeben werden, wenn die Zahlung endet; „Freigeben“ tut das sofort.',
      [
        const HelpBlock.p('Beginnt ein verknüpftes Gerät eine Zahlung, wird das Geld, das es dafür verwendet, auf diesem Gerät beiseitegelegt, damit die beiden Geräte nicht mit demselben Geld bezahlen. Es fehlt bei Zahlungen, die hier gemacht werden, bei **Max.** und in den Gebührenschätzungen; Senden nennt den beiseitegelegten Betrag.'),
        const HelpBlock.ul([
          'Es wird zur Zahlung **Gesendet von** diesem Gerät, sobald das Netzwerk sie bestätigt.',
          'Es kann wieder ausgegeben werden, wenn das Gerät die Zahlung storniert oder sie fehlschlägt oder abläuft.',
          'Ohne Nachricht von diesem Gerät kann es spätestens nach 7 Tagen von selbst wieder ausgegeben werden und sofort, wenn das Gerät entfernt wird.',
        ]),
        HelpBlock.p('**Freigeben** neben dem Betrag in $place macht ihn sofort ausgebbar, nur auf diesem Gerät. Schließt das andere Gerät seine Zahlung doch ab, schlägt eine hier mit demselben Geld getätigte Zahlung fehl; verloren geht nichts, denn nur eine der beiden kann durchgehen.'),
      ],
      id: HelpId.heldCoins,
    ),
  ];
}

List<HelpTopic> _pl() {
  // Linked devices is a page of Settings itself, on the phone as on the desktop.
  const place = '[[Ustawienia › Połączone urządzenia|Settings › Linked devices]]';
  return [
    HelpTopic(
      'how',
      'Jak działają połączone urządzenia',
      'Używaj tego samego portfela na dwóch urządzeniach, na przykład na telefonie i komputerze. Płać z dowolnego z nich. Oba pokazują każdą płatność.',
      [
        const HelpBlock.p('**Najpierw oba urządzenia potrzebują tego samego portfela**, skonfigurowanego z tą samą frazą odzyskiwania. Połączenie nie przenosi portfela na drugie urządzenie. Dwóch różnych portfeli nie można połączyć.'),
        HelpBlock.ol([
          'Na obu urządzeniach otwórz $place i wybierz **Połącz urządzenie**.',
          'Jedno urządzenie pokazuje kod QR. Zeskanuj go drugim albo skopiuj zaproszenie i wklej je tam.',
          'Oba pokazują te same cztery obrazki podczas łączenia. Nic nie trzeba wybierać.',
        ]),
        const HelpBlock.h('Co się zmienia', anchor: ''),
        const HelpBlock.ul([
          'Płatność wykonaną na połączonym urządzeniu widać tu jako **Wysłano z** z nazwą urządzenia, razem z tym, komu zapłacono, opłatą i wiadomością.',
          'Płatność odebraną na połączonym urządzeniu widać jako **Odebrano na** z nazwą urządzenia.',
          'Gdy jedno urządzenie wykonuje płatność, części salda nie da się wydać na drugim, dopóki płatność się nie zakończy. Zobacz „Pieniądze odłożone dla drugiego urządzenia”.',
          'Urządzenie dowiaduje się o płatnościach drugiego, gdy jego aplikacja jest otwarta, nie w tle.',
          'Bez połączenia płatności drugiego urządzenia widać jako **Wysłano z innego urządzenia** lub **Odebrano na innym urządzeniu**, tylko z kwotą.',
        ]),
        const HelpBlock.p('Połączenie działa dla dwóch urządzeń: tego i jednego innego. Aby połączyć inne, najpierw usuń połączone urządzenie. **Wstrzymaj synchronizację** sprawia, że urządzenia przestają informować się nawzajem o nowych płatnościach.'),
        const HelpBlock.h('Dla zaawansowanych', anchor: ''),
        const HelpBlock.p('Fraza odzyskiwania otwiera ten sam portfel na każdym urządzeniu. Łańcuch daje każdemu urządzeniu saldo i każdą potwierdzoną płatność, więc pieniądze zawsze się zgadzają. Łańcuch nie pokazuje tego, co wie tylko urządzenie płacące: komu zapłacono, wiadomości i płatności w toku. Połączone urządzenia przekazują to sobie w szyfrowanych komunikatach przez serwery. Monety, które wydaje urządzenie, są wstrzymane na drugim, dopóki łańcuch nie pokaże ich jako wydanych; reszta należy do tego samego wiersza.'),
        const HelpBlock.p('Oba urządzenia odpowiadają na płatności na adres portfela. Nadawca bierze pierwszą odpowiedź; płatność widać raz, jako odebraną na urządzeniu, którego użył nadawca.'),
        const HelpBlock.h('Bezpieczeństwo', anchor: HelpAnchor.security),
        const HelpBlock.ul([
          '**Własne klucze dla każdego połączenia.** Powstają przy łączeniu urządzeń i nie da się ich wyprowadzić z samej frazy odzyskiwania.',
          '**Szyfrowanie od końca do końca.** Komunikat odczytają tylko połączone urządzenia. Serwery go przenoszą i nie mogą go odczytać.',
          '**Usunięcie połączenia odcina urządzenie.** Usunięte na jednym urządzeniu, kończy się na obu: komunikaty już nie idą.',
          '**Połączenie nie chroni pieniędzy.** Urządzenie z frazą odzyskiwania nadal może wydawać. Połączenie chroni kanał i to, co jest udostępniane.',
        ]),
        const HelpBlock.h('Ograniczenia', anchor: HelpAnchor.limits),
        const HelpBlock.ul([
          '**Tylko gdy aplikacja jest otwarta.** W tle nic się nie synchronizuje. Aplikacja nadrabia przy uruchomieniu, wznowieniu, odblokowaniu i odświeżeniu.',
          '**Decyduje łańcuch.** Komunikat to zapowiedź. Źródłem prawdy jest łańcuch, a płatność liczy się, gdy łańcuch ją pokaże.',
          '**Niedostępny serwer opóźnia komunikaty.** Przy dwóch serwerach każdy komunikat idzie do obu, a drugi go przenosi.',
          '**Trzeciego urządzenia z tym portfelem nie można połączyć.** Nie słyszy połączenia; jego płatności widać jako Wysłano z innego urządzenia, gdy łańcuch je potwierdzi.',
        ]),
        const HelpBlock.p('Komunikaty idą przez pierwszy jeden lub dwa serwery z listy Epicbox, widoczne pod znakiem informacji na stronie Połączone urządzenia. Gdy synchronizacja jest wstrzymana, komunikaty czekają na serwerach do 7 dni.'),
      ],
      devices: true,
      id: HelpId.linkedDevices,
    ),
    HelpTopic(
      'safety',
      'Połączone urządzenia i zgubione urządzenie',
      'Usunięcie kończy połączenie z urządzeniem. Nie chroni pieniędzy: w tym celu przenieś pieniądze do portfela z nową frazą odzyskiwania.',
      [
        HelpBlock.p('Jeśli połączone urządzenie zostało zgubione, sprzedane lub oddane, otwórz $place, wybierz je i wybierz **Usuń**. Połączenie kończy się na obu urządzeniach: usunięte urządzenie nie dowiaduje się już o płatnościach tego portfela, a pieniądze wstrzymane na jego płatności można znów wydać. Urządzenie, które go nie usunęło, pokazuje, kto to zrobił.'),
        const HelpBlock.p('**Usunięcie urządzenia nie chroni pieniędzy.** Urządzenie nadal ma frazę odzyskiwania, a urządzenie z frazą zawsze może płacić z portfela. Jeśli może być w cudzych rękach, utwórz nowy portfel z nową frazą odzyskiwania i wyślij do niego wszystko.'),
        const HelpBlock.p('Urządzenie odtworzone z frazy nie jest połączone: połącz je ponownie.'),
      ],
      id: HelpId.lostDevice,
    ),
    HelpTopic(
      'trouble',
      'Pieniądze odłożone dla drugiego urządzenia',
      'Połączone urządzenie wykonuje płatność tymi pieniędzmi. Można je znów wydać tutaj, gdy ta płatność się kończy; Zwolnij robi to od razu.',
      [
        const HelpBlock.p('Gdy połączone urządzenie zaczyna płatność, pieniądze, których używa, są odłożone na tym urządzeniu, żeby oba urządzenia nie płaciły tymi samymi pieniędzmi. Nie biorą udziału w płatnościach wykonywanych tutaj, w **Maks.** ani w szacowaniu opłat; Wyślij podaje, ile jest odłożone.'),
        const HelpBlock.ul([
          'Stają się płatnością **Wysłano z** tego urządzenia, gdy sieć ją potwierdzi.',
          'Można je znów wydać, gdy to urządzenie anuluje płatność albo gdy ona się nie powiedzie lub wygaśnie.',
          'Bez wiadomości od tego urządzenia można je znów wydać samoczynnie najpóźniej po 7 dniach, a od razu po usunięciu urządzenia.',
        ]),
        HelpBlock.p('**Zwolnij** przy kwocie w $place pozwala od razu ją wydać, tylko na tym urządzeniu. Jeśli drugie urządzenie jednak dokończy płatność, płatność wykonana tutaj tymi samymi pieniędzmi się nie powiedzie; nic nie przepada, bo przejść może tylko jedna z dwóch.'),
      ],
      id: HelpId.heldCoins,
    ),
  ];
}

List<HelpTopic> _ru() {
  // Linked devices is a page of Settings itself, on the phone as on the desktop.
  const place = '[[Настройки › Связанные устройства|Settings › Linked devices]]';
  return [
    HelpTopic(
      'how',
      'Как работают связанные устройства',
      'Пользуйтесь одним и тем же кошельком на двух устройствах, например на телефоне и компьютере. Платите с любого. Оба показывают все платежи.',
      [
        const HelpBlock.p('**Сначала на обоих устройствах нужен один и тот же кошелёк**, настроенный по той же фразе восстановления. Связь не переносит кошелёк на другое устройство. Два разных кошелька связать нельзя.'),
        HelpBlock.ol([
          'На обоих устройствах откройте $place и выберите **Связать устройство**.',
          'Одно устройство показывает QR-код. Отсканируйте его другим или скопируйте приглашение и вставьте его там.',
          'Оба показывают одни и те же четыре картинки, пока связываются. Нажимать ничего не нужно.',
        ]),
        const HelpBlock.h('Что меняется', anchor: ''),
        const HelpBlock.ul([
          'Платёж, сделанный на связанном устройстве, виден здесь как **Отправлено с устройства** с его именем, вместе с получателем, комиссией и сообщением.',
          'Платёж, полученный на связанном устройстве, виден как **Получено на устройстве** с его именем.',
          'Пока одно устройство делает платёж, часть баланса нельзя потратить на другом, пока платёж не завершится. См. «Деньги, отложенные для другого устройства».',
          'Устройство узнаёт о платежах другого, пока его приложение открыто, а не в фоне.',
          'Без связи платежи другого устройства видны как **Отправлено с другого устройства** или **Получено на другом устройстве**, только с суммой.',
        ]),
        const HelpBlock.p('Связь работает для двух устройств: этого и ещё одного. Чтобы связать другое, сначала удалите связанное устройство. **Пауза синхронизации** останавливает сообщения устройств друг другу о новых платежах.'),
        const HelpBlock.h('Для опытных пользователей', anchor: ''),
        const HelpBlock.p('Фраза восстановления открывает один и тот же кошелёк на любом устройстве. Блокчейн даёт каждому устройству баланс и все подтверждённые платежи, поэтому деньги всегда сходятся. Блокчейн не показывает то, что знает только платящее устройство: кому заплачено, сообщение и платёж, который ещё идёт. Связанные устройства сообщают это друг другу в зашифрованных сообщениях через серверы. Монеты, которые тратит устройство, удерживаются на другом, пока блокчейн не покажет их потраченными; сдача входит в ту же строку.'),
        const HelpBlock.p('Оба устройства отвечают на платежи на адрес кошелька. Отправитель берёт первый ответ; платёж виден один раз, как полученный на устройстве, которое выбрал отправитель.'),
        const HelpBlock.h('Безопасность', anchor: HelpAnchor.security),
        const HelpBlock.ul([
          '**Свои ключи для каждой связи.** Они создаются при связывании устройств, и из одной фразы восстановления их не вывести.',
          '**Сквозное шифрование.** Прочитать сообщение могут только связанные устройства. Серверы передают его и не могут прочитать.',
          '**Удаление связи отключает устройство.** Если удалить её на одном устройстве, она заканчивается на обоих: сообщения больше не идут.',
          '**Связь не защищает деньги.** Устройство с фразой восстановления по-прежнему может тратить. Связь защищает канал и то, чем делятся устройства.',
        ]),
        const HelpBlock.h('Ограничения', anchor: HelpAnchor.limits),
        const HelpBlock.ul([
          '**Только пока приложение открыто.** В фоне ничего не синхронизируется. Приложение догоняет при запуске, возобновлении, разблокировке и обновлении.',
          '**Решает блокчейн.** Сообщение лишь предупреждает. Источник истины — блокчейн, и платёж засчитывается, когда он там виден.',
          '**Недоступный сервер задерживает сообщения.** При двух серверах каждое сообщение идёт на оба, и второй его доносит.',
          '**Третье устройство с этим кошельком связать нельзя.** Оно ничего не знает о связи; его платежи видны как Отправлено с другого устройства, когда их подтвердит блокчейн.',
        ]),
        const HelpBlock.p('Сообщения идут через первые один или два сервера списка Epicbox; они показаны под значком информации на странице «Связанные устройства». Пока синхронизация приостановлена, сообщения ждут на серверах до 7 дней.'),
      ],
      devices: true,
      id: HelpId.linkedDevices,
    ),
    HelpTopic(
      'safety',
      'Связанные устройства и потерянное устройство',
      'Удаление прекращает связь с устройством. Деньги оно не защищает: для этого переведите деньги в кошелёк с новой фразой восстановления.',
      [
        HelpBlock.p('Если связанное устройство потеряно, продано или отдано, откройте $place, выберите его и выберите **Удалить**. Связь заканчивается на обоих устройствах: удалённое устройство больше не узнаёт о платежах этого кошелька, а деньги, удержанные под его платежи, снова можно тратить. Устройство, которое его не удаляло, показывает, кто это сделал.'),
        const HelpBlock.p('**Удаление устройства не защищает деньги.** На устройстве остаётся фраза восстановления, а устройство с фразой всегда может платить из кошелька. Если оно может быть в чужих руках, создайте новый кошелёк с новой фразой восстановления и отправьте на него всё.'),
        const HelpBlock.p('Устройство, восстановленное по фразе, не связано: свяжите его снова.'),
      ],
      id: HelpId.lostDevice,
    ),
    HelpTopic(
      'trouble',
      'Деньги, отложенные для другого устройства',
      'Связанное устройство делает платёж этими деньгами. Их снова можно тратить здесь, когда платёж закончится; «Освободить» делает это сразу.',
      [
        const HelpBlock.p('Когда связанное устройство начинает платёж, используемые им деньги откладываются на этом устройстве, чтобы два устройства не платили одними и теми же деньгами. Они не участвуют в платежах, сделанных здесь, в **Макс.** и в оценке комиссии; «Отправить» сообщает, сколько отложено.'),
        const HelpBlock.ul([
          'Когда сеть подтвердит платёж, он становится платежом **Отправлено с устройства** с именем этого устройства.',
          'Их снова можно тратить, когда это устройство отменяет платёж либо когда платёж не проходит или истекает.',
          'Без вестей от этого устройства их снова можно тратить само собой не позже чем через 7 дней, а сразу — при удалении устройства.',
        ]),
        HelpBlock.p('**Освободить** рядом с суммой в $place сразу делает её доступной, только на этом устройстве. Если другое устройство всё же завершит платёж, платёж, сделанный здесь теми же деньгами, не пройдёт; ничего не теряется, так как пройти может только один из двух.'),
      ],
      id: HelpId.heldCoins,
    ),
  ];
}

List<HelpTopic> _zh() {
  // Linked devices is a page of Settings itself, on the phone as on the desktop.
  const place = '[[设置 › 关联设备|Settings › Linked devices]]';
  return [
    HelpTopic(
      'how',
      '关联设备的工作方式',
      '在两台设备上使用同一个钱包，例如一部手机和一台电脑。用任一台付款。两台都显示每一笔付款。',
      [
        const HelpBlock.p('**两台设备首先需要同一个钱包**，用同一个助记词设置。关联不会把钱包放到另一台设备上。两个不同的钱包无法关联。'),
        HelpBlock.ol([
          '在两台设备上打开 $place，选择 **关联设备**。',
          '一台设备显示二维码。用另一台扫描，或复制邀请并粘贴到那台设备上。',
          '关联过程中两台设备显示相同的四张图片。无需点按。',
        ]),
        const HelpBlock.h('关联后的变化', anchor: ''),
        const HelpBlock.ul([
          '在关联设备上发出的付款，在这里显示为 **从某设备发送**（带设备名称），并显示付给了谁、手续费和留言。',
          '关联设备收到的付款显示为 **在某设备上收到**（带设备名称）。',
          '一台设备正在付款时，另一台上有一部分余额要等这笔付款完成后才能花费。见“为另一台设备预留的钱”。',
          '设备在应用打开时得知另一台的付款，不在后台进行。',
          '未关联时，另一台设备的付款显示为 **从另一台设备发送** 或 **在另一台设备上收到**，且只有金额。',
        ]),
        const HelpBlock.p('关联适用于两台设备：本设备和另一台设备。要关联别的设备，请先移除已关联的设备。**暂停同步** 会让两台设备不再互相告知新的付款。'),
        const HelpBlock.h('面向高级用户', anchor: ''),
        const HelpBlock.p('助记词可以在任何设备上打开同一个钱包。区块链为每台设备提供余额和每笔已确认的付款，所以资金总是对得上。区块链不会显示只有付款设备才知道的内容：付给了谁、留言，以及仍在进行中的付款。关联设备会经服务器以加密消息互相告知这些内容。一台设备花费的币会在另一台上被保留，直到区块链显示它们已花费；找零也算在同一行里。'),
        const HelpBlock.p('两台设备都会回应发往钱包地址的付款。发送方采用最先到达的回应；付款只显示一次，显示为在发送方所用的设备上收到。'),
        const HelpBlock.h('安全', anchor: HelpAnchor.security),
        const HelpBlock.ul([
          '**每个关联有自己的密钥。** 密钥在设备关联时生成，无法仅凭助记词推算出来。',
          '**端到端加密。** 只有关联的设备能读取消息。服务器只负责传递，无法读取。',
          '**移除关联即切断该设备。** 在任一台设备上移除，关联在两台设备上都会结束：不再传递消息。',
          '**关联不能保护资金。** 持有助记词的设备仍然可以花费。关联保护的是通道和共享的内容。',
        ]),
        const HelpBlock.h('限制', anchor: HelpAnchor.limits),
        const HelpBlock.ul([
          '**仅在应用打开时。** 后台不会同步。应用会在启动、恢复、解锁或刷新时同步。',
          '**由区块链决定。** 消息只是提前告知。区块链是最终依据，付款以区块链显示为准。',
          '**服务器故障会延迟消息。** 使用两个服务器时，每条消息都发到两个，第二个会继续传递。',
          '**无法关联装有此钱包的第三台设备。** 它收不到关联消息；它的付款在区块链确认后显示为从另一台设备发送。',
        ]),
        const HelpBlock.p('消息经过 Epicbox 列表中排在最前的一到两个服务器，这些服务器显示在关联设备页面的信息标记后面。暂停同步期间，消息最多在服务器上等待 7 天。'),
      ],
      devices: true,
      id: HelpId.linkedDevices,
    ),
    HelpTopic(
      'safety',
      '关联设备与丢失的设备',
      '移除会结束与该设备的关联。它不能保护资金：要保护资金，请把资金转到使用新助记词的钱包。',
      [
        HelpBlock.p('如果关联设备丢失、出售或送人，打开 $place，选择该设备并选择 **移除**。关联在两台设备上都会结束：被移除的设备不再得知这个钱包的付款，为它的付款保留的资金也可以重新花费。没有执行移除的那台设备会显示是谁移除的。'),
        const HelpBlock.p('**移除设备不能保护资金。** 该设备仍持有助记词，而持有助记词的设备始终可以用这个钱包付款。如果它可能落入他人之手，请用新的助记词创建新钱包，并把全部资金发送过去。'),
        const HelpBlock.p('从助记词恢复的设备不会自动关联：请重新关联。'),
      ],
      id: HelpId.lostDevice,
    ),
    HelpTopic(
      'trouble',
      '为另一台设备预留的钱',
      '关联设备正在用这笔钱付款。付款结束后，这笔钱可在本设备再次使用；“释放”会立即做到。',
      [
        const HelpBlock.p('关联设备开始付款时，它用的钱会在本设备上预留，这样两台设备不会用同一笔钱付款。付款、**最大** 和手续费估算都不会使用它；发送页会说明预留了多少。'),
        const HelpBlock.ul([
          '网络确认后，它成为 **从该设备发送** 的付款。',
          '该设备取消付款，或付款失败、过期时，它可再次使用。',
          '若该设备没有消息，最迟 7 天后可自动再次使用，该设备被移除时则立即可用。',
        ]),
        HelpBlock.p('在 $place 中这笔金额旁边选择 **释放**，可立即使用它，仅限本设备。如果另一台设备仍完成了付款，在此用同一笔钱进行的付款会失败；不会损失任何东西，两笔中只有一笔能成功。'),
      ],
      id: HelpId.heldCoins,
    ),
  ];
}

List<HelpTopic> _th() {
  // Linked devices is a page of Settings itself, on the phone as on the desktop.
  const place = '[[การตั้งค่า › อุปกรณ์ที่เชื่อมโยง|Settings › Linked devices]]';
  return [
    HelpTopic(
      'how',
      'อุปกรณ์ที่เชื่อมโยงทำงานอย่างไร',
      'ใช้กระเป๋าเงินเดียวกันบนสองอุปกรณ์ เช่น โทรศัพท์และคอมพิวเตอร์ จ่ายจากเครื่องไหนก็ได้ ทั้งสองเครื่องแสดงทุกการชำระเงิน',
      [
        const HelpBlock.p('**ทั้งสองอุปกรณ์ต้องมีกระเป๋าเงินเดียวกันก่อน** โดยตั้งค่าด้วยวลีกู้คืนเดียวกัน การเชื่อมโยงไม่ได้นำกระเป๋าเงินไปไว้บนอีกอุปกรณ์ ไม่สามารถเชื่อมโยงกระเป๋าเงินสองใบที่ต่างกันได้'),
        HelpBlock.ol([
          'เปิด $place บนทั้งสองอุปกรณ์ แล้วเลือก **เชื่อมโยงอุปกรณ์**',
          'เครื่องหนึ่งแสดงโค้ด QR สแกนด้วยอีกเครื่อง หรือคัดลอกคำเชิญแล้ววางที่อีกเครื่อง',
          'ระหว่างเชื่อมโยง ทั้งสองเครื่องแสดงภาพสี่ภาพเดียวกัน ไม่ต้องแตะอะไร',
        ]),
        const HelpBlock.h('สิ่งที่เปลี่ยนไป', anchor: ''),
        const HelpBlock.ul([
          'การชำระเงินที่ทำบนอุปกรณ์ที่เชื่อมโยงจะแสดงที่นี่ว่า **ส่งจาก** ตามด้วยชื่ออุปกรณ์ พร้อมผู้รับเงิน ค่าธรรมเนียม และข้อความ',
          'การชำระเงินที่อุปกรณ์ที่เชื่อมโยงได้รับจะแสดงว่า **รับบน** ตามด้วยชื่ออุปกรณ์',
          'ระหว่างที่เครื่องหนึ่งกำลังชำระเงิน ยอดเงินบางส่วนบนอีกเครื่องจะใช้ไม่ได้จนกว่าการชำระเงินนั้นจะเสร็จ ดู “เงินที่พักไว้ให้อุปกรณ์อีกเครื่อง”',
          'อุปกรณ์จะรู้เรื่องการชำระเงินของอีกเครื่องขณะที่แอปของตนเปิดอยู่ ไม่ใช่ในพื้นหลัง',
          'หากไม่ได้เชื่อมโยง การชำระเงินของอีกเครื่องจะแสดงว่า **ส่งจากอุปกรณ์อื่น** หรือ **รับบนอุปกรณ์อื่น** พร้อมจำนวนอย่างเดียว',
        ]),
        const HelpBlock.p('การเชื่อมโยงใช้ได้กับสองอุปกรณ์: เครื่องนี้และอีกหนึ่งเครื่อง หากต้องการเชื่อมโยงเครื่องอื่น ให้นำอุปกรณ์ที่เชื่อมโยงอยู่ออกก่อน **หยุดซิงค์ชั่วคราว** จะทำให้อุปกรณ์หยุดแจ้งกันเรื่องการชำระเงินใหม่'),
        const HelpBlock.h('สำหรับผู้ใช้ขั้นสูง', anchor: ''),
        const HelpBlock.p('วลีกู้คืนเปิดกระเป๋าเงินเดียวกันได้บนทุกอุปกรณ์ บล็อกเชนให้ยอดคงเหลือและทุกการชำระเงินที่ยืนยันแล้วแก่แต่ละอุปกรณ์ ยอดจึงตรงกันเสมอ สิ่งที่บล็อกเชนไม่แสดงคือสิ่งที่รู้เฉพาะอุปกรณ์ที่จ่าย: จ่ายให้ใคร ข้อความ และการชำระเงินที่ยังไม่เสร็จ อุปกรณ์ที่เชื่อมโยงจะแจ้งเรื่องเหล่านี้ให้กันด้วยข้อความเข้ารหัสผ่านเซิร์ฟเวอร์ เหรียญที่อุปกรณ์หนึ่งใช้จะถูกพักไว้บนอีกเครื่องจนกว่าบล็อกเชนจะแสดงว่าใช้ไปแล้ว เงินทอนรวมอยู่ในแถวเดียวกัน'),
        const HelpBlock.p('ทั้งสองอุปกรณ์ตอบการชำระเงินที่ส่งมายังที่อยู่ของกระเป๋าเงิน ผู้ส่งรับคำตอบแรก การชำระเงินจะแสดงครั้งเดียว ว่ารับบนเครื่องที่ผู้ส่งใช้'),
        const HelpBlock.h('ความปลอดภัย', anchor: HelpAnchor.security),
        const HelpBlock.ul([
          '**คีย์ของตัวเองสำหรับแต่ละการเชื่อมโยง** สร้างขึ้นเมื่อเชื่อมโยงอุปกรณ์ และคำนวณจากวลีกู้คืนอย่างเดียวไม่ได้',
          '**เข้ารหัสจากต้นทางถึงปลายทาง** มีเพียงอุปกรณ์ที่เชื่อมโยงเท่านั้นที่อ่านข้อความได้ เซิร์ฟเวอร์เป็นผู้ส่งต่อและอ่านไม่ได้',
          '**การนำการเชื่อมโยงออกจะตัดอุปกรณ์นั้นออกไป** หากนำออกบนเครื่องใดเครื่องหนึ่ง การเชื่อมโยงจะสิ้นสุดบนทั้งสองเครื่อง และไม่มีข้อความส่งถึงกันอีก',
          '**การเชื่อมโยงไม่ได้ปกป้องเงิน** อุปกรณ์ที่มีวลีกู้คืนยังใช้จ่ายได้ การเชื่อมโยงปกป้องช่องทางและสิ่งที่แชร์กัน',
        ]),
        const HelpBlock.h('ข้อจำกัด', anchor: HelpAnchor.limits),
        const HelpBlock.ul([
          '**เฉพาะเมื่อแอปเปิดอยู่** ไม่มีการซิงค์ในพื้นหลัง แอปจะตามให้ทันเมื่อเริ่ม กลับมาใช้ ปลดล็อก หรือรีเฟรช',
          '**บล็อกเชนเป็นผู้ตัดสิน** ข้อความเป็นเพียงการบอกล่วงหน้า บล็อกเชนคือแหล่งความจริง และการชำระเงินจะนับเมื่อบล็อกเชนแสดง',
          '**เซิร์ฟเวอร์ล่มทำให้ข้อความช้า** เมื่อใช้สองเซิร์ฟเวอร์ ทุกข้อความส่งไปทั้งสอง และเครื่องที่สองจะส่งต่อให้',
          '**เชื่อมโยงอุปกรณ์เครื่องที่สามที่มีกระเป๋าเงินนี้ไม่ได้** อุปกรณ์นั้นไม่รู้เรื่องการเชื่อมโยง การชำระเงินของอุปกรณ์นั้นจะแสดงว่า ส่งจากอุปกรณ์อื่น เมื่อบล็อกเชนยืนยันแล้ว',
        ]),
        const HelpBlock.p('ข้อความส่งผ่านเซิร์ฟเวอร์หนึ่งหรือสองเครื่องแรกของรายการ Epicbox ซึ่งแสดงอยู่หลังเครื่องหมายข้อมูลในหน้าอุปกรณ์ที่เชื่อมโยง ระหว่างที่หยุดซิงค์ ข้อความจะรออยู่บนเซิร์ฟเวอร์ได้นานสูงสุด 7 วัน'),
      ],
      devices: true,
      id: HelpId.linkedDevices,
    ),
    HelpTopic(
      'safety',
      'อุปกรณ์ที่เชื่อมโยงกับอุปกรณ์ที่หาย',
      'นำออกจะสิ้นสุดการเชื่อมโยงกับอุปกรณ์นั้น แต่ไม่ได้ปกป้องเงิน หากต้องการปกป้องเงิน ให้ย้ายเงินไปยังกระเป๋าเงินที่มีวลีกู้คืนใหม่',
      [
        HelpBlock.p('หากอุปกรณ์ที่เชื่อมโยงหาย ถูกขาย หรือยกให้คนอื่น เปิด $place เลือกอุปกรณ์นั้นแล้วเลือก **นำออก** การเชื่อมโยงจะสิ้นสุดบนทั้งสองเครื่อง อุปกรณ์ที่ถูกนำออกจะไม่รู้เรื่องการชำระเงินของกระเป๋าเงินนี้อีก และเงินที่พักไว้สำหรับการชำระเงินของอุปกรณ์นั้นจะใช้ได้อีกครั้ง เครื่องที่ไม่ได้นำออกจะแสดงว่าใครเป็นผู้นำออก'),
        const HelpBlock.p('**การนำอุปกรณ์ออกไม่ได้ปกป้องเงิน** อุปกรณ์นั้นยังมีวลีกู้คืน และอุปกรณ์ที่มีวลีกู้คืนจ่ายเงินจากกระเป๋าเงินนี้ได้เสมอ ถ้าอาจอยู่ในมือคนอื่น ให้สร้างกระเป๋าเงินใหม่ด้วยวลีกู้คืนใหม่ แล้วส่งเงินทั้งหมดไปที่นั่น'),
        const HelpBlock.p('อุปกรณ์ที่กู้คืนจากวลีจะไม่ได้เชื่อมโยง ให้เชื่อมโยงอีกครั้ง'),
      ],
      id: HelpId.lostDevice,
    ),
    HelpTopic(
      'trouble',
      'เงินที่พักไว้ให้อุปกรณ์อีกเครื่อง',
      'อุปกรณ์ที่เชื่อมโยงกำลังชำระเงินด้วยเงินนี้ เมื่อการชำระเงินนั้นจบ เงินจะใช้ที่นี่ได้อีกครั้ง การกด ปล่อย ทำได้ทันที',
      [
        const HelpBlock.p('เมื่ออุปกรณ์ที่เชื่อมโยงเริ่มการชำระเงิน เงินที่อุปกรณ์นั้นใช้จะถูกพักไว้บนอุปกรณ์นี้ เพื่อไม่ให้สองเครื่องจ่ายด้วยเงินก้อนเดียวกัน เงินนี้จะไม่ถูกใช้ในการชำระเงินที่ทำที่นี่ ใน **สูงสุด** และการประมาณค่าธรรมเนียม หน้าส่งจะบอกว่าพักไว้เท่าไร'),
        const HelpBlock.ul([
          'เงินจะกลายเป็นการชำระเงิน **ส่งจาก** อุปกรณ์นั้น เมื่อเครือข่ายยืนยันแล้ว',
          'เงินจะใช้ได้อีกครั้งเมื่ออุปกรณ์นั้นยกเลิกการชำระเงิน หรือการชำระเงินไม่สำเร็จหรือหมดเวลา',
          'หากไม่มีข่าวจากอุปกรณ์นั้น เงินจะใช้ได้อีกครั้งเองอย่างช้า 7 วัน และทันทีเมื่อนำอุปกรณ์ออก',
        ]),
        HelpBlock.p('**ปล่อย** ข้างจำนวนเงินใน $place ทำให้ใช้ได้ทันที เฉพาะบนอุปกรณ์นี้ ถ้าอุปกรณ์อีกเครื่องยังทำการชำระเงินเสร็จ การชำระเงินที่ทำที่นี่ด้วยเงินก้อนเดียวกันจะไม่สำเร็จ ไม่มีอะไรสูญหาย เพราะผ่านได้เพียงหนึ่งในสองรายการ'),
      ],
      id: HelpId.heldCoins,
    ),
  ];
}
