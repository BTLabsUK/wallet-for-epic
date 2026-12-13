// SPDX-License-Identifier: Apache-2.0
/// German help: the topics and sections of help_content.dart in German, by the same ids. A topic or
/// section missing here shows in English.
library;

import 'help_content.dart';
import 'help_devices.dart';
import '../models.dart' show defaultMinimumConfirmations, maxMinimumConfirmations, minMinimumConfirmations;
import '../settings_file/host_settings.dart' show appConfig, hostSettings;

const List<HelpSection> helpSectionsDe = [
  (id: 'start', title: 'Erste Schritte', lede: 'Empfangen, senden und per Datei bezahlen.', art: 'help-start'),
  (id: 'how', title: 'So funktioniert Epic Cash', lede: 'Beide Wallets wirken mit. Bestätigungen, Privatsphäre, Wechselgeld und Gebühren.', art: 'help-how'),
  (id: 'safety', title: 'Die Wallet schützen', lede: 'Die Wiederherstellungsphrase ist Sicherung und Schlüssel zugleich.', art: 'help-safety'),
  (id: 'network', title: 'Nodes und Epicbox', lede: 'Womit sich die Wallet verbindet, und Tor.', art: 'help-network'),
  (id: 'trouble', title: 'Wenn etwas nicht klappt', lede: 'Die üblichen Ursachen und was zu tun ist.', art: 'help-trouble'),
  (id: 'maintenance', title: 'Wartung', lede: 'Alte Wallet-Ordner auf der Festplatte und die Einstellungsdatei.', art: 'help-maintenance'),
];

