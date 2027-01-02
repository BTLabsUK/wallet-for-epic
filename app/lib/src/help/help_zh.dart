// SPDX-License-Identifier: Apache-2.0
/// Chinese help: the topics and sections of help_content.dart in Chinese, by the same ids. A topic or
/// section missing here shows in English.
library;

import 'help_content.dart';
import 'help_devices.dart';
import '../models.dart' show defaultMinimumConfirmations, maxMinimumConfirmations, minMinimumConfirmations;
import '../settings_file/host_settings.dart' show appConfig, hostSettings;

const List<HelpSection> helpSectionsZh = [
  (id: 'start', title: '入门', lede: '接收、发送，以及用文件付款。', art: 'help-start'),
  (id: 'how', title: 'Epic Cash 如何运作', lede: '双方钱包共同参与。确认、隐私、找零和手续费。', art: 'help-how'),
  (id: 'safety', title: '保护钱包安全', lede: '助记词既是备份，也是密钥。', art: 'help-safety'),
  (id: 'network', title: '节点与 Epicbox', lede: '钱包连接到什么，以及 Tor。', art: 'help-network'),
  (id: 'trouble', title: '出现问题时', lede: '常见原因及处理方法。', art: 'help-trouble'),
  (id: 'maintenance', title: '维护', lede: '磁盘上旧的钱包文件夹，以及设置文件。', art: 'help-maintenance'),
];

