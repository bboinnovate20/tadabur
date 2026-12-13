import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../components/platform/app_loading.dart';
import '../../components/screen_tint.dart';
import '../../components/segmented_control.dart';
import '../../data/hadith/hadith_providers.dart';
import '../../data/hadith/hadith_text.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cards/card_screens.dart' show duaCardItem;
import '../home/home_screen.dart' show homeTabBarSpace;
import '../home/home_state.dart' show clockProvider;
import '../quran/ayah_options.dart' show showTextOptions;
import '../quran/quran_sheet.dart' show showQuranSheet;
import '../quran/widgets/quran_widgets.dart' show PackGate;
import '../search/books_search.dart'
    show AskAiButton, BooksAnswerView, booksSearchProvider;
import '../search/search_screen.dart' show SearchIcon, SearchPill;
import 'daily_duas.dart';
import 'hadith_detail.dart' show hadithOfDay, hadithOfDayBook, hadithRoute;
import 'hadith_reading.dart';

/// Hero tag shared by the Hadith tab's search pill and the search field.
const hadithSearchHeroTag = 'hadith-search';

/// The Hadith tab (Figma 21, 21b): the books of sunnah.com, and the duas found
/// in them by book, with categories at the top that gather duas from every
/// book. Text comes only from the hadith pack.

/// A hadith on sunnah.com by its number there (`muslim:8a`; the first of
/// "272, 273").
Uri sunnahLink(String book, String number) => Uri.parse(
  'https://sunnah.com/$book:${number.split(',').first.replaceAll(' ', '')}',
);

/// Where the person last read in each book: the chapter.

class HadithTab extends ConsumerStatefulWidget {
  const HadithTab({super.key});

  @override
  ConsumerState<HadithTab> createState() => _HadithTabState();
}

class _HadithTabState extends ConsumerState<HadithTab> {
  var _duas = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final pad = MediaQuery.viewPaddingOf(context);
    final g = t.space.gutter;
    // The title, the switch and each part's own top stay put; only the list
    // under them scrolls.
    return ColoredBox(
      color: ScreenTint.bg(context),
      child: PackGate(
        packId: sunnahPackId,
        ready: (context) => Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(g, pad.top + 12, g, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l.tabHadith,
                        style: t.text.displayL.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: 16),
                      SegmentedControl<bool>(
                        segments: [
                          (value: false, label: l.hadithTab),
                          (value: true, label: l.duasTab),
                        ],
                        selected: _duas,
                        onChanged: (v) => setState(() => _duas = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(child: _duas ? const _Duas() : const _Books()),
              ],
            ),
            // Search sits just above the tab bar, as on the Quran tab.
            Positioned(
              left: 16,
              right: 16,
              bottom: pad.bottom + homeTabBarSpace - 12,
              child: SearchPill(
                hint: l.hadithSearchHint,
                route: '/hadith/search',
                heroTag: hadithSearchHeroTag,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A part of the tab: [top] stays put (it scrolls on its own only when large
/// text makes it taller than half the screen) and [list] scrolls under it.
Widget _fixedTop(Widget top, Widget list) => LayoutBuilder(
  builder: (context, box) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ConstrainedBox(
        constraints: BoxConstraints(maxHeight: box.maxHeight / 2),
        child: SingleChildScrollView(child: top),
      ),
      Expanded(child: list),
    ],
  ),
);

/// The scrolling list under a part's fixed top, clear of the tab bar.
Widget _scrollList(BuildContext context, List<Widget> children) {
  final g = context.tokens.space.gutter;
  return ListView(
    padding: EdgeInsets.fromLTRB(
      g,
      0,
      g,
      MediaQuery.viewPaddingOf(context).bottom + homeTabBarSpace + 72,
    ),
    children: children,
  );
}

class _Books extends ConsumerWidget {
  const _Books();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final books = ref.watch(hadithBooksProvider).value ?? const <BookData>[];
    return _fixedTop(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: t.space.gutter),
            child: const _HadithOfTheDay(),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(t.space.gutter, 20, t.space.gutter, 8),
            child: Text(
              l.hadithBooks,
              style: t.text.overline.copyWith(color: c.muted),
            ),
          ),
        ],
      ),
      _scrollList(context, [
        for (final b in books) ...[
          _Tile(
            title: b.nameEn,
            arabic: b.nameAr,
            sub: l.hadithCount(b.hadithCount),
            onTap: () => context.push('/hadith/book/${b.bookId}'),
          ),
          const SizedBox(height: 10),
        ],
      ]),
    );
  }
}

