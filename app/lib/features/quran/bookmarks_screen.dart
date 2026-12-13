import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../components/motion.dart';
import '../../components/screen_tint.dart';
import '../../data/hadith/hadith_providers.dart';
import '../../data/quran/quran_providers.dart';
import '../../data/user/user_providers.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../hadith/daily_duas.dart' show dailyArabicTextProvider;
import '../hadith/hadith_detail.dart' show hadithRoute;
import 'quran_display.dart';
import 'widgets/quran_widgets.dart';

enum _Filter { all, ayahs, pages, other }

/// Saved ayat, pages, hadith and duas, newest first (Figma 30).
class BookmarksScreen extends ConsumerStatefulWidget {
  const BookmarksScreen({super.key});

  @override
  ConsumerState<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends ConsumerState<BookmarksScreen> {
  var _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final all = ref.watch(bookmarksProvider).value ?? const <Bookmark>[];
    final ayahs = all.where((b) => b.kind == 'ayah').toList();
    final pages = all.where((b) => b.kind == 'page').toList();
    final other = all
        .where((b) => b.kind != 'ayah' && b.kind != 'page')
        .toList();
    final shown = switch (_filter) {
      _Filter.all => all,
      _Filter.ayahs => ayahs,
      _Filter.pages => pages,
      _Filter.other => other,
    };
    final pad = MediaQuery.viewPaddingOf(context);
    Widget chip(_Filter f, String label) => ChoiceChip(
      label: Text(label),
      selected: _filter == f,
      showCheckmark: false,
      selectedColor: c.accent,
      labelStyle: t.text.labelM.copyWith(
        color: _filter == f ? c.onaccent : c.ink,
      ),
      backgroundColor: c.surface,
      side: BorderSide(color: _filter == f ? c.accent : c.line),
      shape: const StadiumBorder(),
      onSelected: (_) => setState(() => _filter = f),
    );
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The header stays put; only what is under it scrolls.
          Padding(
            padding: EdgeInsets.fromLTRB(24, pad.top + 12, 24, 12),
            child: Row(
              spacing: 12,
              children: [
                RoundIconButton(
                  icon: Icons.chevron_left_rounded,
                  label: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => context.pop(),
                ),
                Text(
                  l.quranBookmarks,
                  style: t.text.displayL.copyWith(color: c.ink),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(24, 4, 24, pad.bottom + 24),
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    chip(_Filter.all, l.bookmarksAll(all.length)),
                    chip(_Filter.ayahs, l.bookmarksAyahs(ayahs.length)),
                    chip(_Filter.pages, l.bookmarksPages(pages.length)),
                    if (other.isNotEmpty)
                      chip(_Filter.other, l.bookmarksHadithDuas(other.length)),
                  ],
                ),
                const SizedBox(height: 16),
                for (final (i, b) in shown.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _BookmarkCard(bookmark: b).enter(
                      context,
                      delay: Duration(milliseconds: 30 * i.clamp(0, 8)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookmarkCard extends ConsumerWidget {
  const _BookmarkCard({required this.bookmark});
  final Bookmark bookmark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final display = ref.watch(quranDisplayProvider);
    final c = t.color;
    final l = AppLocalizations.of(context);
    final b = bookmark;
    final surahs = ref.watch(surahsProvider).value;
    final ayah = b.ayahId == null
        ? null
        : ref.watch(ayahByIdProvider(b.ayahId!)).value;
    final isAyah = b.kind == 'ayah';
    // A hadith or dua: where it is from, its Arabic, and where it opens.
    final (String, String, String)? saved2 = switch (b.kind) {
      'hadith' => _hadith(ref, int.tryParse(b.ref)),
      'dua' => (
        l.cardDuaKind,
        ref.watch(duaProvider(b.ref)).value?.arabic.trim() ?? '',
        '/hadith/dua/${b.ref}',
      ),
      'daily' => (
        ref.watch(dailyOccasionOfProvider(b.ref)).value?.nameEn ??
            l.cardDailyKind,
        ref.watch(dailyArabicTextProvider(b.ref)).value ?? '',
        '/hadith/daily/dua/${b.ref}',
      ),
      _ => null,
    };
    final gold = isAyah || saved2 != null;
    final tag = saved2 != null
        ? saved2.$1
        : isAyah
        ? (ayah == null || surahs == null
              ? ''
              : '${surahs[ayah.surah - 1].nameTranslit} ${ayah.surah}:${ayah.ayah}')
        : l.quranPageN(b.page ?? 0);
    final today = DateUtils.dateOnly(DateTime.now());
    final day = DateUtils.dateOnly(b.createdAt);
    final saved = day == today
        ? l.bookmarksSavedToday
        : day == today.subtract(const Duration(days: 1))
        ? l.bookmarksSavedYesterday
        : l.bookmarksSavedOn(
            DateFormat.MMMd(Localizations.localeOf(context).toString())
                .format(day),
          );
    return PressScale(
      child: Material(
        color: ScreenTint.card(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(t.radius.card),
          side: BorderSide(color: ScreenTint.edge(context)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(t.radius.card),
          onTap: saved2 != null
              ? () => context.push(saved2.$3)
              : !isAyah
              ? () => context.push('/quran/page/${b.page}')
              : ayah == null
              ? null
              : () => context.push('/quran/${ayah.surah}/${ayah.ayah}'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 4, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: gold ? c.goldsoft : c.accentsoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tag,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.text.labelM.copyWith(
                            color: gold ? c.goldink : c.accent,
                            fontFeatures: tabular,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Spacer(),
                    Text(saved, style: t.text.caption.copyWith(color: c.muted)),
                    PopupMenuButton<void>(
                      icon: Icon(Icons.more_horiz_rounded, color: c.muted),
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          onTap: () =>
                              deleteBookmark(ref.read(userDbProvider), b.id),
                          child: Text(l.bookmarksRemove),
                        ),
                      ],
                    ),
                  ],
                ),
                if (saved2 != null && saved2.$2.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Text(
                      saved2.$2,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: t.text.arabicM.copyWith(color: c.ink),
                    ),
                  ),
                if (ayah != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Text(
                      display.text(ayah.ayahId, ayah.textUthmani),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: display
                          .style(t.text.arabicM)
                          .copyWith(color: c.ink),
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

/// A saved hadith: its book and number, its Arabic, and its own screen.
(String, String, String)? _hadith(WidgetRef ref, int? id) {
  final h = id == null ? null : ref.watch(hadithByIdProvider(id)).value;
  if (h == null) return ('', '', '/hadith');
  final book = ref.watch(hadithBookProvider(h.bookId)).value?.nameEn ?? '';
  return (
    '$book ${h.number}',
    h.arabic.trim(),
    hadithRoute(h.hadithId),
  );
}