List<HelpTopic> helpTopicsDe(int confirmations, {required HelpPlatform platform, bool tor = true}) {
  final phone = platform == HelpPlatform.phone;
  // The words that differ between a computer and a phone.
  final device = phone ? 'diesem Gerät' : 'diesem Computer';
  final secret = phone ? 'die PIN oder Passphrase' : 'das Wallet-Passwort';
  final nodePlace = phone ? '[[Einstellungen › Netzwerk & Datenschutz › Node|Settings › Network & privacy › Node]]' : '[[Einstellungen › Node|Settings › Node]]';
  final epicboxPlace = phone ? '[[Einstellungen › Netzwerk & Datenschutz › Alte Epicbox|Settings › Network & privacy › Legacy Epicbox]]' : '[[Einstellungen › Transaktionen › Alte Epicbox-Adresse|Settings › Transactions › Legacy Epicbox address]]';
  final torPlace = phone ? '[[Einstellungen › Netzwerk & Datenschutz › Nur Tor|Settings › Network & privacy › Tor only]]' : '[[Einstellungen › Netzwerk & Datenschutz › Nur Tor|Settings › Network & privacy › Tor only]]';
  final netPlace = '[[Einstellungen › Netzwerk & Datenschutz|Settings › Network & privacy]]';
  final cancelPlace = '[[Aktivität|Activity]] (die Zahlung öffnen, dann **Zahlung stornieren**)';
  final historyBackupPlace = phone
      ? '[[Einstellungen › Diese Wallet › Wallet-Daten exportieren|Settings › This wallet › Export wallet data]]'
      : '[[Einstellungen › Wallet › Wallet-Daten exportieren|Settings › Wallet › Export wallet data]]';
  final restorePlace = phone
      ? '**Mit Phrase wiederherstellen** (auf dem ersten Bildschirm oder unter [[Einstellungen › Diese Wallet|Settings › This wallet]])'
      : '**Mit Phrase wiederherstellen** (auf dem ersten Bildschirm, unter Entsperren › Wallet hinzufügen oder unter [[Einstellungen › Wallets|Settings › Wallets]])';
  final recheckPlace = phone ? '[[Einstellungen › Diese Wallet › Guthaben neu prüfen|Settings › This wallet › Recheck balance]]' : '[[Einstellungen › Wallet › Guthaben neu prüfen|Settings › Wallet › Recheck balance]]';
  final payPlace = '[[Einstellungen › Transaktionen|Settings › Transactions]]';
  final sendPlace = phone ? '[[Einstellungen › Zahlungen|Settings › Payments]]' : '[[Einstellungen › Transaktionen › Senden|Settings › Transactions › Sending]]';
  final filesPlace = '[[Einstellungen › Dateien & Protokolle|Settings › Files & logs]]';
  final phrasePlace = phone ? '[[Einstellungen › Sicherheit › Wiederherstellungsphrase sichern|Settings › Security › Back up recovery phrase]]' : '[[Einstellungen › Sicherheit › Wiederherstellungsphrase|Settings › Security › Recovery phrase]]';
  return <HelpTopic>[
    if (!phone)
      HelpTopic(
        'start',
        'Start',
        'Das Guthaben, die Schaltflächen zum Senden, Empfangen und Scannen, die laufenden Zahlungen und die letzten Aktivitäten.',
        [
          const HelpBlock.ul([
            '**Guthaben**: was diese Wallet hält. Darunter, was jetzt verfügbar ist, und die Teile, die noch unterwegs sind: in Bestätigung, wartend auf den Absender, gesperrt in einer ausgehenden Zahlung. **Beträge verbergen** in der Titelleiste verbirgt jeden Betrag.',
            '**Senden**, **Empfangen** und **Scannen**: die drei Wege, anzufangen. Scannen liest einen Code mit der Kamera oder nimmt einen eingefügten an.',
            '**Name, Betrag, Adresse oder Zahlungscode eingeben**: das Feld unter dem Guthaben. Der Name eines Kontakts, eine Adresse oder ein eingefügter Code öffnet Senden mit diesen Angaben. Strg K springt dorthin.',
            '**Unterwegs**: die laufenden Zahlungen, jede mit ihren Schritten, vom Start bis zum Abschluss.',
            '**Letzte Aktivität**: die neuesten Zahlungen; **Alle anzeigen** öffnet den Tab Aktivität.',
          ]),
          const HelpBlock.p('Aktualisieren neben dem Guthaben fragt den Node erneut. Das Guthaben braucht einen synchronisierten Node; solange er synchronisiert, wartet das Senden.'),
        ],
        id: HelpId.home,
      ),
    HelpTopic(
      'start',
      'EPIC empfangen',
      'Öffnen Sie Empfangen, kopieren Sie die epic1-Adresse und geben Sie sie dem Absender. Die Zahlung kommt von selbst an.',
      [
        const HelpBlock.p('Die epic1-Adresse ist der Code, den Empfangen zuerst zeigt; sie beginnt mit **epic1**. Sie kann gefahrlos weitergegeben werden: Andere brauchen sie zum Bezahlen, und niemand kann damit etwas wegnehmen.'),
        const HelpBlock.ol(['Öffnen Sie [[Empfangen|Receive]].', 'Kopieren Sie die epic1-Adresse und senden Sie sie dem Zahler, oder lassen Sie den Zahler ihren QR-Code scannen.', 'Die Zahlung erscheint von selbst unter Aktivität.']),
        if (phone)
          const HelpBlock.p('Empfangen funktioniert, solange die App geöffnet und der Node synchronisiert ist. Eine Zahlung, die bei geschlossener App gesendet wird, wartet in einem Postfach, einem Server wie ein Postschließfach, und kommt beim nächsten Entsperren an.')
        else
          const HelpBlock.p('Der Empfang startet nach dem Entsperren von selbst, sobald der Node synchronisiert ist. Ist die Wallet beim Bezahlen geschlossen, hält ein Postfach-Server die Zahlung bereit, und die Wallet holt sie beim nächsten Entsperren ab.'),
        HelpBlock.p('Die **Alte Epicbox-Adresse** ist für Zahler, deren Wallet nicht an eine epic1-Adresse zahlen kann. Sie ist ein langer Code, der auf **@** und den Namen des Epicbox-Servers endet, zum Beispiel **…@${hostSettings.epicboxUse}**. ${phone ? 'Empfangen zeigt sie in der Zeile unter der epic1-Adresse' : 'Empfangen zeigt sie unter **Weitere Empfangswege**'}, solange ihr Schalter an ist (siehe „Zahlungsmethoden und Zahlungsvorgaben“). Ist epic1 aus, zeigt Empfangen stattdessen die Epicbox-Adresse. Wählen Sie beim Wiederherstellen einer Wallet den Server, auf den die alte Adresse endet, um diese Adresse zu behalten.'),
        HelpBlock.p('Eine neue Zahlung zeigt **Wartet auf Absender**, bis die Wallet des Absenders sie abschließt, dann **Wird bestätigt**. Ab der $confirmations. Bestätigung ist sie verfügbar.'),
        if (!phone) ...[
          HelpBlock.p('**Weitere Empfangswege**, neben der Adresse, enthält Link. Mit Link zahlt die Wallet des Absenders direkt an diese Wallet, ohne Server dazwischen, aber nur, solange diese Wallet geöffnet ist. **Einstellungen** dort öffnet $payPlace.'),
          HelpBlock.ul([
            '**Link · HTTP**${tor ? ' erscheint, solange Tor aus ist' : ''}. Ist es aus, ist es eine Zeile mit einem Schalter zum Einschalten. Ist es an, hat es zwei Teile, jeder mit einem Schalter. **Lokales Netzwerk** schaltet den Empfang ein oder aus und zeigt die Adresse. **Internet** lässt auch Wallets im Internet zahlen; dafür muss der Router den dort genannten Port an diesen Computer weiterleiten.',
            if (tor) '**Link · Tor** erscheint, solange sein Schalter unter $payPlace an ist: eine Tor-Adresse, die auf **.onion** endet und die andere Wallets über Tor erreichen.',
          ]),
        ],
      ],
      id: HelpId.receive,
    ),
    HelpTopic(
      'start',
      'An jemanden senden',
      'Öffnen Sie Senden, fügen Sie die epic1-Adresse des Empfängers ein, geben Sie den Betrag ein, prüfen Sie die Gebühr und senden Sie.',
      [
        HelpBlock.ol(['Öffnen Sie [[Senden|Send]] und fügen Sie die Adresse des Empfängers ein oder wählen Sie einen Kontakt.', 'Geben Sie den Betrag ein. Die Gebühr wird vor dem Senden angezeigt.', phone ? 'Tippen Sie auf **Weiter**, kontrollieren Sie alles und tippen Sie dann auf **… EPIC senden**.' : 'Drücken Sie **Prüfen**. **Prüfen und senden** zeigt die Zahlung: Geben Sie das Wallet-Passwort ein und drücken Sie dann **… EPIC senden**.']),
        const HelpBlock.p('Die epic1-Adresse des Empfängers beginnt mit **epic1**; der Empfänger findet sie unter Empfangen an erster Stelle. Ein Empfänger, dessen Wallet nicht an eine epic1-Adresse bezahlt werden kann, gibt stattdessen eine **Alte Epicbox-Adresse** weiter: einen langen Code, der auf **@** und den Namen eines Epicbox-Servers endet. Zum Senden an sie muss der Schalter Alte Epicbox-Adresse an sein (siehe „Zahlungsmethoden und Zahlungsvorgaben“).'),
        const HelpBlock.p('Ein gekoppelter Kontakt hat unter Senden zwei Optionen, erklärt unter „Zahlungen nach dem Koppeln“; eine Zahlung mit der gekoppelten Option wird versiegelt. Jeder andere Kontakt erhält die Zahlung an der für ihn gespeicherten epic1- oder Epicbox-Adresse.'),
        const HelpBlock.p('Jetzt muss die Wallet des Empfängers antworten (siehe „Warum braucht eine Zahlung beide Wallets?“). Der Empfänger muss nicht gerade online sein: Eine Zahlung an eine epic1-Adresse wartet in einem Postfach, eine an eine Epicbox-Adresse auf dem Epicbox-Server, bis seine Wallet geöffnet wird. Bis dahin sind die verwendeten Coins gesperrt, damit sie nicht doppelt ausgegeben werden.'),
        HelpBlock.p('Kommt die Antwort zurück, schließt die Wallet die Zahlung ab und überträgt sie von selbst ins Netzwerk. Ab der $confirmations. Bestätigung ist sie endgültig.'),
        HelpBlock.p('**Keine Antwort?** Der Status zeigt **Wartet auf Empfänger**. Bitten Sie den Empfänger, die Wallet zu öffnen. Kommt die Antwort nie, stornieren Sie die Zahlung unter $cancelPlace, um die Coins freizugeben. Eine Zahlung, die niemand beantwortet, wird nach etwa einem Tag von selbst storniert.'),
        if (phone)
          HelpBlock.p('Zum Senden braucht es einen synchronisierten Node. Eine epic1-Adresse braucht außerdem einen antwortenden Postfach-Server, eine alte Epicbox-Adresse den Epicbox-Server; eine Link-Adresse (${tor ? 'http oder .onion' : 'http'}) braucht eine geöffnete und in diesem Moment erreichbare Wallet des Empfängers.')
        else
          HelpBlock.p('Zum Senden braucht es einen synchronisierten Node. Eine epic1-Adresse braucht außerdem einen antwortenden Postfach-Server, eine alte Epicbox-Adresse eingeschalteten Empfang über Epicbox; eine Link-Adresse (${tor ? 'http oder .onion' : 'http'}) braucht eine geöffnete und in diesem Moment erreichbare Wallet des Empfängers.'),
      ],
      id: HelpId.send,
    ),
    HelpTopic(
      'start',
      'Per Datei senden',
      'Der manuelle Weg: Zahlungsdatei speichern, dem Empfänger geben, dann die Antwortdatei öffnen, die er zurückschickt.',
      [
        const HelpBlock.p('Direkt · Dateiübertragung durchläuft denselben Handschlag wie Epicbox, nur werden die Nachrichten von Hand übergeben, zum Beispiel per Chat oder USB-Stick. Das funktioniert ohne Epicbox und ohne dass beide Wallets gleichzeitig online sind.'),
        if (phone)
          const HelpBlock.ol(['**Absender:** wählt unter Senden **Direkt · Dateiübertragung**, gibt den Betrag ein und teilt die Datei (sie endet auf .tx). Ab jetzt sind die Coins gesperrt.', '**Empfänger:** öffnet die Datei unter [[Empfangen › Direkt · Datei|Receive › Direct · File]]. Seine Wallet signiert sie und teilt eine Antwortdatei (sie endet auf .response). Diese Datei schickt er zurück.', '**Absender:** öffnet die Antwortdatei unter [[Empfangen › Direkt · Datei|Receive › Direct · File]]. Die Wallet schließt die Zahlung ab und überträgt sie.'])
        else
          const HelpBlock.ol(['**Absender:** wählt auf [[Senden|Send]] unter An **Per Datei bezahlen** (oder drückt unter Empfangen **Zahlungsdatei erstellen**), gibt den Betrag ein und speichert die Datei (sie endet auf .tx). Ab jetzt sind die Coins gesperrt.', '**Empfänger:** drückt auf [[Empfangen|Receive]] unter **Zahlungsdateien** auf **Öffnen** und wählt die Datei. Die Wallet signiert sie und speichert eine Antwortdatei (sie endet auf .response) zum Zurückschicken.', '**Absender:** öffnet die Antwortdatei auf dieselbe Weise. In **Zahlung abschließen** lässt sie sich auch als Code scannen oder als Text einfügen. Die Wallet schließt die Zahlung ab und überträgt sie.']),
        HelpBlock.p('Andere Epic-Cash-Wallets nennen diese Schritte anders. Kommt die Antwortdatei nie, stornieren Sie die Zahlung unter $cancelPlace, um die Coins freizugeben.'),
      ],
      id: HelpId.file,
    ),
    const HelpTopic(
      'start',
      'Dateinamen',
      'Woran man eine Zahlungsdatei und ihre Antwort am Namen erkennt.',
      [
        HelpBlock.p('Jede Datei, die die Wallet speichert, ist so benannt, dass man in der Ordneransicht sieht, was sie ist, zum Beispiel 26-12-01-ab12cd34-payment.tx.'),
        HelpBlock.ul(['26-12-01: der Tag, an dem die Zahlung oder Rechnung erstellt wurde (Jahr, Monat, Tag).', 'ab12cd34: der Anfang der Transaktions-ID, die auch im Verlauf steht.', 'payment, invoice oder finished: was die Datei ist (Zahlung, Rechnung, abgeschlossen). Eine abgeschlossene Datei ist eine fertige Zahlung, die noch nicht ans Netzwerk übertragen wurde.', 'Die Endung ist das Format. .tx funktioniert mit jeder Epic-Cash-Wallet. .epictx ist eine epic1-Zahlung. .epicsealed ist versiegelt, sodass nur Ihr gekoppelter Kontakt sie öffnen kann.']),
        HelpBlock.p('**Antworten.** Die Antwort auf eine Datei bekommt denselben Namen mit angehängtem .response: 26-12-01-ab12cd34-payment.tx.response. Sie steht direkt unter der Datei, die sie beantwortet. Andere Epic-Cash-Wallets benennen ihre Antworten genauso.'),
        HelpBlock.p('**Kopien.** Liegt eine Datei mit diesem Namen schon im Ordner, bekommt die neue -2, -3 und so weiter: 26-12-01-ab12cd34-payment-2.tx.'),
        HelpBlock.p('**Dateien öffnen.** Die Wallet liest eine Datei nach ihrem Inhalt, eine umbenannte Datei öffnet sich also trotzdem. Dateien älterer Versionen und anderer Wallets öffnen sich ebenfalls.'),
      ],
      id: HelpId.fileNames,
    ),
    if (phone)
      const HelpTopic(
        'start',
        'Persönlich zahlen: Direkt · QR-Zahlung',
        'Zwei Geräte nebeneinander zahlen mit einem animierten QR-Code, ohne Verbindung zwischen ihnen.',
        [
          HelpBlock.p('Die Zahlung reist als animierter QR-Code, den das andere Gerät mit der Kamera scannt. Nichts ist verschlüsselt, zeigen Sie den Code also nur der Person, die Sie bezahlen.'),
          HelpBlock.ol(['**Absender:** wählt unter Senden **Direkt · QR-Zahlung**, gibt den Betrag ein, tippt auf **Zahlungs-QR erstellen** und dann auf **QR-Code anzeigen**. Der Code bleibt verborgen, bis Sie ihn zeigen, zählt 3, 2, 1 und verbirgt sich nach 40 Sekunden von selbst.', '**Empfänger:** tippt unter [[Empfangen › Direkt · QR|Receive › Direct · QR]] auf **Code scannen**, nimmt die Zahlung an und zeigt dann die Antwort auf dieselbe Weise.', '**Absender:** tippt auf **Antwort scannen**. Die Wallet überträgt die Zahlung, und der Fortschritt wird angezeigt.']),
          HelpBlock.p('Halten Sie den Code im Bild, bis alle Teile gelesen sind: Ring und Zähler zeigen, wie weit es ist. Ein Code, der kein Zahlungscode ist, wird ignoriert, mit einem Hinweis. Auf dem Code-Bildschirm sind Screenshots gesperrt.'),
        ],
        id: HelpId.qr,
      ),
    HelpTopic(
      'start',
      'Zahlungsmethoden und Zahlungsvorgaben',
      'Jede Methode ist ein Schalter; die alte Epicbox-Adresse ist standardmäßig an. Senden öffnet sich mit der Standardmethode.',
      [
        HelpBlock.p('$payPlace enthält drei Dinge.'),
        HelpBlock.ul([
          '${phone ? '**Zahlungsmethoden.**' : '**Methoden.**'} Je ein Schalter. **Alte Epicbox-Adresse** ist standardmäßig an; ist sie aus, liest die Wallet keine alten Epicbox-Adressen mehr und sendet nicht mehr an sie, und Empfangen blendet diese Adresse aus (Zahlungen an sie warten auf dem Server). Kontakte, verknüpfte Geräte, epic1-Links und Kopplung nutzen Postfächer und funktionieren weiter. ${tor ? "**Link · HTTP** (an Web-Adressen), **Link · Tor** (an .onion-Adressen und mit einer Tor-Adresse ${phone ? 'dieses Geräts' : 'dieses Computers'}, unter der Sie bezahlt werden) und ${phone ? '**Direkt · QR-Zahlung** und ' : ''}**Direkt · Dateiübertragung**" : "**Link · HTTP** (an Web-Adressen)${phone ? ', **Direkt · QR-Zahlung**' : ''} und **Direkt · Dateiübertragung**"} brauchen keinen Epicbox-Server. Eine Methode, die aus ist, erscheint nicht bei Senden und Empfangen.${phone ? ' Auf einem Smartphone oder Tablet hat **Link · HTTP** keinen Schalter: es sendet nur, an jede eingefügte http(s)-Adresse.' : ''}',
          if (phone) '**Standardmethode.** Die Methode, mit der sich der Bildschirm Senden öffnet; auf Senden lässt sich eine andere wählen.' else '**Standardmethode**, unter **Senden**: die Methode, mit der sich der Bildschirm Senden öffnet; auf Senden lässt sich eine andere wählen.',
          if (phone) '**Zahlungsvorgaben.** Welche Outputs eine Zahlung verbraucht, Kleinste oder Alle, ob ihr Wechselgeld aufgeteilt wird und wie Zahlungen übertragen werden. Sie erscheinen nur, solange **Zahlungsoptionen** unter Erweitert an ist.' else '**Strategie für Zahlungen**, **Wechselgeld aufteilen** und **Zahlungen übertragen**, unter **Senden**: welche Outputs eine Zahlung verbraucht, Kleinste oder Alle, ob ihr Wechselgeld aufgeteilt wird und wie Zahlungen übertragen werden. Sie erscheinen, solange **Zahlungsoptionen** unter Erweitert an ist.',
        ]),
      ],
      id: HelpId.methods,
    ),
    HelpTopic(
        'start',
        'So sieht eine Adresse aus',
        tor ? 'Eine epic1-Adresse beginnt mit epic1. Eine alte Epicbox-Adresse beginnt mit es und endet auf @ und einen Servernamen. Eine Link-Adresse ist eine Web-Adresse oder endet auf .onion.' : 'Eine epic1-Adresse beginnt mit epic1. Eine alte Epicbox-Adresse beginnt mit es und endet auf @ und einen Servernamen. Eine Link-Adresse ist eine Web-Adresse.',
        [
          HelpBlock.ul([
            '**epic1**: beginnt mit **epic1**; die Adresse, die Empfangen zuerst zeigt. Die Standardmethode; der Empfänger darf offline sein.',
            '**Alte Epicbox-Adresse**: etwa 52 Zeichen, beginnend mit **es**, dann **@** und der Server, zum Beispiel **esXXXX…XXXX@${hostSettings.epicboxUse}**. Für eine Wallet, die nicht an eine epic1-Adresse bezahlt werden kann; der Empfänger darf offline sein.',
            if (tor)
              '**Link · HTTP** und **Link · Tor**: die eigene Wallet des Empfängers, gerade geöffnet. Eine Web-Adresse wie **http://host:${appConfig.httpListenPort}** läuft über Link · HTTP; eine Tor-Adresse aus 56 Zeichen, die auf **.onion** endet, über Link · Tor, also über Tor.'
            else
              '**Link · HTTP**: die eigene Wallet des Empfängers, gerade geöffnet. Eine Web-Adresse wie **http://host:${appConfig.httpListenPort}** läuft über Link · HTTP.',
          ]),
          HelpBlock.p('Senden wählt die Methode anhand der Adresse, die im Feld „An“ eingefügt wird. Wer eine Adresse vorliest, vergleicht die ersten sechs und die letzten sechs Zeichen.'),
        ],
        id: HelpId.addresses,
      ),
    HelpTopic(
      'how',
      'Warum braucht eine Zahlung beide Wallets?',
      'Bei Epic Cash hilft die Wallet des Empfängers, jede Transaktion zu bauen, daher müssen beide Wallets mitwirken.',
      [
        HelpBlock.p('Epic Cash nutzt Mimblewimble. Statt eine Adresse und einen Betrag in die Blockchain zu schreiben, bauen die beiden Wallets jede Transaktion gemeinsam, wie bei einem Handschlag:'),
        HelpBlock.ol(['Die Wallet des Absenders beginnt und sperrt die Outputs, die gesendet werden.', 'Die Wallet des Empfängers fügt ihren Teil hinzu und signiert.', 'Die Wallet des Absenders signiert ebenfalls, schließt die Transaktion ab und überträgt sie ins Netzwerk.']),
        HelpBlock.p('Etwas muss die Nachrichten zwischen den beiden Wallets übermitteln. Ein **Epicbox**-Server hält jede Nachricht bereit, solange die andere Wallet offline ist, sodass nicht beide gleichzeitig online sein müssen. ${tor ? '**Link · HTTP** und **Link · Tor** gehen direkt' : '**Link · HTTP** geht direkt'} zur anderen Wallet, solange sie geöffnet ist. **Direkt · Dateiübertragung** mit einer Zahlungsdatei ist der manuelle Weg.'),
      ],
      handshake: true,
      id: HelpId.handshake,
    ),
    HelpTopic(
      'how',
      'Bestätigungen',
      'Eine Zahlung ist ab der $confirmations. Bestätigung endgültig.',
      [
        const HelpBlock.p('Nimmt das Netzwerk eine Transaktion an, legt ein Miner sie in einen Block. Der Block mit der Transaktion ist die erste Bestätigung; jeder weitere Block fügt eine hinzu und macht die Transaktion schwerer rückgängig zu machen.'),
        HelpBlock.p('Diese Wallet betrachtet eine Transaktion ab der **$confirmations. Bestätigung** als endgültig. Bis dahin wird sie als **Wird bestätigt** angezeigt, und empfangene Outputs sind noch nicht verfügbar. Die Zahl ist eine Einstellung: standardmäßig $defaultMinimumConfirmations, jeder Wert von $minMinimumConfirmations bis $maxMinimumConfirmations. Weniger Bestätigungen sind schneller, aber weniger sicher: Hin und wieder ersetzt die Blockchain ihre neuesten Blöcke (eine Reorganisation), und eine Zahlung mit wenigen Bestätigungen kann dadurch rückgängig gemacht werden.'),
        const HelpBlock.ul(['**Wartet auf Empfänger** oder **Wartet auf Absender**: Beide Wallets müssen die Zahlung signieren. Über Epicbox geschieht das von selbst.', '**Wird bestätigt**: Die Zahlung ist in der Blockchain und sammelt Bestätigungen.', '**Verfügbar**: Die Bestätigungen sind da, und die Coins sind verfügbar.']),
        const HelpBlock.p('Dauert es länger als üblich? Die Wallet sieht neue Blöcke nur über ihren Node: Prüfen Sie, ob der Node synchronisiert ist.'),
      ],
      id: HelpId.confirmations,
    ),
    HelpTopic(
      'how',
      'Was die Blockchain zeigt',
      'Keine Adressen und keine Beträge: nur Coin-Datensätze, die das Netzwerk prüfen kann, ohne zu sehen, wer oder wie viel.',
      [
        const HelpBlock.p('Bei vielen anderen Blockchains kann jeder eine Adresse nachschlagen und ihr Guthaben und ihren Verlauf sehen. Epic Cash ist anders:'),
        HelpBlock.ul(['**Keine Adressen auf der Blockchain.** Eine epic1- oder Epicbox-Adresse sagt einem Server nur, wohin Nachrichten zugestellt werden. Sie wird nie in die Blockchain geschrieben.', '**Keine Beträge auf der Blockchain.** Beträge sind kryptografisch verborgen, und das Netzwerk kann trotzdem prüfen, dass keine Coins aus dem Nichts entstanden sind.', '**Nachrichten und Notizen bleiben außerhalb der Blockchain.** Eine Nachricht zu einer Zahlung geht nur an die andere Wallet. Notizen, Kontakte und Wallet-Namen bleiben auf $device.']),
        HelpBlock.p('Was nicht verborgen ist: Der Node, die Postfach-Server und der Epicbox-Server sehen die IP-Adresse der Wallet, und ein öffentlicher Node kann sehen, nach welchen Outputs die Wallet fragt. ${tor ? 'Mit **Nur Tor** verbindet sich die Wallet mit ihnen allen über Tor. ' : ''}Ein VPN verbirgt die IP-Adresse.'),
      ],
      id: HelpId.privacy,
    ),
    HelpTopic(
      'how',
      'Gesperrte Beträge und Wechselgeld',
      'Das Guthaben besteht aus einzelnen Outputs. Eine Zahlung verbraucht ganze Outputs und gibt den Rest als Wechselgeld zurück.',
      [
        const HelpBlock.p('Das Guthaben ist eine Menge von Outputs. Um 3 EPIC aus einem Output von 5 EPIC zu senden, verbraucht die Wallet den ganzen Output: 3 EPIC gehen an den Empfänger, eine kleine Gebühr an die Miner, und der Rest kommt als neuer Output zurück, das **Wechselgeld**.'),
        const HelpBlock.p('Deshalb kann ein Teil des Guthabens nach einer Zahlung nicht verfügbar sein:'),
        HelpBlock.ul(['**In Zahlungen gesperrt**: Outputs in einer Zahlung, die noch nicht abgeschlossen ist. Sie werden freigegeben, wenn die Zahlung storniert wird.', '**Wartet auf Absender**: eine Zahlung an diese Wallet, die die Wallet des Absenders noch nicht abgeschlossen hat.', '**Wird bestätigt**: Outputs in einem Block, der die $confirmations. Bestätigung noch nicht erreicht hat, einschließlich des Wechselgelds.']),
        const HelpBlock.p('Die Outputs sind unter [[Outputs|Outputs]] aufgelistet.'),
      ],
      id: HelpId.locked,
    ),
    HelpTopic(
      'how',
      'Kleinste oder Alle: welche Outputs eine Zahlung verbraucht',
      'Kleinste (die Standardeinstellung) nutzt möglichst wenige kleine Outputs und lässt den Rest verfügbar. Alle nutzt jeden Output.',
      [
        const HelpBlock.p('**Kleinste** sortiert die verfügbaren Outputs nach Wert und nimmt die kleinsten, bis Betrag und Gebühr gedeckt sind. Nur diese sind gesperrt, solange die Zahlung bestätigt wird; der Rest kann sofort gesendet werden.'),
        HelpBlock.p('**Alle** verbraucht jeden verfügbaren Output und gibt einen einzigen Wechselgeld-Output zurück. Alles ist bis zur $confirmations. Bestätigung gesperrt, die Wallet hat danach weniger, größere Outputs, und die Gebühr ist etwas höher, weil jeder Input kostet. Wird das ganze Guthaben gesendet, gilt immer Alle.'),
        HelpBlock.p('Die Standardeinstellung legen Sie unter $sendPlace fest, mit eingeschalteten Zahlungsoptionen unter Erweitert.'),
      ],
      id: HelpId.strategy,
    ),
    HelpTopic(
      'how',
      'Wie eine Zahlung ins Netzwerk gelangt',
      'Eine Zahlung wird standardmäßig erst leise weitergegeben oder sofort an jeden Node gemeldet.',
      [
        const HelpBlock.p('Ist eine Zahlung fertig, überträgt die Wallet sie: Sie gibt die Zahlung an ihren Node, und der Node reicht sie weiter, bis jeder Node sie hat. Miner nehmen sie dann in einen Block auf.'),
        const HelpBlock.p('**Erst leise** (die Standardeinstellung) reicht die Zahlung eine Weile von einem Node zum nächsten. Jeder Node gibt sie nur an einen anderen Node weiter. Dann meldet einer von ihnen sie an jeden Node. Für den Rest des Netzwerks scheint die Zahlung bei diesem Node zu beginnen, und der Node, von dem sie kam, bleibt verborgen. Es kann bis zu etwa drei Minuten länger dauern, bis das Netzwerk die Zahlung führt.'),
        const HelpBlock.p('**Sofort** meldet die Zahlung gleich an jeden Node. Das Netzwerk führt sie früher. Der Node, bei dem sie begann, ist leichter zu erkennen.'),
        HelpBlock.p('So oder so sind Zahlung, Betrag und Gebühr gleich, und sie wird auf dieselbe Weise bestätigt. Die Einstellung gilt für Zahlungen, die diese Wallet überträgt: Zahlungen, die sie sendet, und von ihr ausgestellte Rechnungen, die bezahlt wurden. Sie gilt für Zahlungen, die ab jetzt übertragen werden. Sie wird unter $sendPlace festgelegt, mit eingeschalteten Zahlungsoptionen unter Erweitert.'),
        const HelpBlock.h('Für Fortgeschrittene', anchor: HelpAnchor.advanced),
        const HelpBlock.p('Erst leise ist die Stem-Phase von Dandelion: Der Node leitet die Transaktion jeweils an einen Peer weiter, und nach einigen Hops oder wenn ein Timer abläuft, macht ein Node den Fluff: Er überträgt sie an alle seine Peers. Sofort überspringt die Stem-Phase und überträgt die Transaktion mit gesetztem Fluff.'),
      ],
      id: HelpId.posting,
    ),
    HelpTopic(
      'how',
      'Aufteilen und zusammenführen',
      'Aufteilen erzeugt mehr Outputs, damit Zahlungen direkt aufeinander folgen können; Zusammenführen vereint sie zu einem.',
      [
        HelpBlock.p('Beides sind normale Netzwerktransaktionen dieser Wallet an sich selbst, ab der $confirmations. Bestätigung endgültig wie jede Zahlung, und beide sperren bis dahin jeden verfügbaren Output.'),
        const HelpBlock.ul(['**Aufteilen** nimmt das verfügbare Guthaben und erzeugt 2 bis 10 Outputs mit fast gleichem Wert.', '**Zusammenführen** nimmt jeden verfügbaren Output und erzeugt einen.', '**Wechselgeld aufteilen** (standardmäßig an) tut dasselbe innerhalb einer gewöhnlichen Zahlung, wenn nur wenige Outputs übrig blieben, für 0,004 EPIC pro zusätzlichem Output.']),
        const HelpBlock.p('Aktivität zeigt beides als zwei Einträge, eine gesendete und eine empfangene Zahlung, beide mit dieser Wallet. Beides finden Sie unter [[Outputs › Outputs verwalten|Outputs › Manage outputs]].'),
      ],
      id: HelpId.split,
    ),
    const HelpTopic(
      'how',
      'Gebühren',
      'Jede Transaktion zahlt eine kleine Netzwerkgebühr, die vor dem Senden angezeigt wird. Sie geht an die Miner.',
      [
        HelpBlock.p('Die Gebühr hängt davon ab, wie viele Outputs die Transaktion verbraucht und erzeugt, nicht vom Betrag. Meist ist sie ein kleiner Bruchteil eines EPIC.'),
        HelpBlock.p('Sie wird vor dem Senden als **Netzwerkgebühr** angezeigt. **Max.** neben dem Betrag trägt das ganze verfügbare Guthaben abzüglich der genauen Gebühr ein, sodass kein Wechselgeld übrig bleibt.'),
      ],
      id: HelpId.fees,
    ),
    HelpTopic(
      'safety',
      'Die Wiederherstellungsphrase',
      'Nur mit diesen Wörtern lassen sich die EPIC zurückholen. Schreiben Sie sie auf Papier und geben Sie sie niemals weiter.',
      [
        HelpBlock.p('Die Wiederherstellungsphrase (24 Wörter bei einer neuen Wallet) ist der Schlüssel zum Geld. Mit ihr lässt sich die Wallet auf jedem ${phone ? 'Smartphone, Tablet oder Computer' : 'Computer'} wiederherstellen, und jeder andere, der sie hat, kann die EPIC nehmen.'),
        const HelpBlock.ul(['Schreiben Sie die Wörter in dieser Reihenfolge auf Papier und bewahren Sie es sicher und offline auf.', 'Speichern Sie sie nie als Foto, Screenshot oder Datei. Geben Sie sie nie auf einer Website oder in einem Chat ein.', 'Niemand von Epic Cash oder dieser Wallet wird je danach fragen.']),
        if (phone)
          HelpBlock.p('Um die Wörter erneut zu sehen, öffnen Sie $phrasePlace und geben $secret ein. Die App sendet sie nirgendwohin. Besser nicht kopieren: Nach dem Kopieren leert die Wallet die Zwischenablage nach 60 Sekunden und wenn die Wallet gesperrt oder geschlossen wird.')
        else
          HelpBlock.p('Um die Wörter erneut zu sehen, öffnen Sie $phrasePlace und geben $secret ein. Besser nicht kopieren: Nach dem Kopieren leert die Wallet die Zwischenablage nach 60 Sekunden und wenn die Wallet gesperrt oder geschlossen wird.'),
      ],
      id: HelpId.phrase,
    ),
    if (phone)
      const HelpTopic(
        'safety',
        'PIN oder Passphrase',
        'Die PIN oder eine Passphrase entsperrt diese Wallet auf diesem Gerät. Nur die Wiederherstellungsphrase stellt die Coins wieder her.',
        [
          HelpBlock.p('Die PIN oder eine Passphrase entsperrt diese Wallet auf diesem Gerät; nur die Wiederherstellungsphrase stellt die Coins wieder her. Eine Passphrase ist länger und schwerer zu erraten: mindestens 10 Zeichen, nicht nur Ziffern. Einschalten unter [[Einstellungen › Sicherheit|Settings › Security]].'),
          HelpBlock.p('Die Zeit zum Knacken, die bei der Wahl einer Passphrase angezeigt wird, ist eine Schätzung für dieses Gerät.'),
          HelpBlock.p('**Vergessen?** Stellen Sie die Wallet aus ihrer Wiederherstellungsphrase wieder her und wählen Sie eine neue.'),
        ],
        id: HelpId.passphrase,
      ),
    HelpTopic(
      'safety',
      'Sicherungen und Wiederherstellen',
      'Die Wiederherstellungsphrase ist die Sicherung. Um eine Wallet wiederherzustellen, geben Sie ihre Wörter unter Mit Phrase wiederherstellen ein.',
      [
        const HelpBlock.p('Die Wiederherstellungsphrase holt alles zurück, was in der Blockchain steht, also das Guthaben.'),
        HelpBlock.p('**Zum Wiederherstellen** auf einem neuen ${phone ? 'Gerät' : 'Computer'} oder nach einem Verlust: Öffnen Sie $restorePlace, geben Sie die Wörter ein und wählen Sie ${phone ? 'eine PIN' : 'ein Passwort'}. Wenn die Wallet geöffnet wird, durchsucht sie die Blockchain nach ihren Outputs. Das Guthaben erscheint nach diesem ersten Scan; die gefundenen Zahlungen sind als **Wiederhergestellt** gekennzeichnet.'),
        HelpBlock.p('**Was eine Wiederherstellung nicht zurückholt:** was nie in der Blockchain stand, etwa wer was bezahlt hat, Notizen und Bezeichnungen, Kontakte, Rechnungen, Einstellungen und Wallet-Namen. Eine Wallet-Datendatei bewahrt sie: $historyBackupPlace.${phone ? ' Bewahren Sie die Datei außerhalb dieses Geräts auf, zum Beispiel in einem Cloud-Speicher oder auf einem USB-Stick.' : ''}'),
        const HelpBlock.p('**Die Wallet-Datendatei ist nicht die Wiederherstellungsphrase.** Sie enthält keine Wörter und kann die Wallet allein nicht wiederherstellen. Zum Wiederherstellen: zuerst die Wiederherstellungsphrase eingeben, dann die Datei importieren; die Wallet bietet das direkt nach der Wiederherstellung an.'),
        HelpBlock.p('**Guthaben sieht falsch aus?** Starten Sie $recheckPlace. Dabei wird die ganze Blockchain erneut nach den Outputs dieser Wallet durchsucht.'),
        if (!phone)
          const HelpBlock.p('**CSV exportieren** speichert die Zahlungsliste als Tabellendatei mit dem Namen **epic-payments-<Wallet>-<Datum>.csv**, mit den Spalten Datum, Typ, Status, Betrag, Gebühr, Gegenpartei, Notiz, Slate-ID, Kernel und Blockhöhe. Sie ist nicht verschlüsselt: Jeder, der die Datei hat, kann Beträge, Daten, Adressen und Notizen lesen. Sie lässt sich nicht wieder importieren; dafür gibt es **Wallet-Daten exportieren**.'),
        if (!phone)
          const HelpBlock.p('**Die Dateien der Wallet** liegen unter [[Einstellungen › Dateien & Protokolle › Wallet-Ordner|Settings › Files & logs › Wallet folder]]. Bewahren Sie die Wiederherstellungsphrase auch dann auf, wenn Sie eine Kopie davon haben: Sie hilft, wenn die Dateien verloren gehen.'),
      ],
      id: HelpId.backup,
    ),
    const HelpTopic(
      'safety',
      'Bevor Sie importieren',
      'Der Import liest ältere Wallets und Dateien nur. Sichern Sie zuerst jede Wallet; Sie importieren auf eigenes Risiko.',
      [
        HelpBlock.p('Dies ist eine frühe Version einer neuen App.'),
        HelpBlock.p('Der Import liest die alten Wallets und Dateien nur; er löscht oder ändert sie nie.'),
        HelpBlock.p('Sichern Sie zuerst jede Wallet: ihre Wiederherstellungsphrase und, falls vorhanden, ihre Wallet-Dateien.'),
        HelpBlock.p('Sie importieren auf eigenes Risiko; für Verluste wird keine Verantwortung übernommen.'),
      ],
      id: HelpId.importWarning,
    ),
    if (!phone)
      HelpTopic(
        'network',
        'Die Statusleiste',
        'Die Lichter am unteren Fensterrand: der Node, Epicbox und die anderen Empfangswege, jeweils mit ihrem Zustand.',
        [
          HelpBlock.p('Jedes Licht ist ein Dienst: **Node**, **Epicbox** und, solange sie an sind, **Link · HTTP**${tor ? ' und **Tor**' : ''}. Die Farbe zeigt den Zustand; zeigt der Mauszeiger darauf, stehen Name und Zustand in Worten da.'),
          HelpBlock.p('Ein Klick auf ein Licht zeigt seinen Zustand, den verwendeten Server und eine Schaltfläche zu seinen Einstellungen.'),
          HelpBlock.p('Neben den Lichtern: was gerade läuft, etwa eine Zahlung, die gesendet wird, dann der EPIC-Kurs und der Verbindungsmodus. Ein schmales Fenster behält die Lichter und lässt die Namen und den Kurs weg.'),
        ],
        id: HelpId.statusBar,
      ),
    HelpTopic(
      'network',
      phone ? 'Nodes' : 'Nodes: ein öffentlicher oder ein lokaler',
      phone
          ? 'Ein Node verbindet die Wallet mit dem Epic-Cash-Netzwerk. Die Wallet nutzt einen öffentlichen; wählen Sie einen anderen, wenn er zurückfällt.'
          : 'Ein Node verbindet die Wallet mit dem Epic-Cash-Netzwerk. Ein öffentlicher Node ist am schnellsten; ein lokaler läuft auf diesem Computer.',
      [
        const HelpBlock.p('Die Wallet braucht einen Node, um die Blockchain zu lesen (Guthaben und Bestätigungen) und Transaktionen ins Netzwerk zu übertragen.'),
        if (phone)
          HelpBlock.p('Ein **öffentlicher Node** ist einer der Nodes, die andere betreiben. Er funktioniert sofort. Wer ihn betreibt, kann die IP-Adresse der Wallet sehen und nach welchen Outputs sie fragt${tor ? '; mit **Nur Tor** erreicht die Wallet ihn über Tor' : ''}.')
        else
          const HelpBlock.ul(['**Öffentlicher Node** (Standard): einer der öffentlichen Nodes, die andere betreiben. Er funktioniert sofort. Wer ihn betreibt, kann die IP-Adresse der Wallet sehen und nach welchen Outputs sie fragt.', '**Lokaler Node**: läuft auf diesem Computer als eigenes Programm, das mit der App startet und stoppt. Er lädt zuerst die ganze Blockchain herunter, danach täglich ein wenig; auf der Festplatte belegt er etwa 5 GB und wächst langsam. Während er synchronisiert, zeigt die Wallet seinen Fortschritt und nutzt einen öffentlichen Node. Siehe „Den lokalen Node betreiben“.']),
        if (phone)
          HelpBlock.p('Tippen Sie im Tab Wallet auf das Node-Symbol, um den Zustand des Nodes zu sehen und zu einem anderen zu wechseln. Zum Senden braucht es einen synchronisierten Node; bei einem Zustand wie **12 zurück** oder **Antwortet nicht** wechselt die Wallet von selbst zu einem anderen Node der Liste, außer „Node automatisch wechseln“ ist aus: Wählen Sie dann einen anderen. Um einen Node mit seiner Adresse hinzuzufügen, öffnen Sie $nodePlace und geben Sie die Adresse in das Feld über der Liste ein.')
        else
          HelpBlock.p('Ändern Sie ihn unter $nodePlace: Jeder Node ist mit seinem Zustand aufgelistet. Klicken Sie auf einen, um sofort zu ihm zu wechseln, oder geben Sie eine Adresse ein, um die Liste zu filtern oder einen Node hinzuzufügen. Zum Senden braucht es einen synchronisierten Node; fällt der Node zurück, bietet die Wallet einen anderen an. **Node** in der Statusleiste zeigt seinen Zustand.'),
      ],
      id: HelpId.node,
    ),
    if (!phone)
      HelpTopic(
        'network',
        'Den lokalen Node betreiben',
        'Ports, Peers, Blockchain-Daten und Besitzerzugang des Nodes, der auf diesem Computer läuft.',
        [
          HelpBlock.p('Der lokale Node ist ein eigenes Programm, das mit der App kommt. Er hat seine eigene Kopie der Blockchain, die Wallet fragt also niemand anderen. Er belegt etwa 5 GB auf der Festplatte und wächst langsam; er lädt zuerst die ganze Blockchain herunter, danach täglich ein wenig. Solange er nicht synchronisiert ist, lässt sich über ihn nichts senden oder empfangen, und die Wallet kann in der Zwischenzeit einen öffentlichen Node nutzen.'),
          HelpBlock.ul([
            '**Mit der App starten** startet den Node beim Start und hält ihn synchron, solange die App offen ist. Er stoppt, wenn die App schließt.',
            '**Ports.** Der API-Port (3413) ist der, mit dem die Wallet spricht; der P2P-Port (3414) ist der, über den andere Nodes diesen erreichen. Ändern Sie sie nur, wenn ein anderer Node auf diesem Computer oder in diesem Netzwerk sie schon nutzt. Der Node startet mit den neuen Ports neu.',
            '**Peers.** Die Peers findet der Node von selbst. Bevorzugte Peers kommen zuerst. Max. eingehend und Max. ausgehend nehmen eine Zahl von 8 bis 500. Peers lassen sich im Tab Peers sperren und wieder freigeben.',
            '**Blockchain-Daten.** **Vorhandene nutzen** lässt den Node Blockchain-Daten lesen, die ein anderer Epic-Node auf diesem Computer hinterlassen hat, statt sie herunterzuladen; nichts wird kopiert, und „Blockchain-Daten löschen“ ist für diesen Ordner aus. **Löschen** entfernt die Blockchain-Daten dieses Nodes; beim nächsten Start wird die ganze Blockchain neu geladen. Schlüssel und Verlauf bleiben.',
            '**Besitzerzugang.** Synchronisierungsschritt und Peers kommen von der Besitzer-API des Nodes. Ihr Geheimnis steht in der ersten Zeile der Datei **.api_secret** im Datenordner des Nodes. Die Wallet bewahrt es im Schlüsselbund dieses Computers auf, nie in den Einstellungen oder in der Wallet-Datendatei. Bei einem Node auf einem anderen Computer reist es unverschlüsselt über http und ist in diesem Netzwerk lesbar: Nutzen Sie in einem gemeinsamen Netzwerk ein VPN oder https.',
          ]),
        ],
        id: HelpId.localNode,
      ),
    if (!phone)
      HelpTopic(
        'network',
        'Soll dieser Computer einen Node betreiben?',
        'Ein lokaler Node passt zu einer Wallet, die stundenlang offen bleibt. Ein öffentlicher Node passt zu kurzen Besuchen.',
        [
          HelpBlock.p('Der lokale Node ist nur synchron, solange die App geöffnet ist. Nach einer Pause holt er zuerst die verpassten Blöcke nach. Je länger die Wallet offen bleibt, desto größer ist der Anteil dieser Zeit, in dem der Node synchron ist, Abfragen privat hält und Blöcke an andere Nodes weitergibt.'),
          HelpBlock.ul([
            '**Den Großteil des Tages.** Gut geeignet: Der Node ist fast immer synchron.',
            '**Ein bis zwei Stunden.** Funktioniert, mit einem Aufholen zu Beginn jedes Besuchs.',
            '**Wenige Minuten.** Der größte Teil jedes Besuchs geht für das Aufholen drauf. Ein öffentlicher Node ist schneller.',
            '**Getaktet oder mobil.** Der erste Sync lädt die ganze Blockchain herunter, etwa 5 GB. Starten Sie ihn mit einer Verbindung ohne Datenlimit.',
          ]),
          HelpBlock.p('Die Eignungsprüfung stellt diese zwei Fragen, wenn in $nodePlace der lokale Node gewählt wird. Sie schlägt eine Antwort vor, aus der Zeit, die die Wallet in den letzten Tagen offen war, nur auf diesem Computer gezählt und nirgendwohin gesendet. Unter Windows liest sie außerdem, ob die Verbindung getaktet ist.'),
        ],
        id: HelpId.nodeFit,
      ),
    HelpTopic(
      'network',
      'Epicbox',
      'Ein Epicbox-Server stellt Zahlungen zwischen Wallets zu und hält sie bereit, solange die andere Wallet offline ist.',
      [
        const HelpBlock.p('Beide Wallets wirken an jeder Transaktion mit, daher brauchen die Nachrichten zwischen ihnen einen Treffpunkt. Ein Epicbox-Server ist dieser Treffpunkt: Er hält eine an diese Wallet gesendete Zahlung bereit, bis die Wallet online kommt, und bringt die Antwort der Wallet zurück. Die Nachrichten sind verschlüsselt, und Epicbox kann die Coins nicht ausgeben.'),
        const HelpBlock.p('Die Epicbox-Adresse ist der öffentliche Schlüssel der Wallet, dann **@** und der Name ihres Epicbox-Servers.'),
        const HelpBlock.p('**Alte Epicbox-Adresse.** Diese Adresse endet mit einem Server. Die Wallet nutzt den Server, den Sie gewählt haben, und wechselt ihn nur, wenn Sie einen anderen wählen. Ein anderer Server ergibt eine andere Adresse.'),
        const HelpBlock.p('**Postfächer.** Zahlungen an Ihre epic1-Adresse laufen über Epicmail, durch Postfächer. Die Wallet wählt die Postfächer selbst aus ihrer Liste. Fügen Sie bei Bedarf weitere hinzu.'),
        if (phone)
          HelpBlock.p('Den Server legen Sie mit einem Tipp auf das Epicbox-Symbol im Tab Wallet fest oder unter $epicboxPlace: Jeder Server ist mit seinem Zustand aufgelistet. Tippen Sie auf einen und bestätigen Sie, oder geben Sie eine Adresse ein, um die Liste zu filtern oder einen Server hinzuzufügen. Ein anderer Server ändert den Teil nach @, geben Sie die neue Adresse also den Personen, die bezahlen. Andere Epic-Cash-Wallets nutzen ebenfalls Epicbox; zwei Wallets können verschiedene Server nutzen.')
        else
          HelpBlock.p('Den Server legen Sie unter $epicboxPlace fest: Jeder Server ist mit seinem Zustand aufgelistet. Klicken Sie auf einen und bestätigen Sie, oder geben Sie eine Adresse ein, um die Liste zu filtern oder einen Server hinzuzufügen. Ein anderer Server ändert den Teil nach @, geben Sie die neue Adresse also den Personen, die bezahlen. Andere Epic-Cash-Wallets nutzen ebenfalls Epicbox; zwei Wallets können verschiedene Server nutzen.'),
      ],
      id: HelpId.epicbox,
    ),
    if (tor && phone)
      HelpTopic(
        'network',
        'Tor',
        'Der Verbindungsmodus „Nur Tor“ leitet die Verbindungen der Wallet über Tor und gibt ihr eine .onion-Adresse. Langsamer. Standardmäßig aus.',
        [
          HelpBlock.p('Mit $torPlace läuft die Epicbox-Verbindung über Tor, eine Zahlung an eine .onion-Adresse läuft über Tor, und die Wallet hat eine eigene Tor-Adresse (sie endet auf .onion), an die andere Wallets direkt zahlen können.'),
          const HelpBlock.ul([
            'Node, Epicbox-Server und Adressen bleiben dieselben.',
            'Eine Link-Zahlung an eine Onion-Adresse läuft über Tor; Senden zeigt, ob eine Zahlung über Tor läuft.',
            'Langsamer als ohne Tor. In manchen Ländern ist Tor blockiert; dort verbindet es sich nicht.',
            'Empfangen an der .onion-Adresse funktioniert, solange die App geöffnet ist; Epicbox arbeitet daneben weiter.',
          ]),
          const HelpBlock.p('**Wird gestartet…** heißt, Tor verbindet sich; die betroffenen Verbindungen warten und weichen nie aus. **Nicht verbunden** heißt, der Start ist fehlgeschlagen: Tippen Sie auf „Wiederholen“ oder wählen Sie einen anderen Modus. Manche Wallets zeigen eine Tor-Adresse ohne .onion; beides ist dieselbe Adresse.'),
        ],
        id: HelpId.tor,
      )
    else if (tor)
      const HelpTopic(
        'network',
        'Tor',
        'Der Verbindungsmodus „Nur Tor“ leitet die Verbindungen der Wallet über Tor, ohne Ports zu öffnen. Langsamer. Standardmäßig aus.',
        [
          HelpBlock.p('Mit Tor läuft die Verbindung zum Epicbox-Server über Tor, und die Wallet hat eine Tor-Adresse (sie endet auf .onion), an die andere Wallets direkt zahlen können, von überall, ohne Weiterleitung am Router. Tor ändert die Epicbox-Adresse nicht.'),
          HelpBlock.ul([
            'Schalten Sie es unter [[Einstellungen › Netzwerk & Datenschutz › Nur Tor|Settings › Network & privacy › Tor only]] ein oder im Menü des Verbindungsmodus in der Statusleiste. **Tor** in der Statusleiste zeigt den Zustand.',
            'Solange Tor startet oder nicht verbunden ist, wartet, was über Tor läuft; nichts geht daran vorbei. Klicken Sie auf „Wiederholen“ oder wählen Sie einen anderen Verbindungsmodus.',
            'Link-Zahlungen an eine http(s)-Adresse laufen nicht über Tor; „Senden“ weist darauf hin.',
            'Link · HTTP-Empfang ist aus, solange Tor an ist: Zahlungen direkt von einer anderen Wallet kommen an der Link · Tor-Adresse an.',
            'In manchen Ländern ist Tor blockiert oder nicht erlaubt; dort verbindet es sich nicht.',
          ]),
          HelpBlock.p('Manche Wallets zeigen die Adresse ohne .onion; beides ist dieselbe Adresse.'),
        ],
        id: HelpId.tor,
      ),
    HelpTopic(
      'network',
      'Verbindungsmodi',
      tor
          ? 'Alle Verbindungen, Nur Tor, Nur Node oder Notaus: womit sich jeder Modus verbindet und wie man von einer Wallet zahlt, die nie online geht.'
          : 'Alle Verbindungen, Nur Node oder Notaus: womit sich jeder Modus verbindet und wie man von einer Wallet zahlt, die nie online geht.',
      [
        HelpBlock.p('Wie viel vom Internet die Wallet nutzt, ist eine einzige Wahl, der Verbindungsmodus, unter $netPlace, und die Wallet merkt sie sich. ${phone ? 'Außerhalb von **Alle Verbindungen** nennt eine Markierung im Tab Wallet den Modus; tippen Sie darauf, um ihn zu ändern.' : 'Das Menü des Verbindungsmodus in der Statusleiste zeigt den Modus; klicken Sie darauf, um ihn zu ändern.'}'),
        HelpBlock.ul([
          '**Alle Verbindungen**: alles, wofür die Wallet eingerichtet ist: der Node, Epicbox, Link, der Serverstatus, der Kurs und die Update-Prüfung.',
          if (tor)
            '**Nur Tor**: Jede Verbindung läuft über Tor, auch die zum Node und zu Epicbox. Bis Tor bereit ist, verbindet sich nichts, und die Statussymbole sagen **Warten auf Tor**. Der Link-·-HTTP-Empfang bleibt aus.',
          '**Nur Node**: Die Wallet spricht nur mit dem verwendeten Node, dem ersten in der Node-Liste. Aus sind Epicbox, Link, der Serverstatus, der Kurs, die Update-Prüfung, Explorer-Links, Problemberichte, Kopplung und verknüpfte Geräte. ${phone ? '**Direkt · QR-Zahlung** und **Direkt · Dateiübertragung**' : '**Direkt · Dateiübertragung**'} funktionieren.${tor ? ' Ist Tor an, wird der Node über Tor erreicht.' : ''}',
          '**Notaus**: Nichts verbindet sich, auch nicht der Node. Die Wallet öffnet sich mit dem zuletzt bekannten Guthaben und Verlauf. Sie können Zahlungen per ${phone ? '**Direkt · Dateiübertragung** und **Direkt · QR-Zahlung**' : '**Direkt · Dateiübertragung**'} erstellen, signieren und abschließen, die Adresse zeigen, sichern und exportieren. Zahlungen, die auf einen Empfänger warten, pausieren und laufen nach dem Verlassen von „Notaus“ weiter.',
        ]),
        const HelpBlock.h('Welcher Node bei „Nur Node“', anchor: HelpAnchor.ownNode),
        HelpBlock.p('Der verwendete Node sieht jede Anfrage der Wallet. Ein Node auf $device oder im lokalen Netzwerk hält das privat und antwortet schnell. Jeder Node funktioniert. Wählen Sie ihn unter $nodePlace.'),
        const HelpBlock.h('Zahlen mit „Notaus“', anchor: HelpAnchor.coldStorage),
        HelpBlock.ol([
          'Erstellen Sie die Zahlung wie gewohnt per ${phone ? '**Direkt · Dateiübertragung** oder **Direkt · QR-Zahlung**' : '**Direkt · Dateiübertragung**'} und schließen Sie sie ab, wenn die Antwort zurück ist.',
          'Die Wallet meldet **Abgeschlossen, nicht übertragen**: Sie ist vollständig, aber nur ein Gerät, das online ist, kann sie übertragen.',
          'Wählen Sie **Datei speichern** oder ${phone ? '**QR-Code anzeigen**' : 'den Text **kopieren**'} und bringen Sie sie zu einem Gerät, das online ist.',
          phone
              ? 'Öffnen Sie dort das Menü von „Aktivität“, wählen Sie **Fertige Zahlung übertragen**, laden Sie die Datei oder scannen Sie den Code und tippen Sie auf **Übertragen**. Jede Epic-Cash-Wallet kann das; es ist kein Schlüssel nötig.'
              : 'Öffnen Sie dort „Empfangen“, klicken Sie unter **Zahlungsdateien** auf **Öffnen** und wählen Sie die Datei: Die Wallet überträgt sie. Jede Epic-Cash-Wallet kann das; es ist kein Schlüssel nötig.',
          'Zurück hier steht bei der Zahlung **Wird anderswo übertragen**, danach **Wird bestätigt**, sobald die Wallet sie nach dem Verlassen von „Notaus“ in der Blockchain sieht.',
        ]),
        HelpBlock.p('Dienste, die ein Modus abschaltet, erscheinen grau als **Aus (Nur Node)**: Das ist der Modus, kein Fehler. Beim Wechsel wird nichts storniert; eine Zahlung, die über Epicbox auf den Empfänger wartet, läuft weiter, sobald der Modus Epicbox wieder verbinden lässt.'),
        HelpBlock.p('**Node automatisch wechseln** ist standardmäßig an. Antwortet der gewählte Node nicht mehr oder fällt er zurück, wechselt die Wallet zum besten funktionierenden Node der Liste, nur für diese Sitzung: Der gewählte Node bleibt gespeichert, und die Wallet kehrt beim nächsten Start zu ihm zurück oder sobald ein Node von Hand gewählt wird. Antwortet kein Node der Liste, versucht die Wallet es weiter und verbindet sich, sobald einer antwortet. Bei „Nur Node“ und „Notaus“ wechselt sie nie${phone ? '' : ', und auch nie weg von einem Node auf diesem Computer'}${tor ? '; mit „Nur Tor“ wechselt sie nur zu einem Node, der über Tor erreichbar ist' : ''}.'),
      ],
      id: HelpId.modes,
    ),
    HelpTopic(
      'network',
      'Erweitert',
      'Zunächst alles aus. Jeder Schalter blendet einen weiteren Teil der Wallet an der passenden Stelle ein.',
      [
        const HelpBlock.p('**Erweitert** ist eine Seite in den Einstellungen für Teile, die die meisten nie brauchen. Alles darauf ist zunächst aus, damit die Wallet einfach bleibt. Ein Schalter blendet seinen Teil dort ein, wo er hingehört, und **Alles wieder ausblenden** schaltet alle aus.'),
        HelpBlock.ul([
          '**Outputs**: ${phone ? 'die Seite' : 'der Tab'} Outputs mit den Coins, aus denen das Guthaben besteht, und was sich damit tun lässt.',
          '**Technische Details**: Slate-ID, Kernel, Commitments und Blockhöhe bei ${phone ? 'den Details einer Zahlung' : 'einer Transaktion'}. Ohne den Schalter zeigt der Link **Mehr** an einer Transaktion sie einmalig.',
          if (phone)
            '**Zahlungsoptionen**: Strategie, Wechselgeld aufteilen und Zahlungen übertragen, unter $sendPlace: welche Outputs eine Zahlung verbraucht, ob ihr Wechselgeld aufgeteilt wird und wie sie übertragen wird.'
          else
            '**Zahlungsoptionen**: ein ausklappbarer Bereich in „Senden“, in dem eine Zahlung „Kleinste“ oder „Alle“ wählt und ob das Wechselgeld aufgeteilt wird. Unter $sendPlace zeigt er die Vorgaben für beides und **Zahlungen übertragen**.',
          '**Server-Details**: Hosts, Latenz, Version und Blockhöhe in den Listen für Node und Epicbox und auf der Statuskarte.',
          if (phone)
            '**Ab einer Höhe neu prüfen**: lässt „Guthaben neu prüfen“ bei einer Blockhöhe oder einem Datum beginnen statt beim ersten Block. Beim Wiederherstellen steht die Wahl immer offen.'
          else
            '**Ab einer Höhe neu prüfen**: lässt „Guthaben neu prüfen“ auch unbestätigte Transaktionen verwerfen. Beim Wiederherstellen steht allen ein Startblock zur Wahl.',
          if (phone) '**Direkt · Dateiübertragung**: Dateiübertragung unter $payPlace, um mit einer Datei zu bezahlen oder bezahlt zu werden, die Sie selbst weitergeben.',
          if (!phone) '**Lokaler Node**: lässt diesen Computer einen eigenen Node betreiben, unter $nodePlace.',
          if (!phone) '**Protokolle**: die Gruppe Protokolle unter $filesPlace, um den Protokollordner zu öffnen oder die Protokolle zu löschen. „Problem melden“ hängt das Protokoll in jedem Fall an.',
          '**Kopplung**: für jede Wallet an, daher gibt es hier keinen Schalter. Siehe „Was Kopplung ist“.',
          '**Rechnungen**: hier gibt es keinen Schalter. Jeder gekoppelte Kontakt hat seinen eigenen Schalter **Rechnungen erlauben**. Siehe „Rechnungen von gekoppelten Kontakten“.',
          '**Verknüpfte Geräte**: für jede Wallet an, daher gibt es hier keinen Schalter. Die Funktion ist weiterhin als Experiment markiert. Siehe „So funktionieren verknüpfte Geräte“.',
        ]),
        HelpBlock.p('**Bestätigungen** legt fest, wie viele Blöcke eine empfangene Zahlung wartet, bevor ihre Outputs verfügbar sind: standardmäßig $defaultMinimumConfirmations, jeder Wert von $minMinimumConfirmations bis $maxMinimumConfirmations. Weniger Bestätigungen sind schneller, aber weniger sicher.${phone ? '' : ' Sie werden unter $payPlace eingestellt.'}'),
        HelpBlock.p(phone ? 'Der Verbindungsmodus und **Node automatisch wechseln** stehen unter $netPlace: siehe „Verbindungsmodi“.' : 'Der Verbindungsmodus steht unter $netPlace: siehe „Verbindungsmodi“. **Node automatisch wechseln** steht unter $nodePlace.'),
      ],
      id: HelpId.advanced,
    ),
    HelpTopic(
      'trouble',
      'Fehlerbehebung',
      phone
          ? 'Meist ist ein Node noch nicht synchronisiert oder ein Empfänger hat noch nicht geantwortet.'
          : 'Meist ist ein Node noch nicht synchronisiert, ein Empfänger hat noch nicht geantwortet, oder ein Port ist belegt.',
      [
        if (phone)
          const HelpBlock.p('**„Node: Synchronisierung“ oder „Das Netzwerk ist gerade nicht erreichbar.“** Senden braucht einen Node, der antwortet und aufgeholt hat. Drücken Sie bei Senden auf **Wiederholen**, warten Sie kurz oder tippen Sie im Tab Wallet auf das Node-Symbol und wählen Sie einen anderen Node.')
        else
          const HelpBlock.p('**„Node nicht synchronisiert“: Senden nicht möglich.** Senden ist möglich, sobald der Node aufgeholt hat. Warten Sie kurz oder wählen Sie unter [[Einstellungen › Node|Settings › Node]] einen anderen Node.'),
        if (phone)
          const HelpBlock.p('**„… antwortet nicht. Die Wallet versucht es weiter.“** Die Wallet erreicht ihren Epicbox-Server nicht. Warten Sie einen Moment; bleibt es so, prüfen Sie die Verbindung oder tippen Sie im Tab Wallet auf das Epicbox-Symbol und wählen Sie einen anderen Server. In der Zwischenzeit funktioniert Direkt · Dateiübertragung.')
        else
          HelpBlock.p('**„… antwortet nicht. Die Wallet versucht es weiter.“** Die Wallet erreicht ihren Epicbox-Server nicht. Warten Sie einen Moment; bleibt es so, prüfen Sie die Verbindung oder wählen Sie unter $epicboxPlace einen anderen Server. In der Zwischenzeit funktioniert Direkt · Dateiübertragung.'),
        HelpBlock.p('**„Dieses Netzwerk blockiert …“** Das Netzwerk, das Sie gerade nutzen, lässt die Wallet ihren Epicbox-Server nicht erreichen. Ein anderes Netzwerk${tor ? ' oder **Tor einschalten**' : ''} hilft. Die Adresse bleibt gleich.'),
        HelpBlock.p('**Eine Zahlung zeigt „Wartet auf Empfänger“.** Die Wallet des Empfängers hat noch nicht geantwortet. Bitten Sie den Empfänger, sie zu öffnen. Geschieht das nie, stornieren Sie die Zahlung unter $cancelPlace, um die Coins freizugeben.'),
        if (phone)
          const HelpBlock.p('**Eine Zahlung ist nicht angekommen.** Prüfen Sie die Statussymbole im Tab Wallet: Node synchronisiert, Epicbox verbunden. Nach einem Wechsel des Epicbox-Servers braucht der Absender die neue Adresse. Außerdem muss die Wallet des Absenders die Transaktion abschließen; danach wartet sie auf ihre Bestätigungen.')
        else
          const HelpBlock.p('**Eine Zahlung ist nicht angekommen.** Prüfen Sie die Statusleiste: **Node** synchronisiert, **Epicbox** verbunden. Nach einem Wechsel des Epicbox-Servers braucht der Absender die neue Adresse. Außerdem muss die Wallet des Absenders die Transaktion abschließen; danach wartet sie auf ihre Bestätigungen.'),
        if (phone && tor)
          const HelpBlock.p('**Tor zeigt „Nicht verbunden“.** Tor konnte sein Netzwerk nicht erreichen. Drücken Sie bei Empfangen oder Senden auf **Wiederholen** oder wählen Sie einen anderen Modus unter [[Einstellungen › Netzwerk & Datenschutz|Settings › Network & privacy]]; in der Zwischenzeit geht nichts hinaus.'),
        if (!phone) ...[
          HelpBlock.p('**„Port ${appConfig.httpListenPort} wird von einem anderen Programm genutzt“.** Ein anderes Programm, oft eine andere Epic-Wallet, nutzt den Port für Link · HTTP-Zahlungen. Schließen Sie es und drücken Sie dann unter Empfangen auf „Erneut versuchen“. ${tor ? 'Epicbox, Link · Tor und Direkt · Dateiübertragung funktionieren' : 'Epicbox und Direkt · Dateiübertragung funktionieren'} in der Zwischenzeit weiter.'),
          const HelpBlock.p('**„Ein anderes Epic-Programm nutzt diesen Ordner“.** Eine andere Epic-Wallet oder ein Node hat dieselben Dateien geöffnet. Schließen Sie sie und versuchen Sie es erneut.'),
        ],
        if (phone)
          const HelpBlock.p('**PIN vergessen.** Löschen Sie die Wallet auf dem Entsperrbildschirm und stellen Sie sie mit ihrer Wiederherstellungsphrase und einer neuen PIN wieder her. Ohne die Phrase lassen sich die EPIC nicht zurückholen.')
        else
          const HelpBlock.p('**„Falsches Passwort“.** Prüfen Sie die Feststelltaste und das Tastaturlayout. Passwort vergessen: Stellen Sie die Wallet mit ihrer Wiederherstellungsphrase wieder her und wählen Sie ein neues.'),
        HelpBlock.p(tor
            ? '**Eine Aktion ist ausgegraut und nennt einen Modus oder „Warten auf Tor“.** „Nur Tor“, „Nur Node“ oder „Notaus“ ist unter $netPlace an. Stellen Sie dort den Modus auf „Alle Verbindungen“ zurück oder warten Sie, bis Tor verbunden ist.'
            : '**Eine Aktion ist ausgegraut und nennt einen Modus.** „Nur Node“ oder „Notaus“ ist unter $netPlace an. Stellen Sie dort den Modus auf „Alle Verbindungen“ zurück.'),
        HelpBlock.p('**Das Guthaben sieht falsch aus.** Starten Sie $recheckPlace.'),
      ],
      id: HelpId.trouble,
    ),
    const HelpTopic(
      'trouble',
      'Zahlungen von einem anderen Gerät',
      'Eine Zahlung, die dieses Gerät nicht selbst gemacht oder empfangen hat: Ein anderes Gerät hat diese Wallet.',
      [
        HelpBlock.p('Eine Zeile **Von einem anderen Gerät gesendet** oder **Auf einem anderen Gerät empfangen** ist eine Zahlung, die auf einem anderen Gerät mit dieser Wallet gemacht oder empfangen wurde, zum Beispiel auf einem Telefon oder einem zweiten Computer, auf dem diese Wallet wiederhergestellt wurde. Dieses Gerät führt sie auf, weil das Netzwerk die Coins als ausgegeben oder empfangen zeigt.'),
        HelpBlock.p('Hier ist nur der Betrag bekannt. Bei einer gesendeten Zahlung enthält der Betrag die Gebühr. Wer bezahlt wurde, weiß nur das Gerät, das sie gesendet hat. Verknüpfen Sie die beiden Geräte, damit jedes die Zahlungen des anderen mit ihren Details sieht: siehe „So funktionieren verknüpfte Geräte“.'),
        HelpBlock.p('**Hat kein anderes Gerät diese Wallet?** Prüfen Sie zuerst mit einem anderen Node: Wechseln Sie den Node und nutzen Sie „Guthaben neu prüfen“. Ein Node, der Coins in seinen Antworten auslässt, kann sie ausgegeben aussehen lassen. Erscheint die Zahlung weiterhin, kennt vielleicht jemand anderes die Wiederherstellungsphrase: Bringen Sie die EPIC in eine neue Wallet mit neuer Wiederherstellungsphrase.'),
        HelpBlock.h('Für Fortgeschrittene', anchor: ''),
        HelpBlock.p('Die Wallet findet diese Zahlungen, indem sie ihre Coins mit der Blockchain abgleicht. Der Betrag ist, was diese Wallet nach Abzug des zurückgekommenen Wechselgelds verlassen hat, oder was angekommen ist.'),
        HelpBlock.p('**Ein Versand, der mit „Der Node zeigt diese Coins schon als ausgegeben, und dieses Gerät hat sie nicht ausgegeben. Wahrscheinlich hat das ein anderes Gerät mit dieser Wallet getan.“ scheitert**, wurde freigegeben. Die Wallet aktualisiert sich; senden Sie erneut, wenn das Guthaben stimmt.'),
      ],
      id: HelpId.otherWallet,
    ),
    HelpTopic(
      'trouble',
      'Eine Zahlung stornieren',
      'Wann Stornieren sicher ist, wann nicht, und was mit den Coins geschieht.',
      [
        const HelpBlock.p('Stornieren stoppt eine Zahlung, die noch nicht ausgeführt wurde. Ob es sicher ist, hängt von einer Sache ab: ob die andere Seite schon alles hat, um die Zahlung abzuschließen. Wenn nicht, ist Stornieren sicher: Die Zahlung kann ohne diese Wallet nicht ausgeführt werden, und Stornieren ist kostenlos. Wenn doch, könnte die andere Seite die Zahlung noch abschließen, und Stornieren heißt dann, die Coins an diese Wallet zurückzuholen.'),
        const HelpBlock.h('Coins zurückholen', anchor: HelpAnchor.recover),
        const HelpBlock.p('**Coins zurückholen** schickt die Coins der Zahlung gegen die normale Netzwerkgebühr an diese Wallet zurück. Sobald das Netzwerk das bestätigt, kann die alte Zahlung nie mehr ausgeführt werden. Bis dahin könnte die andere Seite die Zahlung noch abschließen; dann erscheint sie als bezahlt.'),
        const HelpBlock.h('Senden', anchor: HelpAnchor.sending),
        const HelpBlock.p('Eine von dieser Wallet gesendete Zahlung wartet zuerst auf die Antwort der anderen Seite. Solange sie wartet, ist Stornieren sicher: Ohne diese Wallet kann nichts ausgeführt werden, und die Coins sind sofort wieder frei. Keine Gebühr. Die andere Wallet zeigt die Zahlung vielleicht noch als wartend, kann sie aber nicht abschließen.'),
        HelpBlock.p('Sobald die Antwort da ist, schließt diese Wallet die Zahlung ab und überträgt sie in einem Schritt. Eine Zahlung, die das Netzwerk erreicht hat, lässt sich nicht stornieren, rückgängig machen oder erstatten; nur der Empfänger kann sie zurückzahlen. Nimmt das Netzwerk sie nicht an, ist die Zahlung trotzdem vollständig und könnte später noch ausgeführt werden. ${phone ? 'Nach etwa einem Tag bietet die Wallet „Coins zurückholen“ an: Damit gehen die Coins gegen die normale Netzwerkgebühr an diese Wallet zurück.' : 'Die Wallet bietet an, sie erneut zu übertragen oder zu stornieren. Dieses Stornieren prüft zuerst das Netzwerk und lehnt ab, wenn das Netzwerk die Zahlung schon hat. Sonst bietet es „Coins zurückholen“ an: Damit gehen die Coins gegen die normale Netzwerkgebühr an diese Wallet zurück.'}'),
        const HelpBlock.p('Eine Zahlung, die niemand beantwortet, storniert sich nach etwa 7 Tagen (10.080 Blöcken) von selbst, und die Coins sind wieder frei. Das gilt für Epicbox-, Link- und Direkt-Zahlungen gleichermaßen: Stornieren ist sicher, bis die Antwort der anderen Seite in dieser Wallet ist.'),
        HelpBlock.p('**Eine Zahlung scheint festzuhängen.** Meist ist die andere Wallet offline. Warten Sie, oder stornieren Sie die Zahlung unter $cancelPlace und senden Sie sie neu. Eine stornierte Zahlung kann später nicht mehr ausgeführt werden.'),
        const HelpBlock.h('Empfangen', anchor: HelpAnchor.receiving),
        const HelpBlock.p('Kommt eine Zahlung an, antwortet diese Wallet sofort, und keine ihrer Coins werden gesperrt. Von da an schließt die Wallet des Absenders die Zahlung ab und überträgt sie. Stornieren ist 15 Minuten lang nicht verfügbar, und länger, solange der Absender meldet, dass er sie übertragen hat.'),
        const HelpBlock.p('Danach räumt Stornieren eine Zahlung ab, die der Absender nie übertragen hat. Es ist nicht sicher: Die Wallet prüft zuerst das Netzwerk und lehnt ab, wenn die Zahlung schon dort ist. Eine stornierte Zahlung bleibt im Blick. Überträgt der Absender sie später doch, kommt sie trotzdem an und erscheint als empfangen.'),
        const HelpBlock.h('Rechnungen', anchor: HelpAnchor.requests),
        const HelpBlock.p('Eine von dieser Wallet gesendete Rechnung hält keine Coins, bis sie bezahlt ist. Bis dahin lässt sie sich jederzeit zurückziehen: Der Zahler kann sie dann nicht mehr bezahlen, und keine Coins bewegen sich. Eine Rechnung, die niemand bezahlt, läuft nach 24 Stunden ab. Eine als QR-Code gezeigte Rechnung kann einmal bezahlt werden; ein zweiter Scan wird abgelehnt, es wird also nichts doppelt bezahlt.'),
        const HelpBlock.p('Eine von dieser Wallet bezahlte Rechnung ist umgekehrt: Die andere Seite hat schon alles, um die Zahlung abzuschließen. Stornieren erscheint, wenn die Zeit der Rechnung abläuft, etwa einen Tag nach dem Bezahlen, oder früher, wenn die andere Seite sie zurückzieht. Stornieren heißt hier „Coins zurückholen“: Die Coins gehen gegen die normale Netzwerkgebühr an diese Wallet zurück, damit die alte Zahlung nicht mehr ausgeführt werden kann. Antwortet das Netzwerk nicht, versucht es die Wallet erneut, solange sie geöffnet ist; lehnt das Netzwerk es ab, lässt sich „Coins zurückholen“ erneut versuchen. Bis dahin könnte die andere Seite die Zahlung noch abschließen, und dann erscheint sie als bezahlt.'),
      ],
      id: HelpId.cancel,
    ),
    if (!phone)
      const HelpTopic(
        'maintenance',
        'Alte Wallet-Ordner aufräumen',
        '„Aus der Liste entfernen“ lässt den Ordner der Wallet auf der Festplatte. Gelöscht wird er von Hand, mit notierter Wiederherstellungsphrase oder bei leerer Wallet.',
        [
          HelpBlock.ul([
            '**Aus der Liste entfernen** unter [[Einstellungen › Wallets|Settings › Wallets]] nimmt eine Wallet aus der Liste. Ihr Ordner bleibt auf der Festplatte, und die Seite bietet sie unter **Aus der Liste entfernt** wieder an.',
            '**Wer einen Wallet-Ordner ohne seine Wiederherstellungsphrase löscht, verliert die EPIC darin.** Löschen Sie nur eine Wallet, deren Phrase notiert ist, oder eine, die leer ist und nicht mehr gebraucht wird.',
            'Die Ordner liegen unter **wallets** im Datenordner (**Ordner öffnen** neben [[Einstellungen › Dateien & Protokolle › App-Dateien|Settings › Files & logs › App files]]), einer je Wallet, benannt nach ihrer Kennung; **WALLET.txt** darin nennt den Namen der Wallet. Löschen Sie bei geschlossener BT Wallet nur diesen einen Kennungsordner und lassen Sie alles andere, wie es ist.',
          ]),
        ],
        id: HelpId.cleanup,
      ),
    HelpTopic(
      phone ? 'network' : 'maintenance',
      phone ? 'Serverlisten' : 'Die Einstellungsdatei',
      phone ? 'Welchen Node und Epicbox-Server die Wallet nutzt.' : 'Eine Datei enthält die Node- und Epicbox-Listen. Ein Fehler darin kostet nie die letzten guten Einstellungen.',
      [
        if (phone) ...[
          HelpBlock.p(
            'Die Node- und Epicbox-Listen ändern Sie unter $nodePlace und $epicboxPlace.',
          ),
          HelpBlock.ul([
            '**Der erste Server jeder Liste ist der verwendete.** Wählen Sie einen Server, rückt er nach oben; eine neue Reihenfolge ändert den verwendeten. Antwortet der erste Node nicht, wird der nächste versucht.',
            '**Der erste Epicbox-Server steht in der Epicbox-Adresse jeder Wallet.** Rückt ein anderer nach oben, bekommt jede Wallet eine neue Adresse; Zahlungen an eine alte Adresse kommen nicht an.',
          ]),
        ] else ...[
          HelpBlock.p(
            'Die Datei **settings.toml** enthält die Node- und Epicbox-Listen und drei Schalter: Serverstatus, Update-Prüfung und Preise. Alles andere kommt mit der App. Sie liegt im Datenordner: **~/.epic_cash_desktop/settings.toml** unter Linux und macOS, **%USERPROFILE%\\.epic_cash_desktop\\settings.toml** unter Windows (**Ordner öffnen** neben [[Einstellungen › Dateien & Protokolle › App-Dateien|Settings › Files & logs › App files]]).',
          ),
          HelpBlock.ul([
            'Eine Änderung in der App wird sofort in die Datei geschrieben. Eine Änderung, die in der Datei gespeichert wird, gilt schon bei laufender App.',
            '**Der erste Server jeder Liste ist der verwendete.** Wählen Sie einen Server, rückt er nach oben; eine neue Reihenfolge ändert den verwendeten. Antwortet der erste Node nicht, wird der nächste versucht.',
            '**Der erste Epicbox-Server steht in der Epicbox-Adresse jeder Wallet.** Rückt ein anderer nach oben, bekommt jede Wallet eine neue Adresse; Zahlungen an eine alte Adresse kommen nicht an.',
            '**Ein Fehler in der Datei:** Die letzten guten Einstellungen bleiben in Gebrauch, ein Hinweis nennt die Zeile, und eine fehlerhafte Datei wird nie überschrieben.',
            'Eine Datei mit Fehlern lässt die App, wie sie ist, und zeigt die Zeile, die zu korrigieren ist.',
            'Eine gelöschte Datei wird neu geschrieben.',
          ]),
        ],
      ],
      id: HelpId.settingsFile,
    ),
    ...deviceHelpTopics('de'),
  ];
}
