import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/quran/quran_providers.dart' show mushafPageCount;
import '../../data/user/user_db.dart';
import '../../data/user/user_providers.dart';
import '../athar/athar.dart' show atharProvider;
import '../home/home_state.dart';
import '../onboarding/onboarding_state.dart';

/// The person's goals (one Quran, one hadith), kept apart from normal reading
/// and listening: only reading opened from the Quran goal counts for it, and
/// the goal keeps its own place in the mushaf.

const quranGoalKey = 'quran';
const hadithGoalKey = 'hadith';

/// A page counts as read once it has been on screen this long (in a period).
const pageReadSeconds = 20;

/// One stretch on a page counts at most this long (the phone left open).
const _maxStretch = Duration(minutes: 5);

enum GoalPer { day, week }

extension UserGoalX on UserGoal {
  bool get isQuran => kind == quranGoalKey;

  /// The Quran goal's measure; hadith goals count hadith.
  QuranGoalKind get quranMeasure =>
      QuranGoalKind.values.asNameMap()[measure] ?? QuranGoalKind.pages;

  GoalPer get period => per == 'week' && _weekly ? GoalPer.week : GoalPer.day;

  /// Khatm, time and hadith are daily; Quran pages can be weekly.
  bool get _weekly => isQuran && quranMeasure == QuranGoalKind.pages;

  /// The period's target: pages, minutes or hadith.
  int get target => !isQuran
      ? 1 // Read hadith daily: no count.
      : switch (quranMeasure) {
          QuranGoalKind.khatm => khatmPagesPerDay(amount),
          _ => amount,
        };

  /// The routine on Home it belongs to.
  Goal get routine => isQuran ? Goal.readQuran : Goal.hadith;
}

/// The first day of [day]'s period: the day itself, or the Monday of its week.
DateTime periodStart(GoalPer per, DateTime day) {
  final d = dayOf(day);
  return per == GoalPer.day
      ? d
      : DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));
}

/// Progress on a goal in its current period, in the goal's unit.
typedef GoalProgress = ({int done, int target});

/// [log] is the Quran goal's reading log and [ticks] the hadith counted, both
/// from at least the start of the period that contains [today].
GoalProgress progressOf(
  UserGoal g,
  Iterable<ReadingLogData> log,
  Iterable<GoalTick> ticks,
  DateTime today,
) {
  final from = dayKey(periodStart(g.period, today));
  final to = dayKey(dayOf(today));
  bool inPeriod(String day) =>
      day.compareTo(from) >= 0 && day.compareTo(to) <= 0;
  if (!g.isQuran) {
    final n = ticks
        .where((t) => t.goal == g.kind && inPeriod(t.day))
        .fold(0, (s, t) => s + t.count);
    return (done: n, target: g.target);
  }
  final rows = log.where((r) => r.goal == g.kind && inPeriod(r.day));
  if (g.quranMeasure == QuranGoalKind.minutes) {
    return (
      done: rows.fold(0, (s, r) => s + r.seconds) ~/ 60,
      target: g.target,
    );
  }
  return (done: pagesRead(rows), target: g.target);
}

/// Different pages on screen at least [pageReadSeconds] in [rows], added up.
int pagesRead(Iterable<ReadingLogData> rows) {
  final seconds = <int, int>{};
  for (final r in rows) {
    seconds[r.page] = (seconds[r.page] ?? 0) + r.seconds;
  }
  return seconds.values.where((s) => s >= pageReadSeconds).length;
}