/// One hadith from Nawawi's Forty, a different one each day.
class _HadithOfTheDay extends ConsumerWidget {
  const _HadithOfTheDay();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final h = ref
        .watch(hadithInBookProvider((hadithOfDayBook, hadithOfDay(now))))
        .value;
    if (h == null) return const SizedBox.shrink();
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(t.radius.card),
        onTap: () => context.push(hadithRoute(h.hadithId)),
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(t.radius.card),
            gradient: LinearGradient(colors: [c.hero1, c.hero2]),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Text(
                l.hadithOfTheDay.toUpperCase(),
                style: t.text.overline.copyWith(color: c.goldhi),
              ),
              Text(
                h.arabic,
                textDirection: TextDirection.rtl,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: t.text.arabicM.copyWith(color: c.onhero, height: 1.9),
              ),
              Text(
                h.english,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: t.text.bodyM.copyWith(color: c.onhero),
              ),
              Text(
                l.hadithRef('Nawawi 40', h.number),
                style: t.text.caption.copyWith(
                  color: c.onhero.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Duas: rows of daily occasions (Hisn al-Muslim) and topics, each
/// scrolling sideways with "View all" fixed at its end; the books scroll below.
class _Duas extends ConsumerWidget {
  const _Duas();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final occasions =
        ref.watch(dailyOccasionsProvider).value ?? const <DailyOccasionData>[];
    final tags = ref.watch(duaLabelsProvider('tag')).value ?? const [];
    final books = ref.watch(duaBooksProvider).value ?? const [];
    void openLabel(LabelsResult x) =>
        context.push('/hadith/duas/${Uri.encodeComponent(x.labelId)}');
    // Until the hadith duas are reviewed: Hisn al-Muslim's occasions only.
    if (!hadithDuasReviewed) {
      return _scrollList(context, [const DailyOccasions()]);
    }
    return _fixedTop(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ChipRow(
            title: l.duasDaily,
            chips: [
              for (final o in occasions)
                (
                  label: '${o.nameEn} · ${o.duaCount}',
                  onTap: () => context.push('/hadith/daily/${o.occasionId}'),
                ),
            ],
          ),
          _ChipRow(
            title: l.duaTopics,
            chips: [
              for (final x in tags)
                if (x.duaCount > 0)
                  (label: '${x.en} · ${x.duaCount}', onTap: () => openLabel(x)),
            ],
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(t.space.gutter, 16, t.space.gutter, 8),
            child: Text(
              l.duaByBook,
              style: t.text.overline.copyWith(color: c.muted),
            ),
          ),
        ],
      ),
      _scrollList(context, [
        for (final b in books) ...[
          _Tile(
            title: b.nameEn,
            arabic: b.nameAr,
            sub: l.duaCount(b.duaCount),
            onTap: () => context.push('/hadith/duas/book:${b.bookId}'),
          ),
          const SizedBox(height: 10),
        ],
      ]),
    );
  }
}

typedef _Chip = ({String label, VoidCallback onTap});

