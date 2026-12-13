import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/platform/app_loading.dart';
import '../../components/screen_tint.dart';
import '../../data/hadith/hadith_providers.dart';
import '../../data/hadith/hadith_text.dart';
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../home/home_state.dart' show dayNumber;
import '../quran/ayah_options.dart' show showTextOptions;
import 'hadith_reading.dart';

/// Where one hadith opens, from search, saved hadith, a widget or a reminder.
String hadithRoute(int id) => '/hadith/one/$id';

/// The hadith of the day: Nawawi's Forty, a different one each day.
const hadithOfDayBook = 'nawawi40';
const hadithOfDayCount = 42;
int hadithOfDay(DateTime day) => dayNumber(day) % hadithOfDayCount + 1;

/// One hadith on its own: the whole Arabic and English, its grade, the
/// hadith before and after it in the book, and the chapter it is in.
class HadithScreen extends ConsumerStatefulWidget {
  const HadithScreen({super.key, required this.id});
  final int id;

  @override
  ConsumerState<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends ConsumerState<HadithScreen> {
  /// After going to the next or previous one.
  HadithData? _moved;

  void _go(HadithData h) {
    HapticFeedback.selectionClick();
    setState(() => _moved = h);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final opened = ref.watch(hadithByIdProvider(widget.id));
    final h = _moved ?? opened.value;
    final book = h == null
        ? null
        : ref.watch(hadithBookProvider(h.bookId)).value;
    final chapter = h == null
        ? null
        : ref
              .watch(chaptersProvider(h.bookId))
              .value
              ?.where((x) => x.chapterId == h.chapterId)
              .firstOrNull;
    HadithData? near(int by) => h == null
        ? null
        : ref.watch(hadithInBookProvider((h.bookId, h.n + by))).value;
    final previous = near(-1), next = near(1);
    final title = h == null ? '' : '${book?.nameEn ?? ''} ${h.number}'.trim();
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        centerTitle: true,
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.text.labelL.copyWith(color: c.ink),
        ),
        actions: [
          if (h != null)
            IconButton(
              tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
              icon: Icon(Icons.more_horiz_rounded, color: c.ink),
              onPressed: () => _options(h, title),
            ),
        ],
      ),
      body: h == null
          ? Center(
              child: opened.isLoading
                  ? const AppLoading()
                  : Text(
                      l.hadithNone,
                      style: t.text.bodyM.copyWith(color: c.muted),
                    ),
            )
          : ListView(
              // A fresh scroll for each hadith.
              key: ValueKey(h.hadithId),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                HadithReadMarker(
                  hadith: h,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _options(h, title),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 18,
                      children: [
                        if (h.narratorEn.trim().isNotEmpty)
                          Text(
                            h.narratorEn.trim(),
                            style: t.text.bodyM.copyWith(color: c.muted),
                          ),
                        Text(
                          h.arabic.trim(),
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          style: t.text.arabicM.copyWith(
                            color: c.ink,
                            fontSize: 27,
                            height: 2.05,
                          ),
                        ),
                        Divider(color: c.line, height: 1),
                        Text(
                          h.english,
                          style: t.text.bodyL.copyWith(
                            color: c.ink,
                            fontSize: 17,
                            height: 1.65,
                          ),
                        ),
                        if (h.gradeEn.isNotEmpty)
                          Text(
                            h.gradeEn,
                            style: t.text.labelM.copyWith(color: c.goldink),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (chapter != null)
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(t.radius.card),
                      onTap: () => context.push(
                        '/hadith/book/${h.bookId}/${h.chapterId}',
                      ),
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
                                  Text(
                                    chapter.nameEn,
                                    style: t.text.labelL.copyWith(
                                      color: c.ink,
                                    ),
                                  ),
                                  Text(
                                    l.hadithOpenChapter,
                                    style: t.text.caption.copyWith(
                                      color: c.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded, color: c.muted),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
      bottomNavigationBar: h == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: previous == null ? null : () => _go(previous),
                      icon: const Icon(Icons.chevron_left_rounded),
                      label: Text(l.hadithPrevious),
                    ),
                    TextButton.icon(
                      onPressed: next == null ? null : () => _go(next),
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(Icons.chevron_right_rounded),
                      label: Text(l.hadithNext),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  void _options(HadithData h, String title) => showTextOptions(
    context,
    arabic: h.arabic.trim(),
    translation: h.english,
    reference: title,
    saveKind: 'hadith',
    saveRef: '${h.hadithId}',
  );
}
