import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/quran/quran_providers.dart' show mushafPageCount;
import '../../data/user/user_db.dart';
import '../../data/user/user_providers.dart';
import '../cards/cards.dart' show cardDaysProvider;
import '../goals/goals.dart';
import '../home/home_state.dart';
import '../onboarding/onboarding_state.dart' show QuranGoalKind;

/// What was read on one day: pages (each on screen at least
/// [pageReadSeconds] that day) and minutes. All reading counts here, from
/// a goal or not.
typedef DayReading = ({int pages, int minutes});

/// [log] by day ([dayKey]).
Map<String, DayReading> readingByDay(Iterable<ReadingLogData> log) {
  final seconds = <String, Map<int, int>>{};
  final total = <String, int>{};
  for (final r in log) {
    final day = seconds.putIfAbsent(r.day, () => {});
    day[r.page] = (day[r.page] ?? 0) + r.seconds;
    total[r.day] = (total[r.day] ?? 0) + r.seconds;
  }
  return {
    for (final MapEntry(key: day, value: pages) in seconds.entries)
      day: (
        pages: pages.values.where((s) => s >= pageReadSeconds).length,
        minutes: total[day]! ~/ 60,
      ),
  };
}

/// The longest run of active days, by the streak's own rule: one missed day
/// never breaks it, two in a row do.
int bestStreakOf(Iterable<DateTime> activeDays) {
  final days = {for (final d in activeDays) dayOf(d)}.toList()..sort();
  var best = 0, run = 0;
  DateTime? last;
  for (final d in days) {
    // A gap of one missed day keeps the run; more starts a new one.
    run = last != null && dayNumber(d) - dayNumber(last) <= 2 ? run + 1 : 1;
    if (run > best) best = run;
    last = d;
  }
  return best;
}

/// Everything read, all time.
typedef Totals = ({int pages, int minutes, int hadith, int mushafPages});

Totals totalsOf(Iterable<ReadingLogData> log, Iterable<GoalTick> ticks) {
  final byDay = readingByDay(log).values;
  // Different mushaf pages ever read through.
  final perPage = <int, int>{};
  for (final r in log) {
    perPage[r.page] = (perPage[r.page] ?? 0) + r.seconds;
  }
  return (
    pages: byDay.fold(0, (s, d) => s + d.pages),
    minutes: byDay.fold(0, (s, d) => s + d.minutes),
    hadith: ticks
        .where((t) => t.goal == hadithGoalKey)
        .fold(0, (s, t) => s + t.count),
    mushafPages: perPage.entries
        .where((e) => e.key <= mushafPageCount && e.value >= pageReadSeconds)
        .length,
  );
}

/// The whole reading log (goal reading and normal reading).
final readingLogAllProvider = StreamProvider<List<ReadingLogData>>((ref) {
  final db = ref.watch(userDbProvider);
  return db.select(db.readingLog).watch();
});

/// Every goal tick (hadith counted).
final goalTicksAllProvider = StreamProvider<List<GoalTick>>((ref) {
  final db = ref.watch(userDbProvider);
  return (db.select(
    db.goalTicks,
  )..orderBy([(t) => OrderingTerm(expression: t.day)])).watch();
});

final readingByDayProvider = Provider<Map<String, DayReading>>(
  (ref) => readingByDay(ref.watch(readingLogAllProvider).value ?? const []),
);

final totalsProvider = Provider<Totals>(
  (ref) => totalsOf(
    ref.watch(readingLogAllProvider).value ?? const [],
    ref.watch(goalTicksAllProvider).value ?? const [],
  ),
);

/// Totals for the days [from] to [to] ([dayKey]s, both included).
final periodTotalsProvider = Provider.family<Totals, (String, String)>((
  ref,
  range,
) {
  final (from, to) = range;
  bool inside(String day) => day.compareTo(from) >= 0 && day.compareTo(to) <= 0;
  return totalsOf(
    (ref.watch(readingLogAllProvider).value ?? const []).where(
      (r) => inside(r.day),
    ),
    (ref.watch(goalTicksAllProvider).value ?? const []).where(
      (t) => inside(t.day),
    ),
  );
});

/// The current streak, the best one and all active days.
typedef Streaks = ({int current, int best, int total});

/// Active days ([dayKey]), as on Home's streak: a routine or a dua card done.
final activeDaysProvider = Provider<Set<String>>(
  (ref) => {
    for (final MapEntry(:key, :value) in ref.watch(activityProvider).entries)
      if (value.isNotEmpty) key,
    ...?ref.watch(cardDaysProvider).value,
  },
);

final streaksProvider = Provider<Streaks>((ref) {
  final active = [
    for (final day in ref.watch(activeDaysProvider)) DateTime.parse(day),
  ];
  final s = streakOf(active, ref.watch(clockProvider)());
  return (current: s.days, best: bestStreakOf(active), total: s.total);
});

/// One goal's amount on each day: pages or minutes read from the goal, or
/// hadith counted.
Map<String, int> goalByDay(
  UserGoal g,
  Iterable<ReadingLogData> log,
  Iterable<GoalTick> ticks,
) {
  if (!g.isQuran) {
    return {
      for (final t in ticks.where((t) => t.goal == g.kind)) t.day: t.count,
    };
  }
  final own = readingByDay(log.where((r) => r.goal == g.kind));
  final minutes = g.quranMeasure == QuranGoalKind.minutes;
  return {
    for (final MapEntry(:key, :value) in own.entries)
      key: minutes ? value.minutes : value.pages,
  };
}
