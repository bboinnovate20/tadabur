import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../components/motion.dart';
import '../../../components/option_row.dart';
import '../../../components/segmented_control.dart';
import '../../../components/tadabr_button.dart';
import '../../../design_system/tokens_ext.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../goals/estimates.dart';
import '../onboarding_state.dart';
import '../widgets/onboarding_frame.dart';
import '../widgets/pickers.dart';

String levelLabel(AppLocalizations l, QuranLevel v) => switch (v) {
  QuranLevel.justStarting => l.onbLevelJustStarting,
  QuranLevel.learningToRead => l.onbLevelLearningToRead,
  QuranLevel.readSometimes => l.onbLevelReadSometimes,
  QuranLevel.readEveryDay => l.onbLevelReadEveryDay,
  QuranLevel.memorising => l.onbLevelMemorising,
  QuranLevel.revisingHifz => l.onbLevelRevisingHifz,
};

(String, String) goalText(AppLocalizations l, Goal g) => switch (g) {
  Goal.readQuran => (l.onbGoalReadQuran, l.onbGoalReadQuranSub),
  Goal.adhkar => (l.onbGoalAdhkar, l.onbGoalAdhkarSub),
  Goal.hadith => (l.onbGoalHadith, l.onbGoalHadithSub),
  Goal.memorise => (l.onbGoalMemorise, l.onbGoalMemoriseSub),
  Goal.sunnah => (l.onbGoalSunnah, l.onbGoalSunnahSub),
};

/// The daily Quran goal in words: "2 pages a day", "a khatm in 30 days",
/// "15 minutes a day".
String quranGoalLabel(AppLocalizations l, OnboardingAnswers a) =>
    switch (a.quranGoal) {
      QuranGoalKind.pages =>
        a.pagesWeekly
            ? l.goalPagesWeekLabel(a.pagesPerDay)
            : l.onbGoalPagesLabel(a.pagesPerDay),
      QuranGoalKind.khatm => l.onbGoalKhatmLabel(a.khatmDays),
      QuranGoalKind.minutes => l.onbIntentMinutes(dailyDuration(l, a.minutes)),
    };

/// "15 minutes", "1 hour", "1½ hours", "2 hours".
String dailyDuration(AppLocalizations l, int minutes) {
  if (minutes < 60) return l.onbDurationMinutes(minutes);
  if (minutes % 60 == 30) return l.onbDurationHoursAndHalf(minutes ~/ 60);
  return l.onbDurationHours(minutes ~/ 60);
}

/// 03 Where are you with the Quran.
class LevelScreen extends ConsumerWidget {
  const LevelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final a = ref.watch(onboardingProvider);
    final n = ref.read(onboardingProvider.notifier);
    return OnboardingPage(
      title: l.onbLevelTitle,
      content: [
        ArcPicker(
          labels: [for (final v in QuranLevel.values) levelLabel(l, v)],
          selected: a.level.index,
          onChanged: (i) =>
              n.update((a) => a.copyWith(level: QuranLevel.values[i])),
        ),
      ],
      footer: [TadabrButton(label: l.onbContinue, onPressed: n.next)],
    );
  }
}

/// 04 What do you want to grow in.
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final goals = ref.watch(onboardingProvider.select((a) => a.goals));
    final n = ref.read(onboardingProvider.notifier);
    return OnboardingPage(
      spacing: 16,
      title: l.onbGoalsTitle,
      content: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 5, 12, 5),
            decoration: BoxDecoration(
              color: c.ink,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/onboarding/star_chip.svg',
                  width: 12,
                  height: 12,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    switchInCurve: easeOutStrong,
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, 0.35),
                          end: Offset.zero,
                        ).animate(a),
                        child: child,
                      ),
                    ),
                    child: Text(
                      l.onbGoalsChosen(goals.length),
                      key: ValueKey(goals.length),
                      style: t.text.labelM.copyWith(color: c.bg),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        for (final (i, g) in Goal.values.indexed)
          OptionRow(
            title: goalText(l, g).$1,
            subtitle: goalText(l, g).$2,
            selected: goals.contains(g),
            onTap: () => n.toggleGoal(g),
          ).enter(
            context,
            // One by one, after the title and the count chip.
            delay: Duration(milliseconds: 220 + 80 * i),
            dy: 16,
            duration: const Duration(milliseconds: 380),
          ),
      ],
      footer: [
        TadabrButton(
          label: l.onbGoalsContinue(goals.length),
          onPressed: goals.isEmpty ? null : n.next,
        ),
      ],
    );
  }
}

/// 05 The daily Quran goal: pages a day, a khatm in a set number of days, or
/// a reading time. Each is counted while reading (see `quran_progress.dart`).
class DailyTimeScreen extends ConsumerWidget {
  const DailyTimeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final a = ref.watch(onboardingProvider);
    final n = ref.read(onboardingProvider.notifier);
    final (values, selected, unit, hint) = switch (a.quranGoal) {
      QuranGoalKind.pages => (
        dailyPageOptions,
        a.pagesPerDay,
        l.onbPagesUnit(a.pagesPerDay),
        finishEstimate(
          l,
          a.pagesWeekly ? a.pagesPerDay / 7 : a.pagesPerDay.toDouble(),
        ),
      ),
      QuranGoalKind.khatm => (
        khatmDayOptions,
        a.khatmDays,
        l.onbKhatmUnit,
        l.onbKhatmPace(khatmPagesPerDay(a.khatmDays)),
      ),
      QuranGoalKind.minutes => (
        dailyMinuteOptions,
        a.minutes,
        l.onbTimeUnit,
        minutesEstimate(l, a.minutes),
      ),
    };
    void pick(int v) => n.update(
      (a) => switch (a.quranGoal) {
        QuranGoalKind.pages => a.copyWith(pagesPerDay: v),
        QuranGoalKind.khatm => a.copyWith(khatmDays: v),
        QuranGoalKind.minutes => a.copyWith(minutes: v),
      },
    );
    return OnboardingPage(
      title: l.onbTimeTitle,
      content: [
        SegmentedControl<QuranGoalKind>(
          segments: [
            (value: QuranGoalKind.pages, label: l.onbGoalKindPages),
            (value: QuranGoalKind.khatm, label: l.onbGoalKindKhatm),
            (value: QuranGoalKind.minutes, label: l.onbGoalKindTime),
          ],
          selected: a.quranGoal,
          onChanged: (k) => n.update((a) => a.copyWith(quranGoal: k)),
        ),
        TimeWheel(
          // A new wheel per kind, so it starts on that kind's choice.
          key: ValueKey(a.quranGoal),
          values: values,
          selected: selected,
          unit: unit,
          hint: hint,
          semanticLabel: (v) => '$v $unit',
          onChanged: pick,
          // Pages can be a day's or a week's: a second wheel beside them.
          units: a.quranGoal == QuranGoalKind.pages
              ? [
                  l.onbPagesUnit(a.pagesPerDay),
                  l.goalPagesWeekUnit(a.pagesPerDay),
                ]
              : null,
          unitIndex: a.pagesWeekly ? 1 : 0,
          onUnitChanged: (i) =>
              n.update((a) => a.copyWith(pagesWeekly: i == 1)),
        ),
      ],
      footer: [
        TadabrButton(
          label: l.onbTimeContinue(quranGoalLabel(l, a)),
          onPressed: n.next,
        ),
      ],
    );
  }
}
