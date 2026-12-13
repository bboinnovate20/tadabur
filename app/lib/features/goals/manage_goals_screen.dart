import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/app_icon.dart';
import '../../components/screen_tint.dart';
import '../../components/tadabr_button.dart';
import '../../data/quran/quran_providers.dart' show mushafPageCount;
import '../../data/user/user_providers.dart' show UserGoal, userDbProvider;
import '../../design_system/tokens_ext.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/account_sheet.dart' show SyncNudge, offerSyncOnce;
import '../athar/athar.dart' show atharProvider;
import '../athar/athar_screens.dart' show AtharMark, addToAthar;
import '../home/home_state.dart' show clockProvider, dayKey, dayOf;
import '../onboarding/onboarding_state.dart';
import '../profile/profile_widgets.dart';
import '../quran/quran_sheet.dart';
import 'delete_goal.dart';
import 'goals.dart';
import 'goals_screen.dart' show goalLabel;
import 'today.dart';

/// The goals that Home shows as routines, in Home's order. Adhkar are the
/// person's own dua cards, managed on Routine.
const manageableGoals = [
  Goal.readQuran,
  Goal.hadith,
  Goal.memorise,
  Goal.sunnah,
];

/// The saved goal's key for Quran and hadith; null for the others, which are
/// kept with the onboarding answers.
String? goalKindOf(Goal g) => switch (g) {
  Goal.readQuran => quranGoalKey,
  Goal.hadith => hadithGoalKey,
  _ => null,
};

/// A goal's name, as on Home.
String goalName(AppLocalizations l, Goal g) => switch (g) {
  Goal.readQuran => l.onbPlanQuran,
  Goal.hadith => l.onbPlanHadith,
  Goal.memorise => l.onbPlanMemorise,
  Goal.sunnah => l.onbPlanSunnah,
  Goal.adhkar => l.onbPlanAdhkar,
};

/// What a goal is: its amount for Quran and hadith, a line for the others.
String? _about(AppLocalizations l, Goal g, UserGoal? saved) => switch (g) {
  _ when saved != null => goalLabel(l, saved),
  Goal.hadith => l.goalHadithDaily,
  Goal.memorise => l.onbPlanMemoriseSub,
  Goal.sunnah => l.onbPlanSunnahSub,
  _ => null,
};

/// The goals that are on, in Home's order.
final activeGoalsProvider = Provider<List<Goal>>((ref) {
  final saved = ref.watch(goalsProvider).value ?? const {};
  final chosen = ref.watch(onboardingProvider.select((a) => a.goals));
  return [
    for (final g in manageableGoals)
      if (switch (goalKindOf(g)) {
        final kind? => saved.containsKey(kind),
        null => chosen.contains(g),
      })
        g,
  ];
});

