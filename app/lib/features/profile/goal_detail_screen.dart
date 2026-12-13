import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/screen_tint.dart';
import '../../data/user/user_providers.dart' show UserGoal;
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../goals/goals.dart';
import '../goals/goals_screen.dart' show GoalEditScreen, goalLabel;
import '../home/home_state.dart' show clockProvider, dayKey, dayOf;
import 'profile_widgets.dart';
import 'stats.dart';

/// One goal's own page (Quran or hadith): this period's progress, the last
/// days or weeks, and Edit. With no goal set it is the goal's editor.
class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.kind});

  final String kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider);
    if (!goals.hasValue) return const Scaffold();
    final g = goals.value![kind];
    if (g == null) return GoalEditScreen(kind: kind);
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final p = ref.watch(goalProgressProvider)[kind];
    final weekly = g.period == GoalPer.week;
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        title: Text(
          g.isQuran ? l.goalQuran : l.goalHadith,
          style: t.text.displayM.copyWith(color: c.ink),
        ),
        actions: [
          TextButton(
            onPressed: () => context.push('/goals/$kind/edit'),
            child: Text(l.goalEdit),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          t.space.gutter,
          8,
          t.space.gutter,
          MediaQuery.viewPaddingOf(context).bottom + 24,
        ),
        children: [
          StatCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                StatTitle(weekly ? l.goalThisWeek : l.goalToday),
                if (p != null)
                  BigNumber(
                    value: '${p.done} / ${p.target}',
                    caption: goalLabel(l, g),
                  ),
                if (p != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: p.target == 0
                          ? 0
                          : (p.done / p.target).clamp(0, 1).toDouble(),
                      minHeight: 8,
                      color: c.accent,
                      backgroundColor: c.line,
                    ),
                  ),
                if (g.isQuran)
                  FilledButton(
                    onPressed: () => context.push('/goal/quran'),
                    child: Text(l.goalRead),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _History(goal: g),
        ],
      ),
    );
  }
}

/// The goal's amount on each of the last 14 days, or the last 8 weeks, with
/// how many of them met it.
class _History extends ConsumerWidget {
  const _History({required this.goal});
  final UserGoal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final byDay = goalByDay(
      goal,
      ref.watch(readingLogAllProvider).value ?? const [],
      ref.watch(goalTicksAllProvider).value ?? const [],
    );
    final today = dayOf(ref.watch(clockProvider)());
    final weekly = goal.period == GoalPer.week;
    final List<int> values;
    final List<String> labels;
    if (weekly) {
      final monday = periodStart(GoalPer.week, today);
      final weeks = [
        for (var i = 7; i >= 0; i--)
          DateTime(monday.year, monday.month, monday.day - 7 * i),
      ];
      values = [
        for (final w in weeks)
          [
            for (var d = 0; d < 7; d++)
              byDay[dayKey(DateTime(w.year, w.month, w.day + d))] ?? 0,
          ].fold(0, (a, b) => a + b),
      ];
      labels = [for (final w in weeks) '${w.day}/${w.month}'];
    } else {
      final days = [
        for (var i = 13; i >= 0; i--)
          DateTime(today.year, today.month, today.day - i),
      ];
      values = [for (final d in days) byDay[dayKey(d)] ?? 0];
      labels = [for (final (i, d) in days.indexed) i.isEven ? '${d.day}' : ''];
    }
    final met = values.where((v) => v >= goal.target).length;
    return StatCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          StatTitle(l.goalHistory),
          Text(
            weekly ? l.goalWeeksMet(met) : l.goalDaysMet(met),
            style: t.text.bodyM.copyWith(color: c.muted),
          ),
          DayBars(values: values, labels: labels, target: goal.target),
        ],
      ),
    );
  }
}