/// Goals keyed by kind. The first time, they are made from the onboarding
/// answers; after that, a goal the person removes stays removed.
final goalsProvider = StreamProvider<Map<String, UserGoal>>((ref) async* {
  final db = ref.watch(userDbProvider);
  final prefs = ref.read(sharedPreferencesProvider);
  const seeded = 'goals.seeded';
  // Watched: the reminder planner reads this during onboarding already, and
  // the answers are only final when onboarding ends.
  final completed = ref.watch(onboardingProvider.select((a) => a.completed));
  if (prefs.getBool(seeded) != true) {
    final a = ref.read(onboardingProvider);
    if (completed) {
      final today = dayKey(dayOf(ref.read(clockProvider)()));
      if (a.goals.contains(Goal.readQuran)) {
        await saveGoal(
          db,
          kind: quranGoalKey,
          measure: a.quranGoal.name,
          amount: switch (a.quranGoal) {
            QuranGoalKind.pages => a.pagesPerDay,
            QuranGoalKind.khatm => a.khatmDays,
            QuranGoalKind.minutes => a.minutes,
          },
          per: a.quranGoal == QuranGoalKind.pages && a.pagesWeekly
              ? GoalPer.week
              : GoalPer.day,
          today: today,
        );
      }
      if (a.goals.contains(Goal.hadith)) {
        await saveGoal(
          db,
          kind: hadithGoalKey,
          measure: 'count',
          amount: 1,
          per: GoalPer.day,
          today: today,
        );
      }
      await prefs.setBool(seeded, true);
    }
  }
  yield* db
      .select(db.userGoals)
      .watch()
      .map((gs) => {for (final g in gs) g.kind: g});
});

/// Sets a goal, keeping its place in the mushaf. A new khatm starts today.
Future<void> saveGoal(
  UserDb db, {
  required String kind,
  required String measure,
  required int amount,
  required GoalPer per,
  required String today,
  int? position,
}) async {
  final old = await (db.select(
    db.userGoals,
  )..where((g) => g.kind.equals(kind))).getSingleOrNull();
  final restart = old == null || old.measure != measure;
  await db
      .into(db.userGoals)
      .insertOnConflictUpdate(
        UserGoalsCompanion.insert(
          kind: kind,
          measure: measure,
          amount: amount,
          per: Value(per.name),
          position: Value(position ?? old?.position ?? 1),
          startDay: restart ? today : old.startDay,
        ),
      );
}

Future<void> removeGoal(UserDb db, String kind) =>
    (db.delete(db.userGoals)..where((g) => g.kind.equals(kind))).go();

/// The goals' log and ticks from the start of this week (the longest period).
final _recentLogProvider = StreamProvider<List<ReadingLogData>>((ref) {
  final db = ref.watch(userDbProvider);
  final from = dayKey(periodStart(GoalPer.week, ref.watch(clockProvider)()));
  return (db.select(db.readingLog)..where(
        (r) => r.day.isBiggerOrEqualValue(from) & r.goal.equals('').not(),
      ))
      .watch();
});

final _recentTicksProvider = StreamProvider<List<GoalTick>>((ref) {
  final db = ref.watch(userDbProvider);
  final from = dayKey(periodStart(GoalPer.week, ref.watch(clockProvider)()));
  return (db.select(
    db.goalTicks,
  )..where((t) => t.day.isBiggerOrEqualValue(from))).watch();
});

/// Whether goal progress has loaded (goals, this week's log and ticks).
final goalProgressReadyProvider = Provider<bool>(
  (ref) =>
      ref.watch(goalsProvider).hasValue &&
      ref.watch(_recentLogProvider).hasValue &&
      ref.watch(_recentTicksProvider).hasValue,
);

/// Progress on each goal in its current period.
final goalProgressProvider = Provider<Map<String, GoalProgress>>((ref) {
  final goals = ref.watch(goalsProvider).value ?? const {};
  final log = ref.watch(_recentLogProvider).value ?? const [];
  final ticks = ref.watch(_recentTicksProvider).value ?? const [];
  final now = ref.watch(clockProvider)();
  return {for (final g in goals.values) g.kind: progressOf(g, log, ticks, now)};
});

