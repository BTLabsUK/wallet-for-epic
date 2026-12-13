// SPDX-License-Identifier: Apache-2.0
/// Help on the phone: the shared topics (`help/help_content.dart`, the same words as the
/// desktop's Settings › Help) in a phone-fit shape. The index lists the sections with their
/// topics and searches them; a topic opens as its own page, where a bold term is a term and a
/// place in the app is a link that goes there. Other screens open one topic directly with
/// [openHelp] or the small [HelpButton].
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../help/help_content.dart';
import '../help/help_i18n.dart';
import '../l10n.dart';
import '../models.dart' show PostWay;
import '../phone_tor.dart';
import '../pairing_providers.dart' show pairingSupportedProvider;
import '../providers.dart';
import '../settings.dart';
import '../tor_build.dart';
import '../trust_ids.dart';
import 'common.dart';
import 'feedback_screen.dart';
import 'devices/link_example.dart';
import 'devices/linked_devices_screen.dart' show LinkedDevicesScreen;
import 'devices/sync_help_phone.dart';
import 'handshake.dart';
import 'kit/kit_group.dart';
import 'kit/kit_headers.dart';
import 'kit/kit_help_sheet.dart';
import 'kit/kit_icons.dart';
import 'kit/kit_row.dart';
import 'kit/kit_search_field.dart';
import 'kit/kit_support.dart';
import 'kit/kit_tokens.dart';
import 'help/network_modes_diagram.dart';
import 'help/posting_picture.dart';
import 'help_language_switch.dart';
import 'contacts_screen.dart';
import 'history_screen.dart';
import 'invoices_screen.dart';
import 'outputs_screen.dart';
import 'phone_frame.dart' show phoneFrameBreakpoint;
import 'settings_screen.dart';
import 'theme/advanced.dart';
import 'theme/tokens.dart';
import 'tor_ui.dart';
import 'tour/phone_tour.dart';

export '../help/help_content.dart' show HelpId;

/// Days after which a send that was never answered cancels itself: LEPIC gives every app send
/// a limit of 10,080 blocks, 7 days at one block a minute, past which it neither finalizes nor
/// posts it.
const int sendTtlDays = 7;

/// The key of the search field, for tests.
const Key helpSearchKey = ValueKey('help-search');

/// The topics this wallet shows in [lang], the help language: the shared set for the phone, the
/// Pairing topics when the wallet pairs, Tor only when the phone has it. A topic
/// [lang] has no translation of is English.
List<HelpTopic> phoneHelpTopics(BuildContext context, WidgetRef ref, String lang) {
  final confirmations = confirmationsTargetOf(ref);
  // Pairing off (Settings › Advanced) reads as no pairing (pairingApiProvider).
  final pairs = ref.watch(pairingSupportedProvider);
  final tor = torBuilt && ref.watch(phoneTorProvider.select(torShown));
  return [
    // The topics of a part Advanced hides go with it (Outputs).
    ...helpTopicsShown(
      localizedHelpTopics(lang, confirmations, platform: HelpPlatform.phone, tor: tor),
      AdvancedOptions.of(context),
    ),
    if (pairs)
      ...helpTopicsShown(
        pairingHelpTopics(helpStrings(lang), platform: HelpPlatform.phone),
        AdvancedOptions.of(context),
      ),
  ];
}

/// The sections in [lang], in the order the index shows them: Pairing before "When something
/// goes wrong", and only when a topic uses it. The network lede names Tor only beside its topic.
List<HelpSection> _sectionsFor(List<HelpTopic> topics, String lang, [Map<String, String> titles = const {}]) {
  final l = helpStrings(lang);
  final used = topics.map((t) => t.section).toSet();
  final tor = topics.any((t) => t.id == HelpId.tor);
  final all = {for (final s in localizedHelpSections(lang, tor: tor)) s.id: s};
  final out = <HelpSection>[];
  // The phone's order and names; Pairing, which the index has no place for, sits after Networks.
  for (final id in ['start', 'how', 'network', pairingHelpSection, 'safety', 'maintenance', 'trouble']) {
    if (id == pairingHelpSection) {
      if (used.contains(id)) out.add((id: id, title: l.helpPairingSection, lede: l.helpPairingLede, art: ''));
      continue;
    }
    final s = all[id];
    if (s == null || !used.contains(id)) continue;
    out.add((id: s.id, title: titles[id] ?? s.title, lede: s.lede, art: s.art));
  }
  for (final s in all.values) {
    if (!out.any((o) => o.id == s.id) && used.contains(s.id)) out.add(s);
  }
  return out;
}

