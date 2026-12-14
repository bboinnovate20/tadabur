import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadabr/data/user/user_db.dart'
    show UserGoalsCompanion;
import 'package:tadabr/data/user/user_providers.dart';
import 'package:tadabr/features/goals/goals.dart';
import 'package:tadabr/features/goals/reminders.dart';
import 'package:tadabr/features/home/home_state.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Thursday 3 December 2026, 9:00.
  late DateTime now;
  const today = '2026-12-03';

  Future<ProviderContainer> make(OnboardingAnswers a) async {
    now = DateTime(2026, 12, 3, 9);
    SharedPreferences.setMockInitialValues({
      OnboardingNotifier.storageKey: jsonEncode(a.toJson()),
    });
    final prefs = await SharedPreferences.getInstance();
    final db = UserDb(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        userDbProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(() async {
      c.dispose();
      await db.close();
    });
    // Seeds the goals from the onboarding answers. Listened to, as Home
    // does (Riverpod pauses providers nobody listens to).
    c.listen(goalsProvider, (_, _) {});
    await c.read(goalsProvider.future);
    return c;
  }

  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  /// Reads [page] for [seconds] ([goal] when opened from the goal).
  Future<void> read(
    ProviderContainer c,
    int page,
    int seconds, {
    String goal = quranGoalKey,
  }) async {
    final t = c.read(readingTrackerProvider)..show(page, goal: goal);
    now = now.add(Duration(seconds: seconds));
    t.hide();
    await settle();
  }

  test('goals and reminders picked in onboarding are there when it ends, '
      'without a restart', () async {
    final c = await make(
      const OnboardingAnswers(
        goals: {Goal.readQuran, Goal.hadith, Goal.memorise},
        reminderPrayers: {Prayer.fajr},
        remindersWanted: true,
      ),
    );
    // The reminder planner listens from the start of the app.
    c.listen(remindersProvider, (_, _) {});
    await c.read(remindersProvider.future);
    expect(c.read(goalsProvider).value, isEmpty);

    c.read(onboardingProvider.notifier).finish();
    await settle();
    await c.read(goalsProvider.future);
    await c.read(remindersProvider.future);
    expect(c.read(goalsProvider).value!.keys, {quranGoalKey, hadithGoalKey});
    expect(c.read(remindersProvider).value!['']!.single.prayer, 'fajr');
  });

  Future<UserGoal> goal(ProviderContainer c, String kind) async {
    final db = c.read(userDbProvider);
    return (db.select(
      db.userGoals,
    )..where((g) => g.kind.equals(kind))).getSingle();
  }

  Future<GoalProgress> progress(ProviderContainer c, String kind) async {
    final db = c.read(userDbProvider);
    return progressOf(
      await goal(c, kind),
      await db.select(db.readingLog).get(),
      await db.select(db.goalTicks).get(),
      now,
    );
  }

  bool ticked(ProviderContainer c, Goal g) =>
      c.read(activityProvider)[today]?.contains(g) ?? false;

  const onb = OnboardingAnswers(
    goals: {Goal.readQuran, Goal.hadith},
    pagesPerDay: 2,
    completed: true,
  );

  test('goals are made once from onboarding', () async {
    final c = await make(onb);
    final q = await goal(c, quranGoalKey);
    expect((q.measure, q.amount, q.per, q.position), ('pages', 2, 'day', 1));
    final h = await goal(c, hadithGoalKey);
    expect((h.measure, h.amount), ('count', 1));
    // Removed goals stay removed.
    await removeGoal(c.read(userDbProvider), hadithGoalKey);
    await settle();
    expect(c.read(goalsProvider).value!.keys, [quranGoalKey]);
  });

  test('pages a week chosen in onboarding make a weekly goal', () async {
    final c = await make(onb.copyWith(pagesPerDay: 10, pagesWeekly: true));
    final q = await goal(c, quranGoalKey);
    expect((q.measure, q.amount, q.per), ('pages', 10, 'week'));
  });

  test('only reading opened from the goal counts for it', () async {
    final c = await make(onb);
    await read(c, 300, 60, goal: ''); // normal reading
    expect(await progress(c, quranGoalKey), (done: 0, target: 2));
    await read(c, 1, 10); // a glance
    await read(c, 2, 30);
    expect(await progress(c, quranGoalKey), (done: 1, target: 2));
    expect(ticked(c, Goal.readQuran), isFalse);
    await read(c, 1, 15); // the glance adds up
    expect(await progress(c, quranGoalKey), (done: 2, target: 2));
    expect(ticked(c, Goal.readQuran), isTrue);
  });

  test('the goal keeps its own place; the hour is logged', () async {
    final c = await make(onb);
    await read(c, 45, 30);
    await read(c, 300, 30, goal: '');
    expect((await goal(c, quranGoalKey)).position, 45);
    final rows = await c
        .read(userDbProvider)
        .select(c.read(userDbProvider).readingLog)
        .get();
    expect(
      {for (final r in rows) (r.page, r.goal, r.hour)},
      {(45, quranGoalKey, 9), (300, '', 9)},
    );
  });

  test('a weekly goal adds up the week from Monday', () async {
    final c = await make(onb);
    final db = c.read(userDbProvider);
    await saveGoal(
      db,
      kind: quranGoalKey,
      measure: 'pages',
      amount: 3,
      per: GoalPer.week,
      today: today,
    );
    now = DateTime(2026, 11, 30, 9); // Monday
    await read(c, 10, 30);
    now = DateTime(2026, 11, 29, 9); // the Sunday before: last week
    await read(c, 11, 30);
    now = DateTime(2026, 12, 3, 9);
    await read(c, 12, 30);
    expect(await progress(c, quranGoalKey), (done: 2, target: 3));
  });

  test('time left open on a page counts at most five minutes', () async {
    final c = await make(
      onb.copyWith(quranGoal: QuranGoalKind.minutes, minutes: 10),
    );
    await read(c, 3, 3 * 3600);
    expect(await progress(c, quranGoalKey), (done: 5, target: 10));
  });

  test('unticking by hand is respected after the goal is reached', () async {
    final c = await make(onb.copyWith(pagesPerDay: 1));
    await read(c, 1, 30);
    expect(ticked(c, Goal.readQuran), isTrue);
    c.read(activityProvider.notifier).toggle(now, Goal.readQuran);
    await read(c, 2, 30);
    expect(ticked(c, Goal.readQuran), isFalse);
  });

  test(
    'hadith: read daily, no count; a tap marks today, another starts again',
    () async {
      final c = await make(onb);
      await saveGoal(
        c.read(userDbProvider),
        kind: hadithGoalKey,
        measure: 'count',
        amount: 2,
        per: GoalPer.week,
        today: today,
      );
      final tap = c.read(hadithTapProvider);
      await tap();
      // Old amounts and weekly settings no longer matter: one a day.
      expect(await progress(c, hadithGoalKey), (done: 1, target: 1));
      expect(ticked(c, Goal.hadith), isTrue);
      await tap();
      expect(await progress(c, hadithGoalKey), (done: 0, target: 1));
      expect(ticked(c, Goal.hadith), isFalse);
    },
  );

  test(
    'khatm: a day is the whole mushaf over the days; a new one restarts',
    () async {
      final c = await make(
        onb.copyWith(quranGoal: QuranGoalKind.khatm, khatmDays: 30),
      );
      expect((await progress(c, quranGoalKey)).target, 21);
      final db = c.read(userDbProvider);
      await saveGoal(
        db,
        kind: quranGoalKey,
        measure: 'pages',
        amount: 2,
        per: GoalPer.day,
        today: '2026-12-10',
      );
      expect((await goal(c, quranGoalKey)).startDay, '2026-12-10');
    },
  );

  group('missed pages carry on', () {
    final thu = DateTime(2026, 12, 3, 9);
    test('each short day adds what was left; it keeps building', () {
      expect(
        missedBefore(
          daily: 10,
          startDay: '2026-12-01',
          today: thu,
          readPerDay: {'2026-12-01': 4, '2026-12-02': 0},
        ),
        16,
      );
    });
    test('reading more pays off missed pages, never a later day', () {
      // Ahead on the 1st does not lower the 2nd.
      expect(
        missedBefore(
          daily: 10,
          startDay: '2026-12-01',
          today: thu,
          readPerDay: {'2026-12-01': 25, '2026-12-02': 6},
        ),
        4,
      );
      // Behind on the 1st, made up on the 2nd.
      expect(
        missedBefore(
          daily: 10,
          startDay: '2026-12-01',
          today: thu,
          readPerDay: {'2026-12-01': 0, '2026-12-02': 20},
        ),
        0,
      );
    });
    test('nothing is missed on the first day', () {
      expect(
        missedBefore(
          daily: 10,
          startDay: '2026-12-03',
          today: thu,
          readPerDay: const {},
        ),
        0,
      );
    });

    test('the day comes first, then the missed pages on their own', () async {
      final c = await make(onb.copyWith(quranGoal: QuranGoalKind.pages));
      final db = c.read(userDbProvider);
      await db
          .update(db.userGoals)
          .write(
            const UserGoalsCompanion(
              startDay: Value('2026-12-01'),
              position: Value(10),
              amount: Value(2),
            ),
          );
      Future<QuranPortion?> portion() {
        c.invalidate(quranPortionProvider);
        c.listen(quranPortionProvider, (_, _) {});
        return c.read(quranPortionProvider.future);
      }

      // Two days of two pages missed; today's two come first.
      expect(await portion(), (first: 10, last: 11, missed: 0));
      await read(c, 10, 30);
      await read(c, 11, 30);
      expect(await portion(), (first: 12, last: 15, missed: 4));
      // Stopping after one takes only that one off.
      await read(c, 12, 30);
      expect(await portion(), (first: 13, last: 15, missed: 3));
    });
  });
}