/// Pages owed from days before [today] for a daily pages or khatm goal set
/// on [startDay]: each day adds the target and takes off what was read that
/// day, never below nothing (reading ahead does not lower a later day).
int missedBefore({
  required int daily,
  required String startDay,
  required DateTime today,
  required Map<String, int> readPerDay,
}) {
  var owed = 0;
  final end = dayOf(today);
  for (
    var d = dayOf(DateTime.parse(startDay));
    d.isBefore(end);
    d = DateTime(d.year, d.month, d.day + 1)
  ) {
    owed = (owed + daily - (readPerDay[dayKey(d)] ?? 0)).clamp(0, 1 << 30);
  }
  return owed;
}

/// Whether a goal carries unread pages on to the next day: daily pages and
/// khatm goals (a khatm then still ends on time). Not minutes or weekly.
bool carriesMissed(UserGoal g) =>
    g.isQuran &&
    g.quranMeasure != QuranGoalKind.minutes &&
    g.period == GoalPer.day;

/// The Quran goal's pages still missed from earlier days, after what today's
/// reading beyond its own target has paid off.
final quranMissedProvider = StreamProvider<int>((ref) {
  final db = ref.watch(userDbProvider);
  final g = ref.watch(goalsProvider).value?[quranGoalKey];
  if (g == null || !carriesMissed(g)) return Stream.value(0);
  final now = ref.watch(clockProvider)();
  return (db.select(db.readingLog)..where(
        (r) =>
            r.goal.equals(quranGoalKey) &
            r.day.isBiggerOrEqualValue(g.startDay),
      ))
      .watch()
      .map((rows) => missedNow(g, rows, now));
});

int missedNow(UserGoal g, Iterable<ReadingLogData> rows, DateTime now) {
  final byDay = <String, List<ReadingLogData>>{};
  for (final r in rows) {
    (byDay[r.day] ??= []).add(r);
  }
  final read = {for (final e in byDay.entries) e.key: pagesRead(e.value)};
  final missed = missedBefore(
    daily: g.target,
    startDay: g.startDay,
    today: now,
    readPerDay: read,
  );
  final extraToday = (read[dayKey(dayOf(now))] ?? 0) - g.target;
  return (missed - extraToday.clamp(0, missed)).clamp(0, missed);
}

/// The pages the Quran goal's reader shows in one sitting: from its place to
/// what is left of the period's target (at least the one page). Once that is
/// read, the pages missed on earlier days are a sitting of their own:
/// [missed] is how many there were when it opened (0 for the day's reading).
/// A goal in minutes has no page count: it runs on to the end of the mushaf.
/// Read once when the reader opens.
typedef QuranPortion = ({int first, int last, int missed});

final quranPortionProvider = FutureProvider.autoDispose<QuranPortion?>((
  ref,
) async {
  final db = ref.read(userDbProvider);
  final g = await (db.select(
    db.userGoals,
  )..where((x) => x.kind.equals(quranGoalKey))).getSingleOrNull();
  if (g == null) return null;
  var first = g.position.clamp(1, mushafPageCount);
  // The goal's place is the last page on screen: once read, start after it.
  final atPlace = await (db.select(
    db.readingLog,
  )..where((r) => r.goal.equals(quranGoalKey) & r.page.equals(first))).get();
  if (pagesRead(atPlace) > 0 && first < mushafPageCount) first++;
  if (g.quranMeasure == QuranGoalKind.minutes) {
    return (first: first, last: mushafPageCount, missed: 0);
  }
  final p = await _progressNow(ref, db, quranGoalKey);
  var left = p == null ? g.target : (p.target - p.done).clamp(0, p.target);
  var missed = 0;
  // Today's is read: the pages missed on earlier days, from where it stopped.
  if (left == 0 && carriesMissed(g)) {
    final rows =
        await (db.select(db.readingLog)..where(
              (r) =>
                  r.goal.equals(quranGoalKey) &
                  r.day.isBiggerOrEqualValue(g.startDay),
            ))
            .get();
    left = missed = missedNow(g, rows, ref.read(clockProvider)());
  }
  return (
    first: first,
    last: (first + left - 1).clamp(first, mushafPageCount),
    missed: missed,
  );
});