/// Chips scrolling sideways, and a "View all" icon that stays at the end,
/// opening every chip in a sheet titled [title].
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.title, required this.chips});
  final String title;
  final List<_Chip> chips;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    if (chips.isEmpty) return const SizedBox.shrink();
    Widget chip(_Chip x, {VoidCallback? before}) => ActionChip(
      label: Text(x.label),
      backgroundColor: c.surface,
      side: BorderSide(color: c.line),
      onPressed: () {
        HapticFeedback.selectionClick();
        before?.call();
        x.onTap();
      },
    );
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsetsDirectional.only(start: t.space.gutter),
              itemCount: chips.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => Center(child: chip(chips[i])),
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(end: t.space.gutter - 8),
            child: IconButton(
              tooltip: '${l.viewAll}: $title',
              icon: Icon(Icons.expand_more_rounded, color: c.accent),
              onPressed: () => showQuranSheet<void>(
                context: context,
                title: title,
                builder: (sheet) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final x in chips)
                        chip(x, before: () => Navigator.of(sheet).pop()),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.title,
    required this.arabic,
    required this.sub,
    required this.onTap,
  });
  final String title, arabic, sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(t.radius.card),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Ink(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          decoration: ScreenTint.cardDecoration(context),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(title, style: t.text.labelL.copyWith(color: c.ink)),
                    Text(
                      arabic,
                      textDirection: TextDirection.rtl,
                      style: t.text.arabicM.copyWith(
                        color: c.accent,
                        fontSize: 20,
                        height: 1.5,
                      ),
                    ),
                    Text(sub, style: t.text.caption.copyWith(color: c.muted)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// A book (Figma 22): continue reading, then its chapters. The English title
/// moves into the top bar once it scrolls away; the Arabic title stays on the page.
class HadithBookScreen extends ConsumerStatefulWidget {
  const HadithBookScreen({super.key, required this.book});
  final String book;

  @override
  ConsumerState<HadithBookScreen> createState() => _HadithBookScreenState();
}

class _HadithBookScreenState extends ConsumerState<HadithBookScreen> {
  final _titleKey = GlobalKey();
  final _scroll = ScrollController();
  var _pinned = false;
  double _titleExtent = 34;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  /// The English title has scrolled up under the top bar.
  void _onScroll() {
    final box = _titleKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.attached && box.hasSize) {
      _titleExtent = box.size.height;
    }
    final pin = _scroll.offset > _titleExtent - 4;
    if (pin != _pinned && mounted) setState(() => _pinned = pin);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final b = ref.watch(hadithBookProvider(widget.book)).value;
    final chapters = ref.watch(chaptersProvider(widget.book)).value ?? const [];
    final name = b?.nameEn ?? '';
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: AnimatedOpacity(
          key: const ValueKey('book-title-bar'),
          opacity: _pinned && name.isNotEmpty ? 1 : 0,
          duration: const Duration(milliseconds: 180),
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.text.labelL.copyWith(color: c.ink),
          ),
        ),
      ),
      body: ListView(
        controller: _scroll,
        padding: EdgeInsets.fromLTRB(
          t.space.gutter,
          0,
          t.space.gutter,
          MediaQuery.viewPaddingOf(context).bottom + 24,
        ),
        children: [
          if (b != null) ...[
            Text(
              b.nameEn,
              key: _titleKey,
              style: t.text.displayL.copyWith(color: c.ink),
            ),
            Text(
              b.nameAr,
              textDirection: TextDirection.rtl,
              style: t.text.arabicL.copyWith(color: c.accent, height: 1.5),
            ),
            Text(
              '${b.authorEn} · ${l.hadithCount(b.hadithCount)} · sunnah.com',
              style: t.text.caption.copyWith(color: c.muted),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            l.hadithChapters,
            style: t.text.overline.copyWith(color: c.muted),
          ),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: ScreenTint.cardDecoration(context),
            child: Material(
              color: Colors.transparent,
              child: Column(
                children: [
                  for (final (i, ch) in chapters.indexed)
                    ListTile(
                      leading: CircleAvatar(
                        radius: 15,
                        backgroundColor: c.goldsoft,
                        child: Text(
                          '${i + 1}',
                          style: t.text.labelM.copyWith(color: c.goldink),
                        ),
                      ),
                      title: Text(
                        ch.nameEn,
                        style: t.text.labelL.copyWith(color: c.ink),
                      ),
                      subtitle: Text(
                        l.hadithRange(ch.firstN, ch.lastN),
                        style: t.text.caption.copyWith(color: c.muted),
                      ),
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: c.muted,
                      ),
                      onTap: () => context.push(
                        '/hadith/book/${widget.book}/${ch.chapterId}',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A chapter's hadith (Figma 23): number, narrator, Arabic, English, and
/// where it is on sunnah.com.
class HadithChapterScreen extends ConsumerStatefulWidget {
  const HadithChapterScreen({
    super.key,
    required this.book,
    required this.chapter,
  });
  final String book;
  final int chapter;

  @override
  ConsumerState<HadithChapterScreen> createState() =>
      _HadithChapterScreenState();
}

class _HadithChapterScreenState extends ConsumerState<HadithChapterScreen> {
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final b = ref.watch(hadithBookProvider(widget.book)).value;
    final chapter = (ref.watch(chaptersProvider(widget.book)).value ?? const [])
        .where((x) => x.chapterId == widget.chapter)
        .firstOrNull;
    final hadith = ref.watch(
      chapterHadithProvider((widget.book, widget.chapter)),
    );
    final list = hadith.value ?? const <HadithData>[];
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        centerTitle: true,
        title: Column(
          children: [
            Text(
              chapter?.nameEn ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.text.labelL.copyWith(color: c.ink),
            ),
            Text(
              b?.nameEn ?? '',
              style: t.text.caption.copyWith(color: c.muted),
            ),
          ],
        ),
      ),
      // Never a blank page: loading, or why nothing could be shown.
      body: list.isEmpty
          ? Center(
              child: hadith.isLoading
                  ? const AppLoading()
                  : Text(
                      hadith.hasError ? l.hadithChapterFailed : l.hadithNone,
                      style: t.text.bodyM.copyWith(color: c.muted),
                    ),
            )
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                MediaQuery.viewPaddingOf(context).bottom + 24,
              ),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) => HadithReadMarker(
                key: ValueKey(list[i].hadithId),
                hadith: list[i],
                child: HadithCard(
                  hadith: list[i],
                  bookName: b?.nameEn ?? '',
                  link: sunnahLink(widget.book, list[i].number),
                  linkLabel: l.hadithOnSunnah,
                ),
              ),
            ),
    );
  }
}

/// One hadith: number, narrator, the Arabic (large and legible), the English.
class HadithCard extends StatelessWidget {
  const HadithCard({
    super.key,
    required this.hadith,
    required this.bookName,
    this.link,
    this.linkLabel,
    this.highlight,
  });
  final HadithData hadith;

  final String bookName;
  final Uri? link;
  final String? linkLabel;

  /// A part of the Arabic to mark (a dua inside the hadith), as [start, end).
  final (int, int)? highlight;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final h = hadith;
    final arabicStyle = t.text.arabicM.copyWith(
      color: c.ink,
      fontSize: 24,
      height: 2.0,
    );
    final hl = highlight;
    // A tap: save, share or copy it.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showTextOptions(
        context,
        arabic: h.arabic.trim(),
        translation: h.english,
        reference: '$bookName ${h.number}',
        saveKind: 'hadith',
        saveRef: '${h.hadithId}',
        open: (
          AppLocalizations.of(context).hadithOpen,
          hadithRoute(h.hadithId),
        ),
      ),
      child: DecoratedBox(
        decoration: ScreenTint.cardDecoration(context),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Row(
                spacing: 10,
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: c.goldsoft,
                    child: Text(
                      h.inChapter.toString(),
                      style: t.text.labelM.copyWith(
                        color: c.goldink,
                        fontSize: h.inChapter > 999 ? 9 : 12,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      h.narratorEn.trim(),
                      style: t.text.caption.copyWith(color: c.muted),
                    ),
                  ),
                ],
              ),
              Text.rich(
                hl == null
                    ? TextSpan(text: h.arabic.trim())
                    : TextSpan(
                        children: [
                          TextSpan(text: h.arabic.substring(0, hl.$1)),
                          TextSpan(
                            text: h.arabic.substring(hl.$1, hl.$2),
                            style: TextStyle(
                              color: c.accent,
                              backgroundColor: c.accentsoft,
                            ),
                          ),
                          TextSpan(text: h.arabic.substring(hl.$2)),
                        ],
                      ),
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: arabicStyle,
              ),
              Text(
                h.english,
                style: t.text.bodyL.copyWith(color: c.ink, height: 1.55),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: c.goldsoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$bookName ${h.number}',
                      style: t.text.labelM.copyWith(color: c.goldink),
                    ),
                  ),
                  // sunnah.com's grade, as given.
                  if (h.gradeEn.isNotEmpty)
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(start: 8),
                        child: Text(
                          h.gradeEn,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.text.caption.copyWith(color: c.muted),
                        ),
                      ),
                    ),
                  const Spacer(),
                  if (link case final url?)
                    TextButton.icon(
                      onPressed: () =>
                          launchUrl(url, mode: LaunchMode.externalApplication),
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: Text(linkLabel ?? ''),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Duas of a book (`book:bukhari`) or with a label (`tag:grief`).
class DuaListScreen extends ConsumerWidget {
  const DuaListScreen({super.key, required this.listKey});
  final String listKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final duas = ref.watch(duaListProvider(listKey)).value ?? const [];
    final links = ref.watch(dailyLinksProvider).value ?? const {};
    final isBook = listKey.startsWith('book:');
    final title = isBook
        ? ref.watch(hadithBookProvider(listKey.substring(5))).value?.nameEn
        : [
            for (final k in const ['category', 'tag', 'usage'])
              ...?ref.watch(duaLabelsProvider(k)).value,
          ].where((x) => x.labelId == listKey).firstOrNull?.en;
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        title: Text(title ?? '', style: t.text.displayM.copyWith(color: c.ink)),
      ),
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          MediaQuery.viewPaddingOf(context).bottom + 24,
        ),
        itemCount: duas.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          if (i == 0) {
            return Text(
              l.duaCount(duas.length),
              style: t.text.caption.copyWith(color: c.muted),
            );
          }
          final d = duas[i - 1];
          return DuaListItem(
            arabic: Text(
              d.arabic.trim(),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: t.text.arabicM.copyWith(
                color: c.ink,
                fontSize: 23,
                height: 1.9,
              ),
            ),
            translation: links[d.duaId]?.translation,
            onTap: () => context.push('/hadith/dua/${d.duaId}'),
          );
        },
      ),
    );
  }
}

