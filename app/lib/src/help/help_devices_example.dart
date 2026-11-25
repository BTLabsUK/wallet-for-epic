// SPDX-License-Identifier: Apache-2.0
/// Help › Example: savings and spending, in the app's six languages: one wallet linked between a
/// computer and a phone, another kept on the computer only. The phone and the desktop draw the
/// picture of the two devices (`ui/devices/link_example.dart`) between the answer and the body;
/// it follows How linked devices work in [deviceHelpTopics].
library;

import 'help_content.dart';

/// The example topic in [lang] (`en`, `de`, `pl`, `ru`, `zh`, `th`).
HelpTopic linkExampleTopic(String lang) {
  final (title, lines) = switch (lang) {
    'de' => (
      'Beispiel: Sparen und Ausgaben',
      [
        'Bewahren Sie das Ersparte auf dem Computer zu Hause auf. Tragen Sie auf dem Smartphone nur Geld für Ausgaben bei sich.',
        'Der Computer hat zwei Wallets, Sparen und Ausgaben. Das Smartphone hat nur Ausgaben, verknüpft mit dem Computer.',
        'Eine Zahlung vom Smartphone erscheint auch auf dem Computer, markiert als **Gesendet von Smartphone**, sobald die Wallet dort das nächste Mal geöffnet ist.',
        'Sparen ist eine eigene Wallet, nur auf dem Computer. Das Smartphone zeigt sie nicht und kann nicht aus ihr zahlen.',
        'Jede Wallet kann mit einem anderen Gerät verknüpft werden.',
      ],
    ),
    'pl' => (
      'Przykład: oszczędności i wydatki',
      [
        'Oszczędności trzymaj na komputerze w domu. Na telefonie noś tylko pieniądze na wydatki.',
        'Komputer ma dwa portfele, Oszczędności i Wydatki. Telefon ma tylko Wydatki, połączony z komputerem.',
        'Płatność z telefonu pojawia się też na komputerze, oznaczona jako **Wysłano z: Telefon**, gdy portfel zostanie tam następnym razem otwarty.',
        'Oszczędności to osobny portfel, tylko na komputerze. Telefon go nie pokazuje i nie może z niego płacić.',
        'Każdy portfel można połączyć z jednym innym urządzeniem.',
      ],
    ),
    'ru' => (
      'Пример: сбережения и расходы',
      [
        'Храните сбережения на домашнем компьютере. На телефоне носите только деньги на расходы.',
        'На компьютере два кошелька, «Сбережения» и «Расходы». На телефоне только «Расходы», связанный с компьютером.',
        'Платёж с телефона появляется и на компьютере, с пометкой **Отправлено с устройства Телефон**, когда кошелёк там в следующий раз открыт.',
        '«Сбережения» — отдельный кошелёк, только на компьютере. Телефон его не показывает и не может с него платить.',
        'Каждый кошелёк можно связать с одним другим устройством.',
      ],
    ),
    'zh' => (
      '示例：储蓄和日常开销',
      [
        '把储蓄放在家里的电脑上。手机上只带日常开销的钱。',
        '电脑上有两个钱包：储蓄和日常开销。手机上只有日常开销，与电脑关联。',
        '在手机上付的款也会显示在电脑上，标为**从 手机 发送**，在下次打开那里的钱包时显示。',
        '储蓄是一个单独的钱包，只在电脑上。手机不显示它，也不能用它付款。',
        '每个钱包可以与另一台设备关联。',
      ],
    ),
    'th' => (
      'ตัวอย่าง: เงินออมและเงินใช้จ่าย',
      [
        'เก็บเงินออมไว้ในคอมพิวเตอร์ที่บ้าน พกเฉพาะเงินใช้จ่ายไว้ในโทรศัพท์',
        'คอมพิวเตอร์มีวอลเล็ตสองอัน คือ เงินออม และ เงินใช้จ่าย โทรศัพท์มีเพียง เงินใช้จ่าย ซึ่งเชื่อมโยงกับคอมพิวเตอร์',
        'การชำระเงินที่ทำบนโทรศัพท์จะแสดงบนคอมพิวเตอร์ด้วย โดยมีป้าย **ส่งจาก โทรศัพท์** เมื่อเปิดวอลเล็ตที่นั่นครั้งถัดไป',
        'เงินออม เป็นวอลเล็ตแยกต่างหาก อยู่บนคอมพิวเตอร์เท่านั้น โทรศัพท์ไม่แสดงวอลเล็ตนี้และชำระเงินจากวอลเล็ตนี้ไม่ได้',
        'แต่ละวอลเล็ตเชื่อมโยงกับอุปกรณ์อื่นได้หนึ่งเครื่อง',
      ],
    ),
    _ => (
      'Example: savings and spending',
      [
        'Keep savings on the computer at home. Carry only spending money on the phone.',
        'The computer has two wallets, Savings and Spending. The phone has only Spending, linked to the computer.',
        'A payment made on the phone shows on the computer too, marked **Sent from Phone**, the next time the wallet is open there.',
        'Savings is a separate wallet, on the computer only. The phone does not show it and cannot pay from it.',
        'Each wallet can be linked to one other device.',
      ],
    ),
  };
  return HelpTopic('how', title, lines.first, [for (final p in lines.skip(1)) HelpBlock.p(p)], id: HelpId.linkExample);
}

/// The place the desktop's entry links to under its body, in [lang]; the same words as the
/// other linked devices topics use.
String linkExamplePlace(String lang) => switch (lang) {
  'de' => '[[Einstellungen › Verknüpfte Geräte|Settings › Linked devices]]',
  'pl' => '[[Ustawienia › Połączone urządzenia|Settings › Linked devices]]',
  'ru' => '[[Настройки › Связанные устройства|Settings › Linked devices]]',
  'zh' => '[[设置 › 关联设备|Settings › Linked devices]]',
  'th' => '[[การตั้งค่า › อุปกรณ์ที่เชื่อมโยง|Settings › Linked devices]]',
  _ => '[[Settings › Linked devices]]',
};