List<HelpTopic> helpTopicsZh(int confirmations, {required HelpPlatform platform, bool tor = true}) {
  final phone = platform == HelpPlatform.phone;
  // The words that differ between a computer and a phone.
  final device = phone ? '这台设备' : '这台电脑';
  final secret = phone ? '你的 PIN 码或密码短语' : '钱包密码';
  final nodePlace = phone ? '[[设置 › 网络与隐私 › 节点|Settings › Network & privacy › Node]]' : '[[设置 › 节点|Settings › Node]]';
  final epicboxPlace = phone ? '[[设置 › 网络与隐私 › 旧版 Epicbox|Settings › Network & privacy › Legacy Epicbox]]' : '[[设置 › 交易 › 旧版 Epicbox 地址|Settings › Transactions › Legacy Epicbox address]]';
  final torPlace = phone ? '[[设置 › 网络与隐私 › 仅 Tor|Settings › Network & privacy › Tor only]]' : '[[设置 › 网络与隐私 › 仅 Tor|Settings › Network & privacy › Tor only]]';
  final netPlace = '[[设置 › 网络与隐私|Settings › Network & privacy]]';
  final cancelPlace = '[[活动|Activity]]（打开该付款，然后点 **取消付款**）';
  final historyBackupPlace = phone
      ? '[[设置 › 此钱包 › 导出钱包数据|Settings › This wallet › Export wallet data]]'
      : '[[设置 › 钱包 › 导出钱包数据|Settings › Wallet › Export wallet data]]';
  final restorePlace = phone
      ? '**用助记词恢复**（在首屏或[[设置 › 此钱包|Settings › This wallet]]中）'
      : '**用助记词恢复**（在首屏、“解锁 › 添加钱包”或[[设置 › 钱包列表|Settings › Wallets]]中）';
  final recheckPlace = phone ? '[[设置 › 此钱包 › 重新核对余额|Settings › This wallet › Recheck balance]]' : '[[设置 › 钱包 › 重新核对余额|Settings › Wallet › Recheck balance]]';
  final payPlace = '[[设置 › 交易|Settings › Transactions]]';
  final sendPlace = phone ? '[[设置 › 付款|Settings › Payments]]' : '[[设置 › 交易 › 发送|Settings › Transactions › Sending]]';
  final filesPlace = '[[设置 › 文件与日志|Settings › Files & logs]]';
  final phrasePlace = phone ? '[[设置 › 安全 › 备份助记词|Settings › Security › Back up recovery phrase]]' : '[[设置 › 安全 › 助记词|Settings › Security › Recovery phrase]]';
  return <HelpTopic>[
    if (!phone)
      HelpTopic(
        'start',
        '首页',
        '余额、发送／接收／扫描按钮、进行中的付款和最近活动。',
        [
          const HelpBlock.ul([
            '**余额**：这个钱包持有的金额。下方是现在可花费的金额，以及仍在途中的部分：确认中、等待发送方、锁定在正在发送的付款中。标题栏中的 **隐藏金额** 会隐藏所有金额。',
            '**发送**、**接收** 和 **扫描**：三种开始方式。扫描用摄像头读取二维码，或接受粘贴的代码。',
            '**余额下方的输入框**可用一行写下付款，例如**给 Anna 发 5 用于午餐**或**向 Anna 请求 5**。只输入名称、金额、地址或粘贴代码也可以。按 Enter 打开已填好的发送页或请求页；输入框本身不会发送任何款项。Ctrl K 跳到这里。',
            '**进行中**：正在进行的付款，每笔都显示其步骤，从开始到完成。',
            '**最近活动**：最新的付款；**查看全部** 打开“活动”标签页。',
          ]),
          const HelpBlock.p('余额旁的刷新会再次询问节点。余额需要已同步的节点；节点同步期间，发送会等待。'),
        ],
        id: HelpId.home,
      ),
    HelpTopic(
      'start',
      '接收 EPIC',
      '打开“接收”，复制 epic1 地址并发给付款方。付款会自动到账。',
      [
        const HelpBlock.p('epic1 地址是“接收”最先显示的代码，以 **epic1** 开头。它可以放心分享。'),
        const HelpBlock.ol(['打开[[接收|Receive]]。', '复制 epic1 地址发给付款方，或让付款方扫描它的二维码。', '付款会自动出现在“活动”中。']),
        if (phone)
          const HelpBlock.p('应用打开且节点已同步时才能接收。应用关闭期间发来的付款会在服务器上的信箱中等待，并在下次解锁时到账。')
        else
          const HelpBlock.p('解锁后，节点同步完成即自动开始接收。钱包关闭期间发来的付款会在服务器上的信箱中等待，并在下次解锁时到账。'),
        HelpBlock.p('**旧版 Epicbox 地址** 用于钱包无法向 epic1 地址付款的付款方。它是一串长代码，以 **@** 和 Epicbox 服务器名称结尾，例如 **…@${hostSettings.epicboxUse}**。${phone ? '“接收”在 epic1 地址下方一行显示它' : '“接收”在 **其他接收方式** 下显示它'}，前提是它的开关已打开（见“付款方式与发送默认设置”）。关闭 epic1 后，“接收”会改为显示 Epicbox 地址。恢复钱包时，选择旧地址末尾的服务器，即可保留该地址。'),
        HelpBlock.p('新付款在发送方钱包完成它之前显示 **等待发送方**，之后显示 **确认中**。经过 $confirmations 个确认后即可花费。'),
        if (!phone) ...[
          HelpBlock.p('地址旁边的**其他接收方式**包含链接方式。通过链接，发送方的钱包直接向这个钱包付款，中间没有服务器，但只在这个钱包打开时可用。那里的**设置**会打开$payPlace。'),
          HelpBlock.ul([
            '**链接 · HTTP**${tor ? ' 在 Tor 关闭时显示' : ''}。关闭时，它是一行，带一个用来开启的开关。开启时，它分为两部分，各有一个开关。**本地网络**开启或关闭接收，并显示地址。**互联网**让互联网上的钱包也能付款；为此，路由器必须把那里写明的端口转发到这台电脑。',
            if (tor) '**链接 · Tor** 在$payPlace中它的开关开启时显示：一个以 **.onion** 结尾的 Tor 地址，其他钱包经由 Tor 访问它。',
          ]),
        ],
      ],
      id: HelpId.receive,
    ),
    HelpTopic(
      'start',
      '向他人发送',
      '打开“发送”，粘贴接收方的 epic1 地址，输入金额，核对手续费后发送。',
      [
        HelpBlock.ol(['打开[[发送|Send]]，粘贴接收方的地址，或选择一个联系人。', '输入金额。发送前会显示手续费。', phone ? '点 **继续**，检查无误后点 **发送 … EPIC**。' : '点 **确认**。**确认并发送** 会显示这笔付款：输入钱包密码，然后点 **发送 … EPIC**。']),
        const HelpBlock.p('接收方的 epic1 地址以 **epic1** 开头，接收方在“接收”中最先看到它。如果接收方的钱包无法通过 epic1 地址收款，接收方会改为提供 **旧版 Epicbox 地址**：一串长代码，以 **@** 和 Epicbox 服务器名称结尾。向它发送需要打开“旧版 Epicbox 地址”开关（见“付款方式与发送默认设置”）。'),
        const HelpBlock.p('已配对的联系人在“发送”中有两个选项，详见“配对后的付款”；用配对选项付款会被密封。其他联系人则按为其保存的 epic1 或 Epicbox 地址收款。'),
        const HelpBlock.p('之后需要接收方的钱包回复（见“为什么一笔付款需要双方钱包？”）。付款会在信箱中或 Epicbox 服务器上等待，直到该钱包打开。在此期间，所用的币会被锁定。'),
        HelpBlock.p('收到回复后，钱包会自动完成付款并广播到网络。经过 $confirmations 个确认后付款即为最终。'),
        HelpBlock.p('**没有回复？** 状态会显示 **等待接收方**。请接收方打开钱包。如果一直没有回复，请在 $cancelPlace 取消付款以解锁币。无人回复的付款会在大约 7 天后自动取消。'),
        if (phone)
          HelpBlock.p('发送需要已同步的节点。epic1 地址还需要信箱服务器有响应，旧版 Epicbox 地址则需要 Epicbox 服务器有响应；链接地址（${tor ? 'http 或 .onion' : 'http'}）需要接收方的钱包在那一刻处于打开且可访问的状态。')
        else
          HelpBlock.p('发送需要已同步的节点。epic1 地址还需要信箱服务器有响应，旧版 Epicbox 地址则需要开启 Epicbox 接收；链接地址（${tor ? 'http 或 .onion' : 'http'}）需要接收方的钱包在那一刻处于打开且可访问的状态。'),
      ],
      id: HelpId.send,
    ),
    HelpTopic(
      'start',
      '用文件发送',
      '手动方式：保存付款文件，交给接收方，然后打开发回的回复文件。',
      [
        const HelpBlock.p('直接 · 文件传输完成的握手与 Epicbox 相同，只是消息由人工传递，例如通过聊天或 U 盘。它不依赖 Epicbox，也不需要双方钱包同时在线。'),
        if (phone)
          const HelpBlock.ol(['**发送方：** 在“发送”中选择 **直接 · 文件传输**，输入金额并分享文件（以 .tx 结尾）。从此刻起币被锁定。', '**接收方：** 在[[接收 › 直接 · 文件|Receive › Direct · File]]中打开该文件。钱包签名后分享一个回复文件（以 .response 结尾），用来发回。', '**发送方：** 在[[接收 › 直接 · 文件|Receive › Direct · File]]中打开回复文件。钱包完成付款并广播。'])
        else
          const HelpBlock.ol(['**发送方：** 在[[发送|Send]]的“接收方”下选择 **用文件付款**（或在接收页点 **创建付款文件**），输入金额并保存文件（以 .tx 结尾）。从此刻起币被锁定。', '**接收方：** 在[[接收|Receive]]的 **付款文件** 下点 **打开** 并选择该文件。钱包签名后保存一个回复文件（以 .response 结尾），用来发回。', '**发送方：** 以同样方式打开回复文件。在 **完成付款** 中也可以扫描二维码或粘贴文本。钱包完成付款并广播。']),
        HelpBlock.p('其他 Epic Cash 钱包对这些步骤有各自的叫法。如果一直收不到回复文件，请在 $cancelPlace 取消付款以解锁币。'),
      ],
      id: HelpId.file,
    ),
    const HelpTopic(
      'start',
      '文件名',
      '如何从文件名区分付款文件和它的回复。',
      [
        HelpBlock.p('钱包保存的每个文件都有一个能在文件夹列表中看出用途的名字，例如 26-12-01-ab12cd34-payment.tx。'),
        HelpBlock.ul(['26-12-01：付款或账单创建的日期（年、月、日）。', 'ab12cd34：交易 ID 的开头，历史记录中也会显示。', 'payment、invoice 或 finished：文件的类型（付款、账单、已完成）。已完成的文件是已完成但尚未发布到网络的付款。', '扩展名表示格式。.tx 适用于所有 Epic Cash 钱包。.epictx 是 epic1 付款。.epicsealed 已加密封存，只有已配对的联系人能打开。']),
        HelpBlock.p('**回复。** 回复一个文件时，回复文件使用相同的名字并加上 .response：26-12-01-ab12cd34-payment.tx.response。它紧挨在所回复的文件下方。其他 Epic Cash 钱包也这样命名回复。'),
        HelpBlock.p('**副本。** 如果文件夹中已有同名文件，新文件会加上 -2、-3 等：26-12-01-ab12cd34-payment-2.tx。'),
        HelpBlock.p('**打开文件。** 钱包按内容读取文件，所以改名后的文件仍能打开。旧版本和其他钱包的文件也能打开。'),
      ],
      id: HelpId.fileNames,
    ),
    if (phone)
      const HelpTopic(
        'start',
        '当面付款：直接 · 二维码付款',
        '并排的两台设备用动态二维码付款，两者之间无需连接。',
        [
          HelpBlock.p('付款以动态二维码的形式传递，由另一台设备用摄像头扫描。二维码只给接收方看。'),
          HelpBlock.ol(['**发送方：**在发送页选择**直接 · 二维码付款**，输入金额，点**生成付款二维码**，然后点**显示二维码**。二维码在你点显示之前一直隐藏，倒数 3、2、1，并会在 40 秒后自动隐藏。', '**接收方：**在[[接收 › 直接 · 二维码|Receive › Direct · QR]]点**扫描二维码**，接受付款，然后用同样的方式显示回复。', '**发送方：**点**扫描回复**。钱包会广播付款，进度会在跟踪页显示。']),
          HelpBlock.p('请让二维码保持在取景框内，直到所有段都读完：圆环和计数显示进度。不是付款二维码的码会被忽略，并给出提示。二维码屏幕上禁止截屏。'),
        ],
        id: HelpId.qr,
      ),
    HelpTopic(
      'start',
      '付款方式与发送默认设置',
      '每种方式都是一个开关；旧版 Epicbox 地址默认开启。“发送”页面以默认方式打开。',
      [
        HelpBlock.p('$payPlace页面包含三项内容。'),
        HelpBlock.ul([
          '${phone ? '**付款方式。**' : '**方式。**'} 每种一个开关。**旧版 Epicbox 地址** 默认开启；关闭后，钱包不再接收或发送到旧版 Epicbox 地址，“接收”也会隐藏该地址（发到该地址的付款会在服务器上等待）。联系人、关联设备、epic1 链接和配对使用信箱，仍可使用。${tor ? "**链接 · HTTP**（向网址付款）、**链接 · Tor**（向 .onion 地址付款，以及用${phone ? '这台设备' : '这台电脑'}的 Tor 地址收款）和${phone ? '**直接 · 二维码付款**、' : ''}**直接 · 文件传输**" : "**链接 · HTTP**（向网址付款）${phone ? '、**直接 · 二维码付款**' : ''}和**直接 · 文件传输**"}不需要 Epicbox 服务器。关闭的方式不会出现在“发送”和“接收”中。${phone ? '在手机或平板上，**链接 · HTTP** 没有开关：它只用于发送，发往你粘贴的任何 http(s) 地址。' : ''}',
          if (phone) '**默认方式。** “发送”页面打开时使用的方式。在“发送”中仍可选择其他方式。' else '**默认方式**，在**发送**下：“发送”页面打开时使用的方式。在“发送”中仍可选择其他方式。',
          if (phone) '**发送默认设置。** 一笔发送花掉哪些输出（“最小”或“全部”）、找零是否拆分，以及付款如何广播。只有在“高级”中开启**发送选项**时才会显示。' else '**发送策略**、**拆分找零**和**广播付款**，在**发送**下：一笔发送花掉哪些输出（“最小”或“全部”）、找零是否拆分，以及付款如何广播。在“高级”中开启**发送选项**时，它们会显示出来。',
        ]),
      ],
      id: HelpId.methods,
    ),
    HelpTopic(
        'start',
        '地址是什么样的',
        tor ? 'epic1 地址以 epic1 开头。旧版 Epicbox 地址以 es 开头，以 @ 和服务器名称结尾。链接地址是网址，或以 .onion 结尾。' : 'epic1 地址以 epic1 开头。旧版 Epicbox 地址以 es 开头，以 @ 和服务器名称结尾。链接地址是网址。',
        [
          HelpBlock.ul([
            '**epic1**：以 **epic1** 开头，是“接收”最先显示的地址。默认方式；接收方可以不在线。',
            '**旧版 Epicbox 地址**：约 52 个字符，以 **es** 开头，然后是 **@** 和服务器，例如 **esXXXX…XXXX@${hostSettings.epicboxUse}**。用于无法通过 epic1 地址收款的钱包；接收方可以不在线。',
            if (tor)
              '**链接 · HTTP** 和 **链接 · Tor**：接收方自己的钱包，且此刻处于打开状态。**http://host:${appConfig.httpListenPort}** 这样的网址走“链接 · HTTP”；以 **.onion** 结尾、共 56 个字符的 Tor 地址走“链接 · Tor”，经由 Tor 发送。'
            else
              '**链接 · HTTP**：接收方自己的钱包，且此刻处于打开状态。**http://host:${appConfig.httpListenPort}** 这样的网址走“链接 · HTTP”。',
          ]),
          HelpBlock.p('“发送”会根据粘贴到“接收方”栏中的地址选择方式。口头核对地址时，比较前六个和后六个字符。'),
        ],
        id: HelpId.addresses,
      ),
    HelpTopic(
      'how',
      '为什么一笔付款需要双方钱包？',
      '在 Epic Cash 中，接收方的钱包要参与构建每一笔交易，因此双方钱包都必须参与。',
      [
        HelpBlock.p('Epic Cash 使用 Mimblewimble。它不在区块链上写入地址和金额，而是由两个钱包共同构建每笔交易，就像握手一样：'),
        HelpBlock.ol(['发送方钱包发起交易，并锁定要发送的输出。', '接收方的钱包加入自己的部分并签名。', '发送方钱包也签名，完成交易并广播到网络。']),
        HelpBlock.p('需要有东西在两个钱包之间传递消息。**Epicbox** 服务器在对方钱包离线时保存每条消息，所以双方不必同时在线。${tor ? '**链接 · HTTP** 和 **链接 · Tor**' : '**链接 · HTTP**'} 在对方钱包打开时直接送达。**直接 · 文件传输**配合付款文件，是手动方式。'),
      ],
      handshake: true,
      id: HelpId.handshake,
    ),
    HelpTopic(
      'how',
      '确认',
      '付款经过 $confirmations 个确认后即为最终。',
      [
        const HelpBlock.p('网络接受交易后，矿工会把它打包进一个区块。该区块是第一个确认，之后的每个区块再增加一个确认。'),
        HelpBlock.p('此钱包在 **$confirmations 个确认** 后视交易为最终。在此之前显示为 **确认中**，收到的输出暂时不能花费。这个数字可以在设置中更改：默认 $defaultMinimumConfirmations，可设为 $minMinimumConfirmations 到 $maxMinimumConfirmations。确认数越少越快，越多越安全。'),
        const HelpBlock.ul(['**等待接收方** 或 **等待发送方**：两个钱包都要对付款签名。通过 Epicbox 时这会自动完成。', '**确认中**：付款已在链上，正在累积确认。', '**可用**：确认已够，币可以花费。']),
        const HelpBlock.p('比平时慢？钱包只能通过它的节点看到新区块：请检查节点是否已同步。'),
      ],
      id: HelpId.confirmations,
    ),
    HelpTopic(
      'how',
      '区块链上能看到什么',
      '没有地址，也没有金额：只有网络能够验证、却看不出是谁和多少的币记录。',
      [
        const HelpBlock.p('在许多区块链上，任何人都能查到一个地址，看到它的余额和历史。Epic Cash 不同：'),
        HelpBlock.ul(['**区块链上没有地址。** epic1 或 Epicbox 地址只告诉服务器把消息送到哪里，从不写入区块链。', '**区块链上没有金额。** 金额通过密码学隐藏；网络仍可验证它们收支相符。', '**留言和备注不上链。** 付款附带的留言只发给对方钱包。备注、联系人和钱包名称保存在$device上。']),
        HelpBlock.p('没有隐藏的是：节点、信箱服务器和 Epicbox 服务器能看到钱包的 IP 地址，公共节点能看到钱包查询了哪些输出。${tor ? '选择 **仅 Tor** 时，钱包与它们的连接都经由 Tor。' : ''}VPN 可以隐藏 IP 地址。'),
      ],
      id: HelpId.privacy,
    ),
    HelpTopic(
      'how',
      '锁定金额与找零',
      '余额由一个个独立的输出组成。一笔付款会花掉整个输出，并把剩余部分作为找零退回。',
      [
        const HelpBlock.p('余额是一组输出。要从一个 5 EPIC 的输出中发送 3 EPIC，钱包会花掉整个输出：3 EPIC 给接收方，一小笔手续费给矿工，剩余部分作为一个新输出退回，即 **找零**。'),
        const HelpBlock.p('因此，付款后部分余额可能不可用：'),
        HelpBlock.ul(['**发送中锁定**：尚未完成的付款中的输出。取消付款后会解锁。', '**等待发送方**：发给此钱包、发送方的钱包尚未完成的付款。', '**确认中**：所在区块确认数少于 $confirmations 个的输出，包括找零。']),
        const HelpBlock.p('输出列在[[输出|Outputs]]中。'),
      ],
      id: HelpId.locked,
    ),
    HelpTopic(
      'how',
      '最小或全部：一笔付款花费哪些输出',
      '最小（默认）使用尽量少的小额输出，其余保持可用。全部会使用每一个输出。',
      [
        const HelpBlock.p('**最小** 按金额对可用输出排序，从最小的开始取，直到覆盖金额和手续费。付款确认期间只锁定这些输出；其余可以立即发送。'),
        HelpBlock.p('**全部** 花掉每一个可用输出，并退回一个找零输出。全部锁定 $confirmations 个区块，钱包最终的输出更少、更大，手续费也略高，因为每个输入都有成本。发送全部余额时总是使用“全部”。'),
        HelpBlock.p('默认值在$sendPlace中设置，需要在“高级”中开启“发送选项”。'),
      ],
      id: HelpId.strategy,
    ),
    HelpTopic(
      'how',
      '付款如何到达网络',
      '默认情况下，付款先静默传递；也可以立即通告给每个节点。',
      [
        const HelpBlock.p('付款完成后，钱包会广播它：把付款交给自己的节点，节点再把它传下去，直到每个节点都收到。然后矿工把它打包进区块。'),
        const HelpBlock.p('**先静默**（默认）把付款从一个节点传到下一个节点，然后其中一个节点把它通告给每个节点。这样会隐藏它来自哪个节点。网络列出这笔付款最多可能晚大约三分钟。'),
        const HelpBlock.p('**立即** 马上把付款通告给每个节点。网络会更早列出它。它出发的那个节点更容易被看出来。'),
        HelpBlock.p('无论哪种方式，金额和手续费都相同。此设置适用于本钱包从现在起广播的每笔付款。在$sendPlace中设置，需要在“高级”中开启“发送选项”。'),
        const HelpBlock.h('高级用户', anchor: HelpAnchor.advanced),
        const HelpBlock.p('先静默就是 Dandelion 的 stem 阶段：节点每次只把交易转发给一个对等节点，经过若干跳或计时器到期后，某个节点进行 fluff：把它广播给自己所有的对等节点。立即会跳过 stem 阶段，以设置了 fluff 的方式广播交易。'),
      ],
      id: HelpId.posting,
    ),
    HelpTopic(
      'how',
      '拆分与合并',
      '拆分生成更多输出，让付款可以接连进行；合并把它们合成一个。',
      [
        HelpBlock.p('两者都是此钱包发给自己的普通网络交易，与任何付款一样，经过 $confirmations 个确认后完成确认，在此之前都会锁定所有可用输出。'),
        const HelpBlock.ul(['**拆分** 用可用余额生成 2 到 10 个金额几乎相等的输出。', '**合并** 用所有可用输出生成一个输出。', '**拆分找零**（默认开启）在普通付款中、剩余输出过少时做同样的事，每多一个输出收取 0.004 EPIC。']),
        const HelpBlock.p('“活动”中每次操作显示为两条记录：一次发送和一次接收，对方都是此钱包。两者都在[[输出 › 管理输出|Outputs › Manage outputs]]中。'),
      ],
      id: HelpId.split,
    ),
    const HelpTopic(
      'how',
      '手续费',
      '每笔交易都要支付一小笔网络手续费，发送前会显示，归矿工所有。',
      [
        HelpBlock.p('手续费取决于交易花费和生成的输出数量，与金额无关。通常只是 1 EPIC 的一小部分。'),
        HelpBlock.p('发送前显示为 **网络手续费**。金额旁的 **最大** 会填入全部可用余额减去准确的手续费，因此不会产生找零。'),
      ],
      id: HelpId.fees,
    ),
    HelpTopic(
      'safety',
      '助记词',
      '这些单词是找回 EPIC 的唯一方式。请抄写在纸上，切勿泄露。',
      [
        HelpBlock.p('助记词（新钱包为 24 个单词）可以在任何${phone ? '手机、平板或电脑' : '电脑'}上恢复钱包。任何拥有它的人都能花费 EPIC。'),
        const HelpBlock.ul(['按顺序把单词抄写在纸上，并把纸保存在安全、离线的地方。', '切勿以照片、截图或文件形式保存。切勿在网站或聊天中输入。', 'Epic Cash 或此钱包的任何人都不会向你索要助记词。']),
        if (phone)
          HelpBlock.p('要再次查看单词，打开$phrasePlace并输入$secret。复制的单词会在 60 秒后，以及钱包锁定或关闭时从剪贴板清除。')
        else
          HelpBlock.p('要再次查看单词，打开$phrasePlace并输入$secret。复制的单词会在 60 秒后，以及钱包锁定或关闭时从剪贴板清除。'),
      ],
      id: HelpId.phrase,
    ),
    if (phone)
      const HelpTopic(
        'safety',
        'PIN 码或密码短语',
        'PIN 码或密码短语用于在这台设备上解锁此钱包。只有助记词能找回币。',
        [
          HelpBlock.p('PIN 码或密码短语用于在这台设备上解锁此钱包；只有助记词能找回币。密码短语更长、更难猜：至少 10 个字符，不能只有数字。在[[设置 › 安全|Settings › Security]]中开启。'),
          HelpBlock.p('选择密码短语时显示的破解时间，是针对这台设备的估算。'),
          HelpBlock.p('**忘记了？** 用助记词恢复钱包，并设置一个新的。'),
        ],
        id: HelpId.passphrase,
      ),
    HelpTopic(
      'safety',
      '备份与恢复',
      '助记词就是备份。要恢复钱包，在“用助记词恢复”中输入这些单词。',
      [
        const HelpBlock.p('助记词能找回区块链上的一切，也就是余额。'),
        HelpBlock.p('**恢复方法**：在新${phone ? '设备' : '电脑'}上或丢失后，打开$restorePlace，输入单词并设置${phone ? ' PIN 码' : '密码'}。钱包打开后会扫描区块链查找自己的输出。首次扫描完成后余额才会出现；找到的付款标记为 **已恢复**。'),
        HelpBlock.p('**钱包数据文件。** 它保存链上没有的内容：谁付了什么、备注和标签、联系人、账单、设置和钱包名称。在$historyBackupPlace中导出。${phone ? '请把该文件保存在这台设备以外的地方，例如云存储或 U 盘中。' : ''}'),
        const HelpBlock.p('**钱包数据文件不是助记词。** 它不含助记词，也无法单独恢复钱包。恢复时：先输入助记词，再导入该文件；恢复完成后钱包会立即提示导入。'),
        HelpBlock.p('**余额看起来不对？** 运行$recheckPlace。它会为此钱包的输出重新读取整条区块链。'),
        if (!phone)
          const HelpBlock.p('**导出 CSV** 会把付款列表保存为表格文件，文件名为 **epic-payments-<钱包>-<日期>.csv**，列包括日期、类型、状态、金额、手续费、对方、备注、slate ID、kernel 和区块高度。文件没有加密。要重新导入数据，请用**导出钱包数据**。'),
        if (!phone)
          const HelpBlock.p('**钱包文件** 位于[[设置 › 文件与日志 › 钱包文件夹|Settings › Files & logs › Wallet folder]]。即使有这些文件的副本，也请保留助记词。'),
      ],
      id: HelpId.backup,
    ),
    const HelpTopic(
      'safety',
      '导入之前',
      '导入只会读取旧钱包和文件。请先为每个钱包做好备份；导入的风险由你自行承担。',
      [
        HelpBlock.p('这是一个新应用的早期版本。'),
        HelpBlock.p('导入只会读取旧钱包和文件，绝不会删除或更改它们。'),
        HelpBlock.p('请先备份每个钱包：它的助记词，以及它的钱包文件（如果有）。'),
        HelpBlock.p('导入的风险由你自行承担，任何损失概不负责。'),
      ],
      id: HelpId.importWarning,
    ),
    if (!phone)
      HelpTopic(
        'network',
        '状态栏',
        '窗口底部的指示灯：节点、Epicbox 和其他接收方式，各自显示状态。',
        [
          HelpBlock.p('每个指示灯代表一项服务：**节点**、**Epicbox**，以及开启时的 **链接 · HTTP**${tor ? ' 和 **Tor**' : ''}。颜色表示状态；鼠标指向时会以文字显示名称和状态。'),
          HelpBlock.p('点击指示灯可查看其状态、正在使用的服务器，以及前往其设置的按钮。'),
          HelpBlock.p('指示灯旁边：当前正在进行的事，例如正在发送的付款，然后是 EPIC 价格和连接模式。窄窗口会保留指示灯，省略名称和价格。'),
        ],
        id: HelpId.statusBar,
      ),
    HelpTopic(
      'network',
      phone ? '节点' : '节点：公共节点或本地节点',
      phone
          ? '节点把钱包连接到 Epic Cash 网络。钱包使用公共节点；节点落后时请换一个。'
          : '节点把钱包连接到 Epic Cash 网络。公共节点最快捷；本地节点在这台电脑上运行。',
      [
        const HelpBlock.p('钱包需要节点来读取区块链（余额和确认），并把交易广播到网络。'),
        if (phone)
          HelpBlock.p('**公共节点** 由他人运行，可以立即使用。其运营者能看到钱包的 IP 地址以及它查询了哪些输出${tor ? '；选择 **仅 Tor** 时，钱包经由 Tor 连接它' : ''}。')
        else
          const HelpBlock.ul(['**公共节点**（默认）：由他人运行，可以立即使用。其运营者能看到钱包的 IP 地址以及它查询了哪些输出。', '**本地节点**：在这台电脑上作为独立程序运行，随应用启动和停止。它首先要下载整条链，之后每天一点点；在磁盘上约占 5 GB，并缓慢增长。同步期间，钱包会显示进度并使用公共节点。见“运行本地节点”。']),
        if (phone)
          HelpBlock.p('点“钱包”标签页上的节点图标，查看节点状态并切换到其他节点。发送需要已同步的节点；出现 **落后 12** 或 **无响应** 这类状态时，钱包会自动改用列表里的其他节点；若“自动切换节点”已关闭，则请自己换一个。要按地址添加节点，请打开$nodePlace，在列表上方的字段中输入地址。')
        else
          HelpBlock.p('在$nodePlace中更换：节点会连同状态一起列出。点击一个即可立即切换到它，也可以输入地址来筛选列表或添加节点。发送需要已同步的节点；如果节点落后，钱包会推荐另一个。状态栏中的 **节点** 显示它的状态。'),
      ],
      id: HelpId.node,
    ),
    if (!phone)
      HelpTopic(
        'network',
        '运行本地节点',
        '在这台电脑上运行的节点的端口、对等节点、链数据和所有者访问。',
        [
          HelpBlock.p('本地节点是随应用附带的独立程序。它有自己的链副本，所以钱包不必询问别人。它在磁盘上约占 5 GB 并缓慢增长；它首先要下载整条链，之后每天一点点。同步完成之前，无法通过它发送或接收，钱包可以暂时使用公共节点。'),
          HelpBlock.ul([
            '**随应用启动** 会在应用启动时启动节点，并在应用打开期间保持同步。应用关闭时它会停止。',
            '**端口。** API 端口（3413）是钱包与节点通信用的；P2P 端口（3414）是其他节点连接这个节点用的。只有在这台电脑或这个网络上的另一个节点已在使用它们时才需要更改。节点会用新端口重启。',
            '**对等节点。** 节点会自己寻找对等节点。首选对等节点最先加入。最大入站数和最大出站数取 8 到 500 之间的数。可以在“对等节点”标签页中封禁和解封对等节点。',
            '**链数据。** **使用已有数据** 让节点读取其他 Epic 节点留在这台电脑上的链数据，而不是重新下载；不会复制任何内容，该文件夹的“删除链数据”也会关闭。**删除** 会清除这个节点的链数据；下次启动时整条链会重新下载。密钥和历史记录不受影响。',
            '**所有者访问。** 同步阶段和对等节点来自节点的所有者 API。它的密钥是节点数据文件夹中 **.api_secret** 文件的第一行。钱包把密钥保存在这台电脑的密钥环中，从不放进设置或钱包数据文件。对另一台电脑上的节点，请使用 VPN 或 https。',
          ]),
        ],
        id: HelpId.localNode,
      ),
    if (!phone)
      HelpTopic(
        'network',
        '这台电脑要运行节点吗？',
        '本地节点适合长时间保持打开的钱包。公共节点适合短时间使用。',
        [
          HelpBlock.p('本地节点只在应用打开期间保持同步。中断之后，它会先同步错过的区块，所以钱包打开得越久，节点处于同步、保持查询私密并向其他节点转发区块的时间占比就越大。'),
          HelpBlock.ul([
            '**大部分时间。** 很合适：节点几乎始终同步。',
            '**一两个小时。** 可用，每次使用开始时要先同步一阵。',
            '**几分钟。** 每次使用的大部分时间花在同步上。公共节点更快。',
            '**计量或移动网络。** 首次同步会下载整条区块链，约 5 GB。请在不限流量的连接上启动。',
          ]),
          HelpBlock.p('在$nodePlace中选择本地节点时，适用性检查会问这两个问题。它会根据钱包最近几天的打开时长给出建议答案；时长只在这台电脑上统计，不会发送到任何地方。在 Windows 上，它还会读取连接是否为计量连接。'),
        ],
        id: HelpId.nodeFit,
      ),
    HelpTopic(
      'network',
      'Epicbox',
      'Epicbox 服务器在钱包之间传递付款，并在对方钱包离线时保存它们。',
      [
        const HelpBlock.p('每笔交易都有双方钱包参与，因此它们的消息需要一个汇合点。Epicbox 服务器就是这个汇合点：它保存发给此钱包的付款，直到钱包上线，并把钱包的回复送回去。消息是加密的。'),
        const HelpBlock.p('Epicbox 地址是钱包的公钥，后接 **@** 和其 Epicbox 服务器的名称。'),
        const HelpBlock.p('**旧版 Epicbox 地址。** 此地址以服务器结尾。钱包使用您选择的服务器，只有在您选择另一个时才会更换。更换服务器会得到另一个地址。'),
        const HelpBlock.p('**信箱。** 发往您的 epic1 地址的付款经由 Epicmail，通过信箱传递。钱包会自行从列表中选择信箱。可按需添加更多。'),
        if (phone)
          HelpBlock.p('点“钱包”标签页上的 Epicbox 图标，或在$epicboxPlace中设置服务器：服务器会连同状态一起列出。点一个并确认，也可以输入地址来筛选列表或添加服务器。更换服务器会改变 @ 之后的部分，因此请把新地址告诉付款方。其他 Epic Cash 钱包也使用 Epicbox；两个钱包可以使用不同的服务器。')
        else
          HelpBlock.p('在$epicboxPlace中设置服务器：服务器会连同状态一起列出。点击一个并确认，也可以输入地址来筛选列表或添加服务器。更换服务器会改变 @ 之后的部分，因此请把新地址告诉付款方。其他 Epic Cash 钱包也使用 Epicbox；两个钱包可以使用不同的服务器。'),
      ],
      id: HelpId.epicbox,
    ),
    if (tor && phone)
      HelpTopic(
        'network',
        'Tor',
        '连接模式“仅 Tor”让钱包的连接经由 Tor，并为其提供 .onion 地址。更慢。默认关闭。',
        [
          HelpBlock.p('选择$torPlace后，Epicbox 连接经由 Tor，发往 .onion 地址的付款经由 Tor，钱包还会拥有自己的 Tor 地址（以 .onion 结尾），其他钱包可以直接向它付款。'),
          const HelpBlock.ul([
            '节点、Epicbox 服务器和地址都保持不变。',
            '发往 onion 地址的链接付款经由 Tor；“发送”会显示付款是否经由 Tor。',
            '比不使用 Tor 慢。某些国家封锁了 Tor；在那里它无法连接。',
            '应用打开时可以通过 .onion 地址接收；Epicbox 同时照常工作。',
          ]),
          const HelpBlock.p('**正在启动…** 表示 Tor 正在连接；它的连接会等待。**未连接**：点 **重试**，或选择另一个模式。有些钱包显示的 Tor 地址不带 .onion；两者是同一个地址。'),
        ],
        id: HelpId.tor,
      )
    else if (tor)
      const HelpTopic(
        'network',
        'Tor',
        '连接模式“仅 Tor”让钱包的连接经由 Tor，无需开放端口。更慢。默认关闭。',
        [
          HelpBlock.p('开启 Tor 后，与 Epicbox 服务器的连接经由 Tor，钱包还会拥有一个 Tor 地址（以 .onion 结尾），其他钱包可以从任何地方直接向它付款，无需在路由器上做端口转发。开启 Tor 不会改变 Epicbox 地址。'),
          HelpBlock.ul([
            '在[[设置 › 网络与隐私 › 仅 Tor|Settings › Network & privacy › Tor only]]中开启，或在状态栏的连接模式菜单中开启。状态栏中的 **Tor** 显示其状态。',
            'Tor 启动中或未连接时，经由 Tor 的内容会等待。点 **重试**，或选择另一个连接模式。',
            '发往 http(s) 地址的链接付款不经由 Tor；“发送”会注明这一点。',
            'Tor 开启期间，链接 · HTTP 收款关闭：其他钱包直接发来的付款会到达链接 · Tor 地址。',
            '某些国家封锁或不允许使用 Tor；在那里它无法连接。',
          ]),
          HelpBlock.p('有些钱包显示的地址不带 .onion；两者是同一个地址。'),
        ],
        id: HelpId.tor,
      ),
    HelpTopic(
      'network',
      '连接模式',
      tor
          ? '全部连接、仅 Tor、仅节点或紧急断网：各自连接什么，以及如何用一个从不联网的钱包付款。'
          : '全部连接、仅节点或紧急断网：各自连接什么，以及如何用一个从不联网的钱包付款。',
      [
        HelpBlock.p('钱包使用多少互联网，是 $netPlace 中的一个选择，即连接模式，钱包会记住它。${phone ? '离开 **全部连接** 模式后，“钱包”标签页上的标记会写出当前模式；点它即可更改。' : '状态栏中的连接模式菜单显示当前模式；单击它即可更改。'}'),
        HelpBlock.ul([
          '**全部连接**：钱包设置的一切：节点、Epicbox、链接、服务器状态、价格和更新检查。',
          if (tor)
            '**仅 Tor**：所有连接都经过 Tor，包括节点和 Epicbox。Tor 就绪之前什么都不会连接，状态图标会写**等待 Tor**。链接 · HTTP 收款保持关闭。',
          '**仅节点**：钱包只与正在使用的节点通信，即节点列表中的第一个。Epicbox、链接、服务器状态、价格、更新检查、浏览器链接、问题报告、配对和已关联设备都已关闭。${phone ? '**直接 · 二维码付款**和**直接 · 文件传输**' : '**直接 · 文件传输**'}可用。${tor ? '开启 Tor 时，节点通过 Tor 连接。' : ''}',
          '**紧急断网**：什么都不连接，节点也不例外。钱包会以上次已知的余额和历史记录打开。你可以通过${phone ? '**直接 · 文件传输**和**直接 · 二维码付款**' : '**直接 · 文件传输**'}创建、签署并完成付款仍然可用，显示地址、备份和导出也一样。等待接收方的付款会暂停，离开该模式后继续。',
        ]),
        const HelpBlock.h('“仅节点”用哪个节点', anchor: HelpAnchor.ownNode),
        HelpBlock.p('正在使用的节点会看到钱包发出的每个请求。位于$device或本地网络中的节点能保护这些隐私，而且响应很快。任何节点都可以。请在 $nodePlace 中选择。'),
        const HelpBlock.h('在“紧急断网”下付款', anchor: HelpAnchor.coldStorage),
        HelpBlock.ol([
          '像平常一样通过${phone ? '**直接 · 文件传输**或**直接 · 二维码付款**' : '**直接 · 文件传输**'}创建付款，回复回来后完成它。',
          '钱包会显示**已完成，未广播**：付款是完整的，但只有联网的设备才能广播它。',
          '**保存文件**或${phone ? '**显示二维码**' : '**复制**文本'}，然后带到联网的设备上。',
          phone
              ? '在那里打开“活动”菜单，选择**广播已完成的付款**，载入文件或扫描二维码，然后按**广播**。任何 Epic Cash 钱包都可以做到；不需要密钥。'
              : '在那里的“接收”中，点 **付款文件** 下的 **打开** 并选择文件：钱包会广播它。任何 Epic Cash 钱包都可以做到；不需要密钥。',
          '回到这里，付款会显示**待在其他设备广播**；离开“紧急断网”后，钱包在链上看到它，就会显示**确认中**。',
        ]),
        HelpBlock.p('被模式关闭的服务会显示为灰色的**关闭（仅节点）**。通过 Epicbox 等待接收方的付款，会在模式重新允许 Epicbox 连接后继续。'),
        HelpBlock.p('**自动切换节点**默认开启。当所选节点不再响应或落后时，钱包会改用列表里最好的可用节点，直到下次启动。在“仅节点”和“紧急断网”下它从不切换${phone ? '' : '，也不会离开这台电脑上的节点'}${tor ? '；选择“仅 Tor”时，它只切换到可通过 Tor 访问的节点' : ''}。'),
      ],
      id: HelpId.modes,
    ),
    HelpTopic(
      'network',
      '高级',
      '一开始全部关闭。每个开关会在相应位置显示钱包的另一部分。',
      [
        const HelpBlock.p('**高级**是设置中的一个页面，放着大多数人用不到的功能。其中一切一开始都是关闭的，让钱包保持简单。开关会把对应部分加到它所属的位置，**再次全部隐藏**则把它们全部关闭。'),
        HelpBlock.ul([
          '**输出**：“输出”${phone ? '页面' : '标签页'}，列出组成余额的币，以及可对它们进行的操作。',
          '**技术详情**：${phone ? '付款详情' : '交易'}中的 slate ID、内核、承诺和区块高度。不开启时，交易上的**更多**链接可以一次性显示它们。',
          if (phone)
            '**发送选项**：“策略”、“拆分找零”和“广播付款”，在$sendPlace中：一笔发送花掉哪些输出、找零是否拆分，以及如何广播。'
          else
            '**发送选项**：“发送”中的一个折叠区，单笔发送可在其中选择“最小”或“全部”，以及是否拆分找零。在$sendPlace中，它显示这两项的默认值和**广播付款**。',
          '**服务器详情**：节点和 Epicbox 列表以及状态卡片中的主机、延迟、版本和区块高度。',
          if (phone)
            '**从某个高度重新核对**：让“重新核对余额”可以从某个区块高度或日期开始，而不是从第一个区块开始。恢复钱包时始终可以选择。'
          else
            '**从某个高度重新核对**：让“重新核对余额”同时丢弃未确认的交易。恢复钱包时会向所有人提供起始区块。',
          if (phone) '**直接 · 文件传输**：$payPlace中的“文件传输”，用于通过手动传递的文件付款或收款。',
          if (!phone) '**本地节点**：让这台电脑运行自己的节点，在$nodePlace中。',
          if (!phone) '**日志**：$filesPlace中的“日志”分组，用于打开日志文件夹或清除日志。无论是否开启，“报告问题”都会附上日志。',
          '**配对**：对每个钱包都已开启，所以这里没有开关。见“什么是配对”。',
          '**账单**：这里没有开关。每个已配对联系人都有自己的**允许账单**开关。见“来自已配对联系人的账单”。',
          '**关联设备**：对每个钱包都已开启，所以这里没有开关。它仍标记为实验。见“关联设备的工作方式”。',
        ]),
        HelpBlock.p('**确认数** 决定收到的付款要等待多少个区块，其输出才能花费：默认 $defaultMinimumConfirmations，可设为 $minMinimumConfirmations 到 $maxMinimumConfirmations。确认数越少越快，越多越安全。${phone ? '' : '它在$payPlace中设置。'}'),
        HelpBlock.p(phone ? '连接模式和**自动切换节点**都在 $netPlace 中：见“连接模式”。' : '连接模式在 $netPlace 中：见“连接模式”。**自动切换节点**在 $nodePlace 中。'),
      ],
      id: HelpId.advanced,
    ),
    HelpTopic(
      'trouble',
      '故障排除',
      phone
          ? '大多数问题是节点仍在同步，或接收方尚未回复。'
          : '大多数问题是节点仍在同步、接收方尚未回复，或端口被占用。',
      [
        if (phone)
          const HelpBlock.p('**“节点同步中”或“目前无法连接网络。”** 发送需要一个有响应且已同步的节点。在“发送”中点**重试**，稍等片刻，或点“钱包”标签页上的节点图标，选择另一个节点。')
        else
          const HelpBlock.p('**“节点未同步”：无法发送。** 节点同步完成后即可发送。请稍等，或在[[设置 › 节点|Settings › Node]]中选择另一个节点。'),
        if (phone)
          const HelpBlock.p('**“… 无响应。钱包正在继续尝试。”** 钱包无法连接到它的 Epicbox 服务器。请稍等；如果一直如此，请检查网络连接，或点“钱包”标签页上的 Epicbox 图标，选择另一个服务器。在此期间可以使用“直接 · 文件传输”。')
        else
          HelpBlock.p('**“… 无响应。钱包正在继续尝试。”** 钱包无法连接到它的 Epicbox 服务器。请稍等；如果一直如此，请检查网络连接，或在$epicboxPlace中选择另一个服务器。在此期间可以使用“直接 · 文件传输”。'),
        HelpBlock.p('**“此网络拦截了 …”** 当前使用的网络不允许钱包连接到它的 Epicbox 服务器。换一个网络${tor ? '或**开启 Tor**' : ''}会有帮助。地址保持不变。'),
        HelpBlock.p('**付款显示“等待接收方”。** 接收方的钱包尚未回复。请接收方打开钱包。如果一直没有打开，请在 $cancelPlace 取消付款以解锁币。'),
        if (phone)
          const HelpBlock.p('**付款没有到账。** 查看“钱包”标签页上的状态图标：节点已同步、Epicbox 已连接。更换 Epicbox 服务器后，发送方需要新地址。发送方钱包还必须完成交易；之后它会等待确认。')
        else
          const HelpBlock.p('**付款没有到账。** 检查状态栏：**节点** 已同步，**Epicbox** 已连接。更换 Epicbox 服务器后，发送方需要新地址。发送方钱包还必须完成交易；之后它会等待确认。'),
        if (phone && tor)
          const HelpBlock.p('**Tor 显示“未连接”。** Tor 无法连接到其网络。在“接收”或“发送”中点 **重试**，或在[[设置 › 网络与隐私|Settings › Network & privacy]]中选择另一个模式。'),
        if (!phone) ...[
          HelpBlock.p('**“端口 ${appConfig.httpListenPort} 已被其他程序占用”。** 另一个程序（通常是另一个 Epic 钱包）正在使用该端口进行“链接 · HTTP”付款。关闭它，然后在“接收”中点“重试”。在此期间 ${tor ? 'Epicbox、链接 · Tor 和 直接 · 文件传输' : 'Epicbox 和 直接 · 文件传输'}照常工作。'),
        ],
        if (phone)
          const HelpBlock.p('**忘记 PIN 码。** 在解锁界面删除钱包，然后用助记词恢复并设置新的 PIN 码。这需要助记词。')
        else
          const HelpBlock.p('**“密码错误”。** 检查大写锁定键和键盘布局。如果忘记了密码：用助记词恢复钱包并设置新密码。'),
        HelpBlock.p(tor
            ? '**某个操作是灰色的，并写出某个模式或“等待 Tor”。** $netPlace 中开启了“仅 Tor”、“仅节点”或“紧急断网”。请在那里把模式改回“全部连接”，或等待 Tor 连接。'
            : '**某个操作是灰色的，并写出某个模式。** $netPlace 中开启了“仅节点”或“紧急断网”。请在那里把模式改回“全部连接”。'),
        HelpBlock.p('**余额看起来不对。** 运行$recheckPlace。'),
      ],
      id: HelpId.trouble,
    ),
    const HelpTopic(
      'trouble',
      '来自另一台设备的付款',
      '本设备没有自己发出或收到的付款：另一台设备上有这个钱包。',
      [
        HelpBlock.p('标有**从另一台设备发送**或**在另一台设备上收到**的一行，是在另一台装有此钱包的设备上发出或收到的付款，例如在手机或第二台电脑上恢复的这个钱包。网络显示这些币已被花掉或收到，所以本设备列出了它。'),
        HelpBlock.p('这里只知道金额。对于发出的付款，金额包含手续费。付给了谁，只有发出付款的设备知道。关联这两台设备，即可互相看到对方付款的详情：见“关联设备的工作方式”。'),
        HelpBlock.p('**没有其他设备装有这个钱包？**请先换一个节点核对：切换到另一个节点并使用“重新核对余额”。如果这笔付款仍然显示，可能有另一台设备有助记词：请把 EPIC 转到使用新助记词的新钱包。'),
        HelpBlock.h('面向高级用户', anchor: ''),
        HelpBlock.p('钱包通过把自己的币与区块链核对来找到这些付款。金额是离开本钱包的数额（已扣除退回的找零），或收到的数额。'),
        HelpBlock.p('**发送失败并提示“这些币已被花掉，很可能是另一台装有此钱包的设备花掉的。”**时，该付款已取消，其余的币可以重新使用。钱包会刷新；余额正确后再发送。'),
      ],
      id: HelpId.otherWallet,
    ),
    HelpTopic(
      'trouble',
      '取消付款',
      '付款何时可以取消，以及币会怎样。',
      [
        const HelpBlock.p('取消会停止不在网络上的付款。在对方钱包回复之前，取消是免费的。之后取消会使用**找回币**。'),
        const HelpBlock.h('找回币', anchor: HelpAnchor.recover),
        const HelpBlock.p('**找回币**会把这笔付款的币转回这个钱包，需支付正常的网络手续费。如果付款先完成，会显示为已付。'),
        const HelpBlock.h('发送', anchor: HelpAnchor.sending),
        const HelpBlock.p('付款等待对方回复期间，取消是免费的，并会立刻解锁币。'),
        const HelpBlock.p('已在网络上的付款无法取消、撤销或退款；只有接收方能把钱付回来。付款不在网络上时，点按**重新广播**或取消它。付款未送达时，点按**重新发送**或取消它。'),
        const HelpBlock.p('一直没有回复的付款会在大约 7 天（10,080 个区块）后自动取消，币会解锁。'),
        HelpBlock.p('**付款看起来卡住了。** 通常是对方钱包离线。等一等，或在 $cancelPlace 取消它。'),
        const HelpBlock.h('接收', anchor: HelpAnchor.receiving),
        const HelpBlock.p('付款到达时，这个钱包会回复，由发送方的钱包广播。取消在 15 分钟内不可用；在发送方报告已广播期间，不可用的时间会更长。'),
        const HelpBlock.p('之后，取消会清除发送方尚未广播的付款。如果发送方之后广播了，它会显示为已收到。'),
        const HelpBlock.h('账单', anchor: HelpAnchor.requests),
        const HelpBlock.p('从这个钱包发出的账单，在被支付之前可以撤回。未支付的账单在 24 小时后过期。以二维码展示的账单只能支付一次。'),
        const HelpBlock.p('从这个钱包支付的账单，在付款进入网络之前可以用**找回币**取消。'),
      ],
      id: HelpId.cancel,
    ),
    if (!phone)
      const HelpTopic(
        'maintenance',
        '清理旧的钱包文件夹',
        '“从列表中移除”会把钱包的文件夹留在磁盘上。文件夹需手动删除，前提是已抄写助记词或钱包已空。',
        [
          HelpBlock.ul([
            '[[设置 › 钱包列表|Settings › Wallets]] 中的 **从列表中移除** 会把钱包从列表中去掉。其文件夹仍留在磁盘上，页面会在 **已从列表中移除** 下再次列出它。',
            '**删除钱包文件夹**，仅限已抄写助记词或钱包已空时。',
            '文件夹位于数据文件夹的 **wallets** 下（[[设置 › 文件与日志 › 应用文件|Settings › Files & logs › App files]] 旁的 **打开文件夹**），每个钱包一个，以其 ID 命名；里面的 **WALLET.txt** 写有钱包名称。关闭 BT Wallet 后，只删除这一个 ID 文件夹，其余保持原样。',
          ]),
        ],
        id: HelpId.cleanup,
      ),
    HelpTopic(phone ? 'network' : 'maintenance', phone ? '服务器列表' : '设置文件',
      phone ? '钱包使用哪个节点和 Epicbox 服务器。' : '一个文件保存节点和 Epicbox 服务器列表。', [
      if (phone) ...[
        HelpBlock.p(
          '节点和 Epicbox 服务器列表在 $nodePlace 和 $epicboxPlace 中修改。',
        ),
        HelpBlock.ul([
          '**每个列表的第一个服务器就是正在使用的。**选择某个服务器会把它移到最上面；调整顺序会改变正在使用的服务器。第一个节点没有响应时，会尝试下一个。',
          '**第一个 Epicbox 服务器出现在每个钱包的 Epicbox 地址中。**把另一个移到最上面，每个钱包都会得到新地址，用来告诉付款方。',
        ]),
      ] else ...[
        HelpBlock.p(
          '文件 **settings.toml** 保存节点和 Epicbox 服务器列表，以及三个开关：服务器状态、更新检查和价格。其余设置随应用提供。它位于数据文件夹：Linux 和 macOS 上是 **~/.epic_cash_desktop/settings.toml**，Windows 上是 **%USERPROFILE%\\.epic_cash_desktop\\settings.toml**（**打开文件夹**，在 [[设置 › 文件与日志 › 应用文件|Settings › Files & logs › App files]] 旁）。',
        ),
        HelpBlock.ul([
          '在应用中所做的更改会立即写入文件。在文件中保存的更改，在应用运行时即会生效。',
          '**每个列表的第一个服务器就是正在使用的。**选择某个服务器会把它移到最上面；调整顺序会改变正在使用的服务器。第一个节点没有响应时，会尝试下一个。',
          '**第一个 Epicbox 服务器出现在每个钱包的 Epicbox 地址中。**把另一个移到最上面，每个钱包都会得到新地址，用来告诉付款方。',
          '**文件出错时：**继续使用上一次可用的设置，通知会指出需要更正的行。',
          '被删除的文件会重新写出。',
        ]),
      ],
    ], id: HelpId.settingsFile),
    ...deviceHelpTopics('zh'),
  ];
}
