import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/user/user_db.dart';
import '../../data/user/user_providers.dart';
import '../goals/goals.dart';
import '../goals/manage_goals_screen.dart' show goalKindOf;
import '../goals/reminders.dart' show clearGoalReminders;
import '../home/home_state.dart';
import '../onboarding/onboarding_state.dart';
import '../profile/stats.dart' show bestStreakOf;

/// A habit in Athar (Tadabr's hall of fame): one moved there instead of
/// deleted, or a Quran goal read to the end of the mushaf ([khatm]).
class AtharEntry {
  const AtharEntry({
    required this.goal,
    required this.start,
    required this.end,
    required this.endHour,
    required this.times,
    required this.best,
    this.khatm = false,
  });

  factory AtharEntry.fromJson(Map<String, dynamic> j) => AtharEntry(
    goal: Goal.values.asNameMap()[j['goal']] ?? Goal.readQuran,
    start: j['start'] as String,
    end: j['end'] as String,
    endHour: j['endHour'] as int? ?? 0,
    times: j['times'] as int? ?? 0,
    best: j['best'] as int? ?? 0,
    khatm: j['khatm'] as bool? ?? false,
  );

  final Goal goal;

  /// First and last day ([dayKey]); the hour it ended, for a khatm started
  /// again the same day.
  final String start;
  final String end;
  final int endHour;

  /// Days it was done, and the most days in a row.
  final int times;
  final int best;
  final bool khatm;

  Map<String, Object> toJson() => {
    'goal': goal.name,
    'start': start,
    'end': end,
    'endHour': endHour,
    'times': times,
    'best': best,
    'khatm': khatm,
  };
}

/// Athar, oldest first. Kept on the phone; synced with the account later.
class AtharNotifier extends Notifier<List<AtharEntry>> {
  static const storageKey = 'athar.v1';

  @override
  List<AtharEntry> build() {
    final raw = ref.read(sharedPreferencesProvider).getString(storageKey);
    if (raw == null) return const [];
    return [
      for (final e in (jsonDecode(raw) as List).cast<Map<String, dynamic>>())
        AtharEntry.fromJson(e),
    ];
  }

  Future<void> add(AtharEntry e) async {
    state = [...state, e];
    await ref
        .read(sharedPreferencesProvider)
        .setString(storageKey, jsonEncode([for (final e in state) e.toJson()]));
  }
}

final atharProvider = NotifierProvider<AtharNotifier, List<AtharEntry>>(
  AtharNotifier.new,
);

/// A habit's record from Home's ticks: the days done, the most in a row and
/// the first day.
({int times, int best, String? first}) habitRecord(
  Map<String, Set<Goal>> activity,
  Goal g,
) {
  final days = [
    for (final MapEntry(:key, :value) in activity.entries)
      if (value.contains(g)) key,
  ]..sort();
  return (
    times: days.length,
    best: bestStreakOf(days.map(DateTime.parse)),
    first: days.firstOrNull,
  );
}

/// Moves [g] to Athar: it leaves the goals, its record stays. Returns the
/// entry.
Future<AtharEntry> moveToAthar(WidgetRef ref, Goal g) async {
  final now = ref.read(clockProvider)();
  final today = dayKey(dayOf(now));
  final r = habitRecord(ref.read(activityProvider), g);
  final kind = goalKindOf(g);
  final db = ref.read(userDbProvider);
  final saved = kind == null ? null : await _goal(db, kind);
  final entry = AtharEntry(
    goal: g,
    start: saved?.startDay ?? r.first ?? today,
    end: today,
    endHour: now.hour,
    times: r.times,
    best: r.best,
  );
  await ref.read(atharProvider.notifier).add(entry);
  if (kind != null) {
    await removeGoal(db, kind);
    await clearGoalReminders(db, kind);
  } else if (ref.read(onboardingProvider).goals.contains(g)) {
    ref.read(onboardingProvider.notifier).toggleGoal(g);
  }
  return entry;
}

/// The Quran goal read to the end of the mushaf: recorded in Athar, then
/// started again from the first page ([again]) or ended. Returns the entry.
Future<AtharEntry?> finishQuran(WidgetRef ref, {required bool again}) async {
  final db = ref.read(userDbProvider);
  final g = await _goal(db, quranGoalKey);
  if (g == null) return null;
  final now = ref.read(clockProvider)();
  final today = dayKey(dayOf(now));
  final r = habitRecord(ref.read(activityProvider), Goal.readQuran);
  final entry = AtharEntry(
    goal: Goal.readQuran,
    start: g.startDay,
    end: today,
    endHour: now.hour,
    times: r.times,
    best: r.best,
    khatm: true,
  );
  await ref.read(atharProvider.notifier).add(entry);
  if (again) {
    await (db.update(
      db.userGoals,
    )..where((x) => x.kind.equals(quranGoalKey))).write(
      UserGoalsCompanion(startDay: Value(today), position: const Value(1)),
    );
  } else {
    await removeGoal(db, quranGoalKey);
    await clearGoalReminders(db, quranGoalKey);
  }
  return entry;
}

Future<UserGoal?> _goal(UserDb db, String kind) async =>
    (await db.select(db.userGoals).get())
        .where((g) => g.kind == kind)
        .firstOrNull;