/// One dua: its words, what it is for, and every hadith it is found in.
class DuaScreen extends ConsumerWidget {
  const DuaScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final d = ref.watch(duaProvider(id)).value;
    final labels = ref.watch(duaLabelsOfProvider(id)).value ?? const [];
    final sources = ref.watch(duaSourcesProvider(id)).value ?? const [];
    final hisn = (ref.watch(dailyLinksProvider).value ?? const {})[id];
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(backgroundColor: ScreenTint.bg(context)),
      body: d == null
          ? const SizedBox.shrink()
          : ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                MediaQuery.viewPaddingOf(context).bottom + 24,
              ),
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showTextOptions(
                    context,
                    arabic: d.arabic.trim(),
                    translation: hisn?.translation ?? '',
                    reference: hisn?.reference ?? '',
                    saveKind: 'dua',
                    saveRef: id,
                    cardItem: duaCardItem('dua', id),
                  ),
                  child: DecoratedBox(
                    decoration: ScreenTint.cardDecoration(context),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 14,
                        children: [
                          Text(
                            d.arabic.trim(),
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            style: t.text.arabicL.copyWith(
                              color: c.ink,
                              fontSize: 28,
                              height: 2.0,
                            ),
                          ),
                          // From Hisn al-Muslim, when the dua is in it.
                          if (hisn != null && hisn.translit.isNotEmpty)
                            Text(
                              hisn.translit,
                              style: t.text.bodyM.copyWith(
                                color: c.muted,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          if (hisn != null)
                            Text(
                              hisn.translation,
                              style: t.text.bodyL.copyWith(color: c.ink),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final x in labels)
                      if (x.kind != 'category')
                        Chip(
                          label: Text(x.en),
                          backgroundColor: x.kind == 'usage'
                              ? c.goldsoft
                              : c.accentsoft,
                          side: BorderSide.none,
                        ),
                  ],
                ),
                if (d.confidence == 'check') ...[
                  const SizedBox(height: 8),
                  Text(
                    l.duaNotReviewed,
                    style: t.text.caption.copyWith(color: c.muted),
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  l.duaFoundIn,
                  style: t.text.overline.copyWith(color: c.muted),
                ),
                const SizedBox(height: 8),
                for (final s in sources) ...[
                  _DuaSource(source: s),
                  const SizedBox(height: 10),
                ],
              ],
            ),
    );
  }
}

