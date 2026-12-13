import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/tadabr_button.dart';
import '../../data/hadith/hadith_providers.dart';
import '../../data/hadith/hadith_text.dart';
import '../../data/quran/quran_providers.dart';
import '../../data/user/user_providers.dart' show UserGoal;
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../onboarding/onboarding_state.dart' show QuranGoalKind;
import '../onboarding/onboarding_state.dart' show sharedPreferencesProvider;
import '../quran/quran_text.dart';
import 'goals.dart';

/// The bar under the Quran goal's reader: today's progress (each page as it
/// is read, or the minutes), "Continue later" until the target is met, then
/// "Done", which closes with a word of thanks, and "Continue in normal mode"
/// for reading on past the day's portion.
///
/// Pages missed on earlier days come after the day's own: "Done" offers them,
/// and [catchUp] is their own sitting, with its own bar.
class GoalSessionBar extends ConsumerWidget {
  const GoalSessionBar({
    super.key,
    this.onContinue,
    this.catchUp,
    this.onReadMissed,
  });

  /// Reading missed pages: how many were missed when it opened, and how many
  /// of them are in this sitting (fewer near the end of the mushaf).
  final ({int missed, int pages})? catchUp;

  /// Goes on to the missed pages, after the day's reading.
  final VoidCallback? onReadMissed;

  /// Reads on in normal mode, after the portion.
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final g = ref.watch(goalsProvider).value?[quranGoalKey];
    final p = ref.watch(goalProgressProvider)[quranGoalKey];
    if (g == null || p == null) return const SizedBox.shrink();
    final minutes = g.quranMeasure == QuranGoalKind.minutes;
    final missedValue = ref.watch(quranMissedProvider).value;
    final missed = missedValue ?? 0;
    final late = catchUp;
    final target = late?.pages ?? p.target;
    final done = late == null
        ? p.done.clamp(0, target)
        : (late.missed - (missedValue ?? late.missed)).clamp(0, target);
    final reached = done >= target;
    final fill = late == null ? c.accent : missedColor(context);
    Future<void> finish() async {
      unawaited(HapticFeedback.mediumImpact());
      await showAlhamdulillah(context);
      if (!context.mounted) return;
      if (late == null && missed > 0 && onReadMissed != null) {
        final now = await showMissedPages(context, missed);
        if (!context.mounted) return;
        if (now) return onReadMissed!();
      }
      leaveGoal(context);
    }

    return Material(
      color: c.surface,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        Text(
                          minutes
                              ? l.goalSessionMinutes(done, target)
                              : late != null
                              ? l.goalSessionMissed(done, target)
                              : l.goalSessionPages(done, target),
                          style: t.text.labelL.copyWith(color: c.ink),
                        ),
                        if (late == null && missed > 0)
                          Text(
                            l.goalMissedPages(missed),
                            style: t.text.caption.copyWith(color: c.muted),
                          ),
                        // One segment per page (or a bar for minutes and long
                        // targets), filling as each is read.
                        if (!minutes && target <= 30)
                          Row(
                            spacing: 4,
                            children: [
                              for (var i = 0; i < target; i++)
                                Expanded(
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: i < done ? fill : c.line,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                ),
                            ],
                          )
                        else
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: target == 0 ? 0 : done / target,
                              minHeight: 6,
                              color: fill,
                              backgroundColor: c.line,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (late == null)
                    if (reached)
                      FilledButton(
                        onPressed: finish,
                        child: Text(l.homeRoutineDone),
                      )
                    else
                      TextButton(
                        onPressed: () => leaveGoal(context),
                        child: Text(l.goalContinueLater),
                      ),
                ],
              ),
              // Missed pages: Done waits until they are all read; leaving
              // earlier keeps what was read.
              if (late != null)
                Row(
                  spacing: 10,
                  children: [
                    if (!reached)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => leaveGoal(context),
                          child: Text(l.goalContinueLater),
                        ),
                      ),
                    Expanded(
                      child: FilledButton(
                        onPressed: reached ? finish : null,
                        child: Text(l.homeRoutineDone),
                      ),
                    ),
                  ],
                ),
              if (reached && onContinue != null)
                OutlinedButton(
                  onPressed: onContinue,
                  child: Text(l.routineContinueNormal),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Back to where the goal was opened from; Home when a reminder opened it.
void leaveGoal(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/home');

/// Missed pages, in the reader's bar: red, readable on both themes.
Color missedColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFE5837B)
    : const Color(0xFFB23B34);

/// After the day's reading: the pages missed on earlier days, now or later.
/// True to read them now.
Future<bool> showMissedPages(BuildContext context, int pages) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) {
        final t = context.tokens;
        final c = t.color;
        final l = AppLocalizations.of(context);
        return AlertDialog(
          backgroundColor: c.bg,
          title: Text(
            l.goalMissedTitle,
            textAlign: TextAlign.center,
            style: t.text.displayM.copyWith(color: c.ink),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(
                l.goalMissedCount(pages),
                textAlign: TextAlign.center,
                style: t.text.bodyL.copyWith(color: c.muted),
              ),
              const SizedBox(height: 4),
              TadabrButton(
                label: l.goalMissedReadNow,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l.goalMissedLater),
              ),
            ],
          ),
        );
      },
    ) ??
    false;