/// The phone's names for the index sections, in the app's language when the help is in it.
Map<String, String> _phoneSectionTitles(BuildContext context, String lang) {
  if (lang != Localizations.localeOf(context).languageCode) return const {};
  final l = context.l10n;
  return {
    'start': l.phoneHelpSecStart,
    'how': l.phoneHelpSecHow,
    'network': l.phoneHelpSecNetwork,
    'safety': l.phoneHelpSecSafety,
    'maintenance': l.phoneHelpSecMaintenance,
    'trouble': l.phoneHelpSecTrouble,
  };
}

/// The words of a search, lowercased, empty for a blank query.
List<String> helpQueryWords(String query) =>
    query.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

final _letterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// Scripts written without spaces between words (Chinese, Japanese, Thai): any place counts.
final _unspaced = RegExp(r'[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Thai}]', unicode: true);

/// Where [word] starts a word in [low] (lowercased text), from [from]; -1 when nowhere. A
/// search for "tor" finds Tor and .torrent, not restore. Used by the phone and desktop Help.
int helpWordStart(String low, String word, [int from = 0]) {
  var i = low.indexOf(word, from);
  if (word.isNotEmpty && _unspaced.hasMatch(word[0])) return i;
  while (i >= 0) {
    if (i == 0 || !_letterOrDigit.hasMatch(low[i - 1])) return i;
    i = low.indexOf(word, i + 1);
  }
  return -1;
}

/// Whether [topic] matches every word of [words] at a word start in its title, short line or
/// body.
bool helpMatches(HelpTopic topic, List<String> words) {
  if (words.isEmpty) return true;
  final hay = '${topic.title}\n${topic.short}\n${topic.bodyText}'.toLowerCase();
  return words.every((w) => helpWordStart(hay, w) >= 0);
}

/// Opens Help: the index, or [topic]'s page straight away ([HelpId]), scrolled to [anchor]
/// ([HelpAnchor]) when the topic has that heading.
Future<void> openHelp(BuildContext context, [String? topic, String? anchor, String? backLabel]) => Navigator.of(context).push<void>(
  MaterialPageRoute<void>(builder: (_) => HelpScreen(topic: topic, anchor: anchor, backLabel: backLabel)),
);

/// A small help button for a screen's app bar or a label's row: opens [topic]'s page.
class HelpButton extends StatelessWidget {
  const HelpButton(this.topic, {super.key, this.size = 20});

  final String topic;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 44,
      child: IconButton(
        tooltip: context.l10n.helpButton,
        icon: Icon(Icons.help_outline, size: size),
        padding: EdgeInsets.zero,
        onPressed: () => openHelp(context, topic),
      ),
    );
  }
}

/// Help: the search field over the sections. A section opens a page of its topics; a search
/// lists the matching topics at once. With [topic], that topic's page opens over the index at
/// once, so Back lands on the index. [backLabel] names where Back goes (the hub's name when
/// Help is opened from it).
class HelpScreen extends ConsumerStatefulWidget {
  const HelpScreen({super.key, this.topic, this.anchor, this.backLabel});

  /// The topic to open on arrival, by [HelpTopic.id].
  final String? topic;

  /// The heading of that topic to scroll to ([HelpBlock.anchor]).
  final String? anchor;
  final String? backLabel;