class _DuaSource extends ConsumerWidget {
  const _DuaSource({required this.source});
  final DuaSourcesResult source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = source;
    return HadithCard(
      hadith: HadithData(
        hadithId: s.hadithId,
        bookId: s.bookId,
        chapterId: s.chapterId,
        n: s.n,
        inChapter: s.inChapter,
        arabic: ref.watch(_arabicProvider(s.hadithId)).value ?? '',
        narratorEn: s.narratorEn,
        textEn: s.textEn,
        number: s.number,
        gradeEn: s.gradeEn,
      ),
      bookName: s.bookEn,
      link: sunnahLink(s.bookId, s.number),
      linkLabel: l.hadithOnSunnah,
    );
  }
}

final _arabicProvider = FutureProvider.family<String, int>((ref, id) async {
  final db = ref.watch(hadithDbProvider);
  if (db == null) return '';
  return (await db.hadithById(id).getSingleOrNull())?.arabic ?? '';
});

/// Hadith search: words in the Arabic or the English of every book; after
/// the results, the same question can be asked of the books (Qaf).
class HadithSearchScreen extends ConsumerStatefulWidget {
  const HadithSearchScreen({super.key});

  @override
  ConsumerState<HadithSearchScreen> createState() => _HadithSearchScreenState();
}