/// Hadith on the reward of reading the Quran: "Read the Qur'an, for it will
/// come as an intercessor for its reciters…" (Riyad as-Salihin, from Muslim),
/// shown from the hadith pack.
const _readingHadithId = 41377;

final _readingHadithProvider = FutureProvider<HadithData?>((ref) async {
  final db = ref.watch(hadithDbProvider);
  if (db == null) return null;
  return db.hadithById(_readingHadithId).getSingleOrNull();
});

/// Thanks after the day's reading: Fatir 35:29 and a hadith on its reward,
/// both from the packs (never typed here).
Future<void> showAlhamdulillah(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => const _Alhamdulillah(),
);

class _Alhamdulillah extends ConsumerWidget {
  const _Alhamdulillah();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final ayat = ref.watch(surahAyatProvider(35)).value;
    final verse = ayat == null || ayat.length < 29 ? null : ayat[28];
    final hadith = ref.watch(_readingHadithProvider).value;
    final books = ref.watch(hadithBooksProvider).value ?? const <BookData>[];
    final book = books.where((b) => b.bookId == hadith?.bookId).firstOrNull;
    return AlertDialog(
      backgroundColor: c.bg,
      title: Text(
        l.goalAlhamdulillah,
        textAlign: TextAlign.center,
        style: t.text.displayM.copyWith(color: c.ink),
      ),
      // The button is wide, under the text: dialog actions can't stretch.
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  if (verse != null) ...[
                    Text(
                      quranForDisplay(verse.a.textUthmani),
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: t.text.arabicM.copyWith(color: c.ink, height: 1.9),
                    ),
                    Text(
                      verse.translation ?? '',
                      textAlign: TextAlign.center,
                      style: t.text.bodyM.copyWith(color: c.ink),
                    ),
                    Text(
                      'Fatir 35:29',
                      textAlign: TextAlign.center,
                      style: t.text.caption.copyWith(color: c.muted),
                    ),
                  ],
                  if (hadith != null) ...[
                    Divider(color: c.line),
                    Text(
                      hadith.english,
                      textAlign: TextAlign.center,
                      style: t.text.bodyM.copyWith(color: c.ink),
                    ),
                    Text(
                      l.goalHadithRef(
                        book?.nameEn ?? '',
                        hadith.chapterId,
                        hadith.inChapter,
                      ),
                      textAlign: TextAlign.center,
                      style: t.text.caption.copyWith(color: c.muted),
                    ),
                  ],
                ],
              ),
            ),
          ),
          TadabrButton(
            label: l.goalBarakallah,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

/// Whether the Quran goal has been opened at least once: until then Home
/// offers to begin (the first reading, which onboarding no longer has).
class FirstReading extends Notifier<bool> {
  static const storageKey = 'goal.quran.begun';

  @override
  bool build() =>
      ref.read(sharedPreferencesProvider).getBool(storageKey) ?? false;

  void begun() {
    if (state) return;
    state = true;
    ref.read(sharedPreferencesProvider).setBool(storageKey, true);
  }
}

final firstReadingProvider = NotifierProvider<FirstReading, bool>(
  FirstReading.new,
);

/// On Home until the first reading: begins it in goal mode.
class BeginReadingCard extends ConsumerWidget {
  const BeginReadingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final goal = ref.watch(goalsProvider).value?[quranGoalKey];
    if (goal == null || ref.watch(firstReadingProvider)) {
      return const SizedBox.shrink();
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(t.radius.card),
        onTap: () {
          HapticFeedback.selectionClick();
          context.push('/goal/quran');
        },
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(t.radius.card),
            gradient: LinearGradient(colors: [c.hero1, c.hero2]),
          ),
          child: Row(
            spacing: 14,
            children: [
              Icon(Icons.menu_book_rounded, color: c.goldhi, size: 32),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      l.homeBeginReading,
                      style: t.text.labelL.copyWith(color: c.onhero),
                    ),
                    Text(
                      goalLabelShort(l, goal),
                      style: t.text.caption.copyWith(
                        color: c.onhero.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: c.onhero),
            ],
          ),
        ),
      ),
    );
  }
}

/// "5 pages a day", "A khatm in 30 days", "15 minutes a day".
String goalLabelShort(AppLocalizations l, UserGoal g) =>
    switch (g.quranMeasure) {
      QuranGoalKind.pages => l.onbGoalPagesLabel(g.amount),
      QuranGoalKind.khatm => l.onbIntentKhatm(g.amount),
      QuranGoalKind.minutes => l.goalSessionMinutesLabel(g.amount),
    };
