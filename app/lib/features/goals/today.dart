import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/user/user_providers.dart' show DuaCard;
import '../cards/cards.dart';
import '../home/home_state.dart';
import '../onboarding/onboarding_state.dart';
import 'goals.dart';
import 'manage_goals_screen.dart' show activeGoalsProvider, goalKindOf;

/// Today's routines that are done, as Home counts them: `goal:name` for the
/// goals and `card:id` for dua card routines.
final doneTodayProvider = Provider<Set<String>>((ref) {
  final today = dayOf(ref.watch(clockProvider)());
  final done = ref.watch(activityProvider)[dayKey(today)] ?? const {};
  final progress = ref.watch(goalProgressProvider);
  final saved = ref.watch(goalsProvider).value ?? const {};
  bool met(String? kind) {
    final p = progress[kind];
    return p != null && p.done >= p.target;
  }

  return {
    for (final g in ref.watch(activeGoalsProvider))
      if (done.contains(g) || met(goalKindOf(g))) 'goal:${g.name}',
    for (final card in ref.watch(cardsProvider).value ?? const <DuaCard>[])
      if (saved[cardGoalKey(card.id)] case final g?
          when routineIsOn(g.weekdays, today) && met(cardGoalKey(card.id)))
        'card:${card.id}',
  };
});

/// Whether [g] is done today.
bool goalDoneToday(Set<String> done, Goal g) => done.contains('goal:${g.name}');