/// Pages of the mushaf read for the Quran goal since it was set or started
/// again (out of 604). Whatever its measure, the goal ends when this is full.
final khatmPagesProvider = StreamProvider<int>((ref) {
  final db = ref.watch(userDbProvider);
  final goal = ref.watch(goalsProvider).value?[quranGoalKey];
  if (goal == null) return Stream.value(0);
  // Started again the day the last one finished: from the next hour on.
  final last = ref
      .watch(atharProvider)
      .where((e) => e.khatm && e.end == goal.startDay)
      .lastOrNull;
  return (db.select(db.readingLog)..where(
        (r) =>
            r.goal.equals(quranGoalKey) &
            r.day.isBiggerOrEqualValue(goal.startDay),
      ))
      .watch()
      .map(
        (rows) => pagesRead(
          last == null
              ? rows
              : rows.where((r) => r.day != last.end || r.hour > last.endHour),
        ),
      );
});

/// The Quran goal has been read to the end of the mushaf and not yet
/// finished or started again.
final quranFinishedProvider = Provider<bool>((ref) {
  final g = ref.watch(goalsProvider).value?[quranGoalKey];
  if (g == null) return false;
  if ((ref.watch(khatmPagesProvider).value ?? 0) < mushafPageCount) {
    return false;
  }
  return !ref.watch(atharProvider).any((e) => e.khatm && e.start == g.startDay);
});

/// Ticks the goal's routine for today when its period's target is reached.
/// Only as it is reached, so unticking by hand afterwards is respected.
Future<void> _tickIfReached(
  Ref ref,
  UserGoal g,
  GoalProgress before,
  GoalProgress after,
  DateTime today,
) async {
  if (before.done >= g.target || after.done < g.target) return;
  final done = ref.read(activityProvider)[dayKey(today)] ?? const {};
  if (!done.contains(g.routine)) {
    ref.read(activityProvider.notifier).toggle(today, g.routine);
  }
}

Future<GoalProgress?> _progressNow(Ref ref, UserDb db, String kind) async {
  final g = await (db.select(
    db.userGoals,
  )..where((x) => x.kind.equals(kind))).getSingleOrNull();
  if (g == null) return null;
  final now = ref.read(clockProvider)();
  final from = dayKey(periodStart(g.period, now));
  final log = await (db.select(
    db.readingLog,
  )..where((r) => r.day.isBiggerOrEqualValue(from))).get();
  final ticks = await (db.select(
    db.goalTicks,
  )..where((t) => t.day.isBiggerOrEqualValue(from))).get();
  return progressOf(g, log, ticks, now);
}

/// Adds one hadith to today's count for the hadith goal; when the goal is
/// already met, starts today's count again (unticking it).
final hadithTapProvider = Provider<Future<void> Function()>(
  (ref) =>
      () => _tapHadith(ref),
);

Future<void> _tapHadith(Ref ref) async {
  final db = ref.read(userDbProvider);
  final g = (await (db.select(
    db.userGoals,
  )..where((x) => x.kind.equals(hadithGoalKey))).getSingleOrNull());
  if (g == null) return;
  final now = ref.read(clockProvider)();
  final today = dayOf(now);
  final key = dayKey(today);
  final before = (await _progressNow(ref, db, hadithGoalKey))!;
  if (before.done >= g.target) {
    await (db.delete(
      db.goalTicks,
    )..where((t) => t.day.equals(key) & t.goal.equals(hadithGoalKey))).go();
    final done = ref.read(activityProvider)[key] ?? const {};
    if (done.contains(Goal.hadith)) {
      ref.read(activityProvider.notifier).toggle(today, Goal.hadith);
    }
    return;
  }
  await db
      .into(db.goalTicks)
      .insert(
        GoalTicksCompanion.insert(day: key, goal: hadithGoalKey, count: 1),
        onConflict: DoUpdate(
          (old) =>
              GoalTicksCompanion.custom(count: old.count + const Constant(1)),
        ),
      );
  final after = (await _progressNow(ref, db, hadithGoalKey))!;
  await _tickIfReached(ref, g, before, after, today);
}