/// Goals: today's progress on each, Edit (to remove one) and Add a goal.
class ManageGoalsScreen extends ConsumerWidget {
  const ManageGoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final active = ref.watch(activeGoalsProvider);
    final saved = ref.watch(goalsProvider).value ?? const {};
    final done = ref.watch(doneTodayProvider);
    final canAdd = active.length < manageableGoals.length;
    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        title: Text(
          l.profileGoals,
          style: t.text.displayM.copyWith(color: c.ink),
        ),
        actions: [
          if (active.isNotEmpty)
            TextButton(
              onPressed: () => context.push('/routine/goals/edit'),
              child: Text(l.goalEdit),
            ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: canAdd
          ? Padding(
              padding: EdgeInsets.fromLTRB(
                t.space.gutter,
                8,
                t.space.gutter,
                MediaQuery.viewPaddingOf(context).bottom + 16,
              ),
              child: TadabrButton(
                label: l.goalsAdd,
                icon: Icon(Icons.add_rounded, color: c.onaccent),
                onPressed: () => showAddGoalSheet(context),
              ),
            )
          : null,
      body: ListView(
        padding: EdgeInsets.fromLTRB(t.space.gutter, 12, t.space.gutter, 24),
        children: [
          Text(l.goalToday, style: t.text.displayM.copyWith(color: c.ink)),
          const SizedBox(height: 12),
          if (active.isEmpty)
            Text(l.goalNone, style: t.text.bodyM.copyWith(color: c.muted)),
          for (final g in active) ...[
            _TodayCard(
              goal: g,
              saved: switch (goalKindOf(g)) {
                final kind? => saved[kind],
                null => null,
              },
              done: goalDoneToday(done, g),
            ),
            const SizedBox(height: 12),
          ],
          if (ref.watch(atharProvider).isNotEmpty) ...[
            const SizedBox(height: 12),
            StatCard(
              onTap: () => context.push('/athar'),
              child: Row(
                spacing: 12,
                children: [
                  const AtharMark(size: 36),
                  Expanded(
                    child: Text(
                      l.atharTitle,
                      style: t.text.labelL.copyWith(color: c.ink),
                    ),
                  ),
                  Text(
                    l.atharCount(ref.watch(atharProvider).length),
                    style: t.text.caption.copyWith(color: c.muted),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.muted),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A goal today: its name, what it is, today's (or this week's) progress,
/// and a tick once done. Quran and hadith open their page; Memorise opens.
class _TodayCard extends ConsumerWidget {
  const _TodayCard({required this.goal, this.saved, required this.done});
  final Goal goal;
  final UserGoal? saved;
  final bool done;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final kind = goalKindOf(goal);
    final p = kind == null ? null : ref.watch(goalProgressProvider)[kind];
    final g = saved;
    final about = _about(l, goal, g);
    final open = switch (goal) {
      Goal.memorise => '/memorise',
      _ when kind != null => '/goals/$kind',
      _ => null,
    };
    return StatCard(
      onTap: open == null ? null : () => context.push(open),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          StatTitle(
            goalName(l, goal),
            trailing: done
                ? Icon(Icons.check_circle_rounded, color: c.accent)
                : open == null
                ? null
                : Icon(Icons.chevron_right_rounded, color: c.muted),
          ),
          if (about != null)
            Text(about, style: t.text.bodyM.copyWith(color: c.muted)),
          if (g != null && p != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: p.target == 0 ? 0 : (p.done / p.target).clamp(0, 1),
                minHeight: 6,
                color: c.accent,
                backgroundColor: c.line,
              ),
            ),
            Text(
              '${p.done.clamp(0, p.target)} / ${p.target} · '
              '${g.period == GoalPer.week ? l.goalThisWeek : l.goalToday}',
              style: t.text.caption.copyWith(color: c.muted),
            ),
            if (g.isQuran)
              Text(
                l.goalMushafRead(
                  ref.watch(khatmPagesProvider).value ?? 0,
                  mushafPageCount,
                ),
                style: t.text.caption.copyWith(color: c.muted),
              ),
          ],
        ],
      ),
    );
  }
}

/// The goals that are off; picking one opens its setup (Quran and hadith:
/// the amount; Memorise: the method). Sunnah routines need none.
Future<void> showAddGoalSheet(BuildContext context) => showQuranSheet<void>(
  context: context,
  title: AppLocalizations.of(context).goalsAdd,
  fit: true,
  builder: (_) => const _AddGoalList(),
);

class _AddGoalList extends ConsumerWidget {
  const _AddGoalList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final active = ref.watch(activeGoalsProvider);
    final router = GoRouter.of(context);
    final sheetHost = Navigator.of(context, rootNavigator: true).context;
    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(
        8,
        0,
        8,
        MediaQuery.viewPaddingOf(context).bottom + 16,
      ),
      children: [
        for (final g in manageableGoals)
          if (!active.contains(g))
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              title: Text(
                goalName(l, g),
                style: t.text.labelL.copyWith(color: c.ink),
              ),
              subtitle: switch (_about(l, g, null)) {
                final about? => Text(
                  about,
                  style: t.text.caption.copyWith(color: c.muted),
                ),
                null => null,
              },
              trailing: Icon(Icons.arrow_forward_rounded, color: c.accent),
              onTap: () {
                unawaited(HapticFeedback.selectionClick());
                Navigator.of(context).pop();
                // Read hadith daily: nothing to set up.
                if (g == Goal.hadith) {
                  unawaited(
                    saveGoal(
                      ref.read(userDbProvider),
                      kind: hadithGoalKey,
                      measure: 'count',
                      amount: 1,
                      per: GoalPer.day,
                      today: dayKey(dayOf(ref.read(clockProvider)())),
                    ),
                  );
                  unawaited(offerSyncOnce(sheetHost, ref, SyncNudge.goals));
                  return;
                }
                if (goalKindOf(g) case final kind?) {
                  unawaited(router.push('/goals/$kind/edit'));
                  return;
                }
                ref.read(onboardingProvider.notifier).toggleGoal(g);
                if (g == Goal.memorise) {
                  unawaited(router.push('/memorise'));
                } else {
                  unawaited(offerSyncOnce(sheetHost, ref, SyncNudge.goals));
                }
              },
            ),
      ],
    );
  }
}

/// Edit: each goal that is on, with a way to remove it.
class EditGoalsScreen extends ConsumerWidget {
  const EditGoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final c = t.color;
    final l = AppLocalizations.of(context);
    final active = ref.watch(activeGoalsProvider);
    final saved = ref.watch(goalsProvider).value ?? const {};

    Future<void> remove(Goal g) async {
      unawaited(HapticFeedback.selectionClick());
      if (!await confirmDeleteGoal(context, goalName(l, g))) return;
      await deleteGoalData(ref, kind: goalKindOf(g), goal: g);
    }

    return Scaffold(
      backgroundColor: ScreenTint.bg(context),
      appBar: AppBar(
        backgroundColor: ScreenTint.bg(context),
        title: Text(l.goalEdit, style: t.text.displayM.copyWith(color: c.ink)),
        actions: [
          TextButton(onPressed: () => context.pop(), child: Text(l.readerDone)),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          t.space.gutter,
          12,
          t.space.gutter,
          MediaQuery.viewPaddingOf(context).bottom + 24,
        ),
        children: [
          if (active.isEmpty)
            Text(l.goalNone, style: t.text.bodyM.copyWith(color: c.muted)),
          for (final g in active) ...[
            StatCard(
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          goalName(l, g),
                          style: t.text.labelL.copyWith(color: c.ink),
                        ),
                        if (_about(l, g, switch (goalKindOf(g)) {
                              final kind? => saved[kind],
                              null => null,
                            })
                            case final about?)
                          Text(
                            about,
                            style: t.text.bodyM.copyWith(color: c.muted),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l.atharAdd,
                    onPressed: () => addToAthar(context, ref, g),
                    icon: Icon(Icons.star_outline_rounded, color: c.ink),
                  ),
                  IconButton(
                    tooltip: l.goalRemove,
                    onPressed: () => remove(g),
                    icon: AppIcon.bin(color: c.ink, size: 22),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
