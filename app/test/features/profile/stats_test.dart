import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/data/user/user_db.dart';
import 'package:tadabr/features/goals/goals.dart';
import 'package:tadabr/features/profile/stats.dart';

ReadingLogData row(String day, int page, int seconds, {String goal = ''}) =>
    ReadingLogData(day: day, hour: 9, page: page, goal: goal, seconds: seconds);

void main() {
  test('a day counts pages on screen long enough, and all its minutes', () {
    final by = readingByDay([
      row('2026-12-01', 1, 30),
      row('2026-12-01', 2, 10), // a glance
      row('2026-12-01', 2, 15, goal: quranGoalKey), // adds up
      row('2026-12-01', 3, 5),
      row('2026-12-02', 4, 120),
    ]);
    expect(by['2026-12-01'], (pages: 2, minutes: 1));
    expect(by['2026-12-02'], (pages: 1, minutes: 2));
  });

  test('the best streak forgives one missed day, not two', () {
    DateTime d(int day) => DateTime(2026, 11, day);
    expect(bestStreakOf([]), 0);
    // 1, 2, (3 missed), 4, 5 → 4; then 8 after two missed → new run.
    expect(bestStreakOf([d(1), d(2), d(4), d(5), d(8), d(9)]), 4);
    expect(bestStreakOf([d(10), d(10), d(11)]), 2);
  });

  test('totals: pages, time, hadith and the mushaf covered once', () {
    final t = totalsOf(
      [
        row('2026-12-01', 5, 60),
        row('2026-12-02', 5, 60), // the same page again: read twice
        row('2026-12-02', 6, 10),
      ],
      [
        const GoalTick(day: '2026-12-01', goal: hadithGoalKey, count: 2),
        const GoalTick(day: '2026-12-02', goal: hadithGoalKey, count: 1),
      ],
    );
    expect(t, (pages: 2, minutes: 2, hadith: 3, mushafPages: 1));
  });
}