class _HadithSearchScreenState extends ConsumerState<HadithSearchScreen> {
  final _field = TextEditingController();
  var _query = '';
  var _ai = false;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final hits = _query.isEmpty
        ? const <HadithData>[]
        : ref.watch(hadithSearchProvider(_query)).value ?? const [];
    final names = {
      for (final b
          in ref.watch(hadithBooksProvider).value ?? const <BookData>[])
        b.bookId: b.nameEn,
    };
    final books = ref.watch(booksSearchProvider) != null;
    final pad = MediaQuery.viewPaddingOf(context);
    // The same pill as the Quran search: back, the field, the accent edge.
    final field = Padding(
      padding: EdgeInsets.fromLTRB(16, pad.top + 8, 16, 8),
      child: Hero(
        tag: hadithSearchHeroTag,
        child: Material(
          color: ScreenTint.card(context),
          shape: StadiumBorder(side: BorderSide(color: c.accent, width: 1.5)),
          child: Row(
            children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: Icon(Icons.arrow_back_rounded, color: c.ink),
                onPressed: () => context.pop(),
              ),
              Expanded(
                child: TextField(
                  controller: _field,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (q) => setState(() {
                    _query = q.trim();
                    _ai = false;
                  }),
                  style: t.text.bodyL.copyWith(color: c.ink),
                  decoration: InputDecoration.collapsed(
                    hintText: l.hadithSearchHint,
                    hintStyle: t.text.bodyL.copyWith(color: c.muted),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: SearchIcon(color: c.muted, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      body: Column(
        children: [
          field,
          Expanded(child: _body(context, hits, names, books)),
        ],
      ),
    );
  }

  Widget _body(
    BuildContext context,
    List<HadithData> hits,
    Map<String, String> names,
    bool books,
  ) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    return ColoredBox(
      color: ScreenTint.bg(context),
      child: _query.isEmpty
          ? const SizedBox.shrink()
          : ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                4,
                16,
                MediaQuery.viewPaddingOf(context).bottom + 24,
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 10),
                  child: Text(
                    hits.isEmpty ? l.hadithNone : l.hadithCount(hits.length),
                    style: t.text.caption.copyWith(color: c.muted),
                  ),
                ),
                for (final h in hits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HadithCard(
                      hadith: h,
                      bookName: names[h.bookId] ?? '',
                    ),
                  ),
                if (books && _ai) BooksAnswerView(question: _query),
                if (books && !_ai)
                  AskAiButton(onPressed: () => setState(() => _ai = true)),
              ],
            ),
    );
  }
}