  @override
  ConsumerState<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends ConsumerState<HelpScreen> {
  final _query = TextEditingController();
  bool _opened = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _openTopic(HelpTopic topic, List<HelpTopic> all, String lang, {String? anchor, String? backLabel}) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => HelpTopicScreen(
          topic: topic,
          section: _sectionsFor(all, lang, _phoneSectionTitles(context, lang)).firstWhere((s) => s.id == topic.section),
          related: [for (final t in all) if (t.section == topic.section && t != topic) t],
          anchor: anchor,
          backLabel: backLabel,
        ),
      ),
    );
  }

  void _openSection(HelpSection section, List<HelpTopic> all, String lang) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _HelpSectionScreen(
          section: section,
          topics: [for (final t in all) if (t.section == section.id) t],
          open: (topic) => _openTopic(topic, all, lang),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final lang = phoneHelpLanguage(ref, context);
    final topics = phoneHelpTopics(context, ref, lang);
    final sections = _sectionsFor(topics, lang, _phoneSectionTitles(context, lang));
    if (!_opened && widget.topic != null) {
      // The topic's page goes over the index on arrival, so Back lands on the index.
      _opened = true;
      final t = topics.where((t) => t.id == widget.topic).firstOrNull;
      if (t != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _openTopic(t, topics, lang, anchor: widget.anchor, backLabel: context.l10n.helpTitle);
        });
      }
    }
    final words = helpQueryWords(_query.text);
    final searching = words.isNotEmpty;
    final hits = searching ? [for (final x in topics) if (helpMatches(x, words)) x] : topics;
    // Nobody has written the help in this language yet: it shows in English.
    final english = !helpTranslated(lang);
    final tipsHidden = ref.watch(tipsHiddenProvider);
    final version = ref.watch(appVersionProvider);

    // The language switch stays at the top, under the search, while the sections scroll: it is
    // not part of the list.
    final languageRow = Padding(
      padding: const EdgeInsets.fromLTRB(Kit.gutter, 7, Kit.gutter / 2, 7),
      child: Row(
        children: [
          Expanded(child: english ? Text(l.helpEnglishOnly, style: KitType.rowSub.copyWith(color: t.dim)) : const SizedBox.shrink()),
          kitId(TrustIds.helpLanguage, HelpLanguageSwitch(current: lang)),
        ],
      ),
    );

    final List<Widget> body = searching
        ? [
            Padding(
              padding: const EdgeInsets.fromLTRB(Kit.gutter, Kit.gutter, Kit.gutter, Kit.gutter / 2),
              child: Text(
                hits.isEmpty ? l.helpNoMatch(_query.text.trim()) : l.helpMatchCount(hits.length),
                style: KitType.rowSub.copyWith(color: t.dim),
              ),
            ),
            if (hits.isNotEmpty)
              KitGroup(
                children: [
                  for (final x in hits)
                    _topicRow(
                      context,
                      x,
                      words: words,
                      overline: sections.firstWhere((s) => s.id == x.section).title,
                      onTap: () => _openTopic(x, topics, lang, backLabel: l.helpTitle),
                    ),
                ],
              ),
          ]
        : [
            KitGroup(
              children: [
                for (final s in sections)
                  KitRow(
                    size: KitRowSize.settings,
                    leading: KitIconWell(_sectionIcon(s.id), color: t.accentText, iconSize: 20),
                    title: s.title,
                    chevron: true,
                    semanticsId: TrustIds.helpSection,
                    onTap: () => _openSection(s, topics, lang),
                  ),
              ],
            ),
            const SizedBox(height: Kit.groupGap + 2),
            KitGroup(
              children: [
                KitRow(
                  key: helpShowTourKey,
                  size: KitRowSize.settings,
                  leading: KitIconWell(KitIcons.play, color: t.accentText, iconSize: 20),
                  title: l.tourPhoneShowAgain,
                  chevron: true,
                  semanticsId: TrustIds.helpTour,
                  onTap: () => startPhoneTour(ref),
                ),
                if (tipsHidden)
                  KitRow(
                    key: helpShowTipsKey,
                    size: KitRowSize.settings,
                    leading: KitIconWell(Icons.lightbulb_outline_rounded, color: t.accent),
                    title: l.settingsShowTipsAgain,
                    semanticsId: TrustIds.helpTips,
                    onTap: () async {
                      await ref.read(appSettingsProvider.notifier).showTipsAgain();
                      ref.read(noticeProvider.notifier).show(l.settingsShowTipsAgainDone, level: NoticeLevel.success);
                    },
                  ),
              ],
            ),
          ];

    // Pinned under the list, so the feedback entry and About are never below the view or under
    // the list's bottom fade, on a 360 x 640 phone too.
    final footer = KitGroup(
      children: [
        PhoneTourTarget(
          id: 'tour-help-feedback',
          child: KitRow(
            key: helpFeedbackKey,
            size: KitRowSize.settings,
            leading: KitIconWell(KitIcons.message, color: t.accentText, iconSize: 20),
            title: l.settingsSendFeedback,
            chevron: true,
            semanticsId: TrustIds.helpReport,
            onTap: () => openFeedback(context),
          ),
        ),
        KitRow(
          size: KitRowSize.settings,
          title: l.phoneSettingsAboutRow,
          value: version.hasValue ? version.value : null,
          chevron: true,
          semanticsId: TrustIds.helpAbout,
          onTap: () => openSettingsSection(context, SettingsSection.about, backLabel: l.helpTitle),
        ),
      ],
    );

    return SlotScaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: phoneFrameBreakpoint),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KitPageHeader(
                  backLabel: widget.backLabel ?? l.phoneKitBack,
                  onBack: () => Navigator.of(context).maybePop(),
                  title: l.helpTitle,
                  bottomGap: 12,
                  onHelp: () => showKitHelp(
                    context,
                    title: l.helpTitle,
                    lines: [l.phoneSettingsHelpHelp1, l.phoneSettingsHelpHelp2],
                    sheetId: TrustIds.settingsHelpSheet,
                  ),
                  helpId: TrustIds.helpHelp,
                  backId: TrustIds.helpBack,
                ),
                PhoneTourTarget(
                  id: 'tour-help-search',
                  child: KitSearchField(
                    key: helpSearchKey,
                    controller: _query,
                    hint: l.helpSearchHint,
                    onChanged: (_) => setState(() {}),
                    semanticsId: TrustIds.helpSearch,
                  ),
                ),
                if (!searching) languageRow,
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: Kit.gutter),
                    children: body,
                  ),
                ),
                if (!searching) Padding(padding: const EdgeInsets.only(top: 8, bottom: Kit.gutter / 2), child: footer),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The icon of a Help section on the index.