/// Counts time on the page being read. Readers call [show] when a page comes
/// on screen ([goal] when opened from a goal) and [hide] when they close.
/// Time stops while the app is in the background.
class ReadingTracker {
  ReadingTracker(this._ref) {
    _lifecycle = AppLifecycleListener(
      onHide: _flush,
      onShow: () {
        if (_page != null) _since = _now();
      },
    );
  }

  final Ref _ref;
  late final AppLifecycleListener _lifecycle;

  /// While a goal is read, time is written every few seconds so its
  /// progress moves as the person reads, not only when the page turns.
  Timer? _beat;
  int? _page;
  var _goal = '';
  DateTime? _since;

  DateTime _now() => _ref.read(clockProvider)();

  /// [page] is now on screen. [goal] is the goal it is read for, if any.
  void show(int page, {String goal = ''}) {
    if (page == _page && goal == _goal) return;
    _flush();
    _page = page;
    _goal = goal;
    _since = _now();
    _beat?.cancel();
    if (goal.isNotEmpty) {
      _savePosition(goal, page);
      _beat = Timer.periodic(const Duration(seconds: 10), (_) {
        if (_since == null) return; // in the background
        _flush();
        _since = _now();
      });
    }
  }

  /// [page] was read to its end and scrolled past (the ayah reader in goal
  /// reading): it counts as read today, whatever time it was on top.
  Future<void> passed(int page, {required String goal}) async {
    final db = _ref.read(userDbProvider);
    final today = dayKey(dayOf(_now()));
    final rows =
        await (db.select(db.readingLog)..where(
              (r) =>
                  r.day.equals(today) &
                  r.page.equals(page) &
                  r.goal.equals(goal),
            ))
            .get();
    final have = rows.fold(0, (n, r) => n + r.seconds);
    if (have >= pageReadSeconds) return;
    await _record(page, goal, _now(), pageReadSeconds - have);
  }

  /// The reader closed.
  void hide() {
    _beat?.cancel();
    _flush();
    _page = null;
  }

  void dispose() {
    _beat?.cancel();
    _lifecycle.dispose();
  }

  Future<void> _savePosition(String goal, int page) {
    final db = _ref.read(userDbProvider);
    return (db.update(db.userGoals)..where((g) => g.kind.equals(goal))).write(
      UserGoalsCompanion(position: Value(page)),
    );
  }

  void _flush() {
    final page = _page, since = _since;
    _since = null;
    if (page == null || since == null) return;
    var spent = _now().difference(since);
    if (spent > _maxStretch) spent = _maxStretch;
    if (spent.inSeconds <= 0) return;
    _record(page, _goal, since, spent.inSeconds);
  }

  Future<void> _record(int page, String goal, DateTime at, int seconds) async {
    final db = _ref.read(userDbProvider);
    final before = goal.isEmpty ? null : await _progressNow(_ref, db, goal);
    await db
        .into(db.readingLog)
        .insert(
          ReadingLogCompanion.insert(
            day: dayKey(dayOf(at)),
            hour: at.hour,
            page: page,
            goal: Value(goal),
            seconds: seconds,
          ),
          onConflict: DoUpdate(
            (old) => ReadingLogCompanion.custom(
              seconds: old.seconds + Variable(seconds),
            ),
          ),
        );
    if (before == null) return;
    final after = (await _progressNow(_ref, db, goal))!;
    final g = await (db.select(
      db.userGoals,
    )..where((x) => x.kind.equals(goal))).getSingle();
    await _tickIfReached(_ref, g, before, after, dayOf(_now()));
  }
}

final readingTrackerProvider = Provider<ReadingTracker>((ref) {
  final t = ReadingTracker(ref);
  ref.onDispose(t.dispose);
  return t;
});