IconData _sectionIcon(String id) => switch (id) {
  'start' => KitIcons.flag,
  'how' => KitIcons.exchange,
  'network' => KitIcons.network,
  'safety' => KitIcons.security,
  'maintenance' => KitIcons.tools,
  'trouble' => KitIcons.error,
  _ => KitIcons.devices,
};

/// One section: its lede under the title and its topics as rows.
class _HelpSectionScreen extends StatelessWidget {
  const _HelpSectionScreen({required this.section, required this.topics, required this.open});

  final HelpSection section;
  final List<HelpTopic> topics;
  final void Function(HelpTopic topic) open;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    return SlotScaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: phoneFrameBreakpoint),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KitPageHeader(
                  backLabel: l.helpTitle,
                  onBack: () => Navigator.of(context).maybePop(),
                  title: section.title,
                  backId: TrustIds.helpBack,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: Kit.gutter * 2),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(Kit.gutter, 0, Kit.gutter, Kit.gutter),
                        child: Text(section.lede, style: KitType.body.copyWith(color: t.dim)),
                      ),
                      KitGroup(children: [for (final x in topics) _topicRow(context, x, onTap: () => open(x))]),
                      const SizedBox(height: Kit.groupGap),
                      const _ReportRow(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One topic as a row: its title, its one-line answer under it (the search's words marked), a
/// chevron. [overline] names the section a search hit belongs to.
Widget _topicRow(BuildContext context, HelpTopic topic, {List<String> words = const [], String? overline, required VoidCallback onTap}) {
  final t = context.tokens;
  return KitRow(
    size: KitRowSize.list,
    title: topic.title,
    subtitleWidget: Text.rich(
      markedSpan(topic.short, words, KitType.rowSub.copyWith(color: t.dim), t),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
    subtitleLines: 2,
    chevron: true,
    semanticsId: TrustIds.helpTopic,
    onTap: onTap,
  );
}

/// The key of the Send feedback row at the top of Help, for tests.
const Key helpFeedbackKey = ValueKey('help-feedback');

/// The key of the Show tips again row, for tests.
const Key helpShowTipsKey = ValueKey('help-show-tips');

/// The key of the Show the tour again row, for tests.
const Key helpShowTourKey = ValueKey('help-show-tour');

/// [text] with every occurrence of [words] marked in the accent's soft colour.
TextSpan markedSpan(String text, List<String> words, TextStyle style, WalletTokens t) {
  if (words.isEmpty) return TextSpan(text: text, style: style);
  final low = text.toLowerCase();
  final hits = <(int, int)>[];
  for (final w in words) {
    var i = helpWordStart(low, w);
    while (i >= 0) {
      hits.add((i, i + w.length));
      i = helpWordStart(low, w, i + w.length);
    }
  }
  hits.sort((a, b) => a.$1.compareTo(b.$1));
  final spans = <TextSpan>[];
  var pos = 0;
  for (final (s, e) in hits) {
    if (s < pos) continue;
    if (s > pos) spans.add(TextSpan(text: text.substring(pos, s)));
    spans.add(TextSpan(
      text: text.substring(s, e),
      style: TextStyle(backgroundColor: t.accentSoft, color: t.text),
    ));
    pos = e;
  }
  if (pos < text.length) spans.add(TextSpan(text: text.substring(pos)));
  return TextSpan(style: style, children: spans);
}

/// Bottom of a section and of every topic: the way to say what was unclear.
class _ReportRow extends StatelessWidget {
  const _ReportRow({this.margin = const EdgeInsets.symmetric(horizontal: Kit.gutter)});

  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    return KitGroup(
      margin: margin,
      children: [
        KitRow(
          size: KitRowSize.list,
          leading: KitIconWell(KitIcons.message, color: t.accentText, iconSize: 20),
          title: l.settingsSendFeedback,
          chevron: true,
          semanticsId: TrustIds.helpReport,
          onTap: () => openFeedback(context),
        ),
      ],
    );
  }
}

/// One topic as a page: the section as an overline, the title, the short answer, the body,
/// the handshake sheet for the handshake topic, then the section's other topics. With [anchor],
/// the page arrives scrolled to that heading ([HelpBlock.anchor]).
class HelpTopicScreen extends StatefulWidget {
  const HelpTopicScreen({super.key, required this.topic, required this.section, this.related = const [], this.anchor, this.backLabel});

  final HelpTopic topic;
  final HelpSection section;
  final List<HelpTopic> related;
  final String? anchor;

  /// Where Back goes, in words: the section's title unless the topic opened from the index.
  final String? backLabel;

  @override
  State<HelpTopicScreen> createState() => _HelpTopicScreenState();
}

class _HelpTopicScreenState extends State<HelpTopicScreen> {
  HelpTopic get topic => widget.topic;
  HelpSection get section => widget.section;
  List<HelpTopic> get related => widget.related;

  /// The requested heading's key, once it is built.
  final _anchorKey = GlobalKey(debugLabel: 'help anchor');
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.anchor != null && topic.body.any((b) => b.anchor == widget.anchor)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToAnchor(0));
    }
  }

  /// Scrolls until the heading is built and then to it: the page is a lazy list, so a heading
  /// below the first screen has no context until the list reaches it.
  void _scrollToAnchor(int attempt) {
    if (!mounted) return;
    final ctx = _anchorKey.currentContext;
    final instant = MediaQuery.of(context).disableAnimations;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: instant || attempt > 0 ? Duration.zero : const Duration(milliseconds: 250), curve: Curves.easeOut);
      return;
    }
    if (attempt > 20) return;
    final scroll = _scroll;
    if (!scroll.hasClients) return;
    final pos = scroll.position;
    if (pos.pixels >= pos.maxScrollExtent) return;
    scroll.jumpTo((pos.pixels + pos.viewportDimension).clamp(0, pos.maxScrollExtent).toDouble());
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToAnchor(attempt + 1));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final body = KitType.body.copyWith(color: t.text, height: 1.45);
    return SlotScaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: phoneFrameBreakpoint),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KitPageHeader(
                  backLabel: widget.backLabel ?? section.title,
                  onBack: () => Navigator.of(context).maybePop(),
                  title: l.helpTitle,
                  backId: TrustIds.helpBack,
                ),
                Expanded(
                  child: PrimaryScrollController(
                    controller: _scroll,
                    child: ListView(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(Kit.gutter, 0, Kit.gutter, Kit.gutter * 2),
                      children: [
                        Semantics(header: true, child: Text(topic.title, style: KitType.pageTitle)),
                        const SizedBox(height: 8),
                        Text(topic.short, style: KitType.body.copyWith(color: t.dim, height: 1.4)),
                        const SizedBox(height: 12),
                        Divider(height: 1, color: t.line),
                        const SizedBox(height: 16),
                        if (topic.devices) ...[const PhoneSyncDiagram(), const SizedBox(height: 20)],
                        if (topic.id == HelpId.linkExample) ...[const LinkExampleDiagram(), const SizedBox(height: 20)],
                        // Network modes: the picture of what each mode lets out, at the wallet's own mode.
                        if (topic.id == HelpId.modes) ...[
                          Consumer(builder: (context, ref, _) => NetworkModesDiagram(initial: ref.watch(networkModeProvider))),
                          const SizedBox(height: 24),
                        ],
                        // The topic's text is selectable with a long press, and copies from the handle menu.
                        SelectionArea(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final (i, b) in topic.body.indexed) ...[
                                HelpBlockView(
                                  key: b.anchor.isNotEmpty && b.anchor == widget.anchor ? _anchorKey : null,
                                  block: b,
                                  style: body,
                                ),
                                // Posting: the picture of the two ways after the first paragraph,
                                // on the way the wallet posts with now.
                                if (i == 0 && topic.id == HelpId.posting) ...[
                                  SelectionContainer.disabled(
                                    child: Consumer(
                                      builder: (context, ref, _) => PostingPicture(
                                        initial: ref.read(appSettingsProvider).value?.postWay ?? PostWay.stem,
                                        palette: PostingPalette.phone(t),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              ],
                            ],
                          ),
                        ),
                        if (topic.devices) ...[const SizedBox(height: 4), const PhoneSyncStatus(), const SizedBox(height: 12)],
                        if (topic.handshake)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.play_circle_outline),
                              label: Text(l.helpShowHandshake),
                              onPressed: () => showHandshakeSheet(context),
                            ),
                          ),
                        if (related.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          KitGroupLabel(l.helpMoreInSection, inset: 4),
                          KitGroup(
                            margin: EdgeInsets.zero,
                            children: [
                              for (final r in related)
                                _topicRow(
                                  context,
                                  r,
                                  onTap: () => Navigator.of(context).pushReplacement(
                                    MaterialPageRoute<void>(
                                      builder: (_) => HelpTopicScreen(
                                        topic: r,
                                        section: section,
                                        related: [topic, for (final x in related) if (x != r) x],
                                        backLabel: widget.backLabel,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                        const SizedBox(height: Kit.groupGap),
                        const _ReportRow(margin: EdgeInsets.zero),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A paragraph or a list of a topic's body. A term is bold; a place is a link that goes
/// there when the phone has that screen ([helpPlaceGoes] and [openHelpPlace]), else it reads as
/// a term.
class HelpBlockView extends StatelessWidget {
  const HelpBlockView({super.key, required this.block, required this.style});

  final HelpBlock block;
  final TextStyle style;

  TextSpan _rich(BuildContext context, String text) {
    final t = context.tokens;
    return TextSpan(
      style: style,
      children: [
        for (final p in helpInline(text))
          if (p.place && helpPlaceGoes(p.target, prefs: AdvancedOptions.of(context)))
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: _PlaceLink(text: p.text, target: p.target, style: style),
            )
          else
            TextSpan(
              text: p.text,
              style: p.term || p.place ? style.copyWith(color: t.text, fontWeight: FontWeight.w600) : null,
            ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = EdgeInsets.only(bottom: 12);
    if (block.kind == HelpBlockKind.h) {
      return Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: Semantics(header: true, child: Text(block.text, style: KitType.sectionHead.copyWith(color: context.tokens.text))),
      );
    }
    if (block.kind == HelpBlockKind.p) {
      return Padding(padding: gap, child: Text.rich(_rich(context, block.text)));
    }
    final t = context.tokens;
    return Padding(
      padding: gap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, item) in block.items.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    child: Text(
                      block.kind == HelpBlockKind.ol ? '${i + 1}.' : '•',
                      style: style.copyWith(color: t.accentText, fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                  ),
                  Expanded(child: Text.rich(_rich(context, item))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PlaceLink extends StatelessWidget {
  const _PlaceLink({required this.text, required this.target, required this.style});

  /// What the link says, and the English place it goes to.
  final String text;
  final String target;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      link: true,
      child: InkWell(
        onTap: () => openHelpPlace(context, target),
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            text,
            style: style.copyWith(
              color: t.accentText,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.underline,
              decorationColor: t.accentText.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }
}

/// Where a place in Help goes on the phone.
enum HelpPhonePlace { receive, send, activity, outputs, contacts, invoices, settings, security, privacyNetwork, wallet, linkedDevices, transactions, display, about }

/// The rows of each Settings page that Help names: `Settings › This wallet › Recheck balance`.
const _settingsPlaces = <String, (HelpPhonePlace, Set<String>)>{
  'Security': (HelpPhonePlace.security, {'Back up recovery phrase'}),
  'Network & privacy': (HelpPhonePlace.privacyNetwork, {'Tor only', 'Node', 'Legacy Epicbox'}),
  'This wallet': (HelpPhonePlace.wallet, {'Export wallet data', 'Recheck balance', 'Invoices'}),
  // Linked devices is a row of the Settings page itself, below Network & privacy (item 10).
  'Linked devices': (HelpPhonePlace.linkedDevices, <String>{}),
  'Transactions': (HelpPhonePlace.transactions, {'Send defaults'}),
  // The same page under its title, where Help names the send defaults (Post payments).
  'Payments': (HelpPhonePlace.transactions, <String>{}),
  'Appearance': (HelpPhonePlace.display, <String>{}),
  'About': (HelpPhonePlace.about, <String>{}),
};

/// The sub-places of the screens Help names, under their first word.
const _screenPlaces = <String, (HelpPhonePlace, Set<String>)>{
  'Receive': (HelpPhonePlace.receive, {'Direct · File', 'Direct · QR'}),
  'Send': (HelpPhonePlace.send, <String>{}),
  'Activity': (HelpPhonePlace.activity, <String>{}),
  'Outputs': (HelpPhonePlace.outputs, {'Manage outputs'}),
  'Contacts': (HelpPhonePlace.contacts, <String>{}),
  'Invoices': (HelpPhonePlace.invoices, {'To pay', 'Requests you sent'}),
};

/// The screen the phone shows for [place] (the English place a help link carries), or null when
/// it has none: such a place must not be written as a link.
HelpPhonePlace? helpPlaceDestination(String place) {
  final parts = [for (final p in place.split('›')) p.trim()];
  final root = parts.first;
  if (root == 'Settings') {
    if (parts.length == 1) return HelpPhonePlace.settings;
    final page = _settingsPlaces[parts[1]];
    if (page == null || parts.length > 3) return null;
    if (parts.length == 3 && !page.$2.contains(parts[2])) return null;
    return page.$1;
  }
  final screen = _screenPlaces[root];
  if (screen == null || parts.length > 2) return null;
  if (parts.length == 2 && !screen.$2.contains(parts[1])) return null;
  return screen.$1;
}

/// Whether the phone can go to [place] from Help: it has the screen and Advanced ([prefs]) shows
/// it (Outputs needs the Outputs switch); no [prefs] allows
/// everything. A place of a hidden part reads as a term instead of a link.
bool helpPlaceGoes(String place, {AdvancedPrefs? prefs}) {
  final to = helpPlaceDestination(place);
  if (to == null) return false;
  if (to == HelpPhonePlace.outputs && prefs != null && !prefs.has(AdvancedFeature.outputs)) return false;
  return true;
}

/// Goes to [place]: a shell tab closes Help; a screen or a Settings page opens over it.
void openHelpPlace(BuildContext context, String place) {
  final navigator = Navigator.of(context);
  final back = context.l10n.helpTitle;
  switch (helpPlaceDestination(place)) {
    case null:
      return;
    case HelpPhonePlace.receive:
      showShellFlow(context, ShellFlow.receive);
    case HelpPhonePlace.send:
      showShellFlow(context, ShellFlow.send);
    case HelpPhonePlace.activity:
      navigator.push<void>(MaterialPageRoute<void>(builder: (_) => const HistoryScreen()));
    case HelpPhonePlace.outputs:
      navigator.push<void>(MaterialPageRoute<void>(builder: (_) => const OutputsScreen()));
    case HelpPhonePlace.contacts:
      navigator.push<void>(MaterialPageRoute<void>(builder: (_) => const ContactsScreen()));
    case HelpPhonePlace.invoices:
      navigator.push<void>(MaterialPageRoute<void>(builder: (_) => const InvoicesScreen()));
    case HelpPhonePlace.settings:
      navigator.push<void>(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
    case HelpPhonePlace.security:
      openSettingsSection(context, SettingsSection.security, backLabel: back);
    case HelpPhonePlace.privacyNetwork:
      openSettingsSection(context, SettingsSection.privacyNetwork, backLabel: back);
    case HelpPhonePlace.wallet:
      openSettingsSection(context, SettingsSection.wallet, backLabel: back);
    case HelpPhonePlace.linkedDevices:
      navigator.push<void>(MaterialPageRoute<void>(builder: (_) => const LinkedDevicesScreen()));
    case HelpPhonePlace.transactions:
      openSettingsSection(context, SettingsSection.transactions, backLabel: back);
    case HelpPhonePlace.display:
      openSettingsSection(context, SettingsSection.display, backLabel: back);
    case HelpPhonePlace.about:
      openSettingsSection(context, SettingsSection.about, backLabel: back);
  }
}
