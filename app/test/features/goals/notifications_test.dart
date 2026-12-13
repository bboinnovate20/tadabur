import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/data/user/user_providers.dart';
import 'package:tadabr/features/cards/cards.dart' show weekdayBit;
import 'package:tadabr/features/goals/notifications.dart';
import 'package:tadabr/features/goals/reminder_texts.dart';
import 'package:tadabr/features/home/home_state.dart' show PrayerDay;
import 'package:tadabr/features/onboarding/onboarding_state.dart' show Prayer;
import 'package:tadabr/l10n/generated/app_localizations.dart';

UserGoal goal(String kind, {String per = 'day', int weekdays = 0}) => UserGoal(
  kind: kind,
  measure: kind == 'quran' ? 'pages' : 'count',
  amount: 1,
  per: per,
  position: 1,
  startDay: '2026-12-01',
  weekdays: weekdays,
);

var _id = 0;
GoalReminder at(String goal, {Prayer? prayer, int offset = 0, int? minute}) =>
    GoalReminder(
      id: _id++,
      goal: goal,
      mode: prayer != null ? 'prayer' : 'time',
      prayer: prayer?.name,
      offset: offset,
      minuteOfDay: minute,
    );

const names = {
  'quran': 'Read the Quran',
  'hadith': 'Hadith',
  'card:1': 'Morning',
};
final l = lookupAppLocalizations(const Locale('en'));
const london = (lat: 51.5, lng: -0.12);

void main() {
  // Friday 11 Dec 2026, 09:00.
  final now = DateTime(2026, 12, 11, 9);
  final goals = {'quran': goal('quran'), 'hadith': goal('hadith')};
  const none = <String, ({int done, int target})>{};

  test('general times remind of every goal, each day ahead', () {
    final plan = planReminders(
      now: now,
      reminders: {
        '': [at('', minute: 17 * 60)],
      },
      goals: goals,
      progress: none,
      names: names,
      location: null,
      l: l,
      days: 3,
    );
    expect(plan.map((p) => p.at), [
      DateTime(2026, 12, 11, 17),
      DateTime(2026, 12, 12, 17),
      DateTime(2026, 12, 13, 17),
    ]);
    expect(plan.first.title, "Today's routine is ready");
    expect(plan.first.tasks, ['Read the Quran', 'Hadith']);
    expect(plan.map((p) => p.id), [0, 1, 2]);
  });

  test('a time already past today waits for tomorrow', () {
    final plan = planReminders(
      now: now,
      reminders: {
        '': [at('', minute: 7 * 60)],
      },
      goals: goals,
      progress: none,
      names: names,
      location: null,
      l: l,
      days: 2,
    );
    expect(plan.single.at, DateTime(2026, 12, 12, 7));
  });

  test('after a prayer follows that day\'s prayer time, plus the offset', () {
    final plan = planReminders(
      now: now,
      reminders: {
        '': [at('', prayer: Prayer.maghrib, offset: 20)],
      },
      goals: goals,
      progress: none,
      names: names,
      location: london,
      l: l,
      days: 2,
    );
    final tomorrow = PrayerDay.at(
      london,
      DateTime(2026, 12, 12, 0, 1),
    ).times[Prayer.maghrib]!;
    expect(plan.last.at, tomorrow.add(const Duration(minutes: 20)));
    expect(plan, hasLength(2));
  });

  test('without a location, prayer reminders wait', () {
    final plan = planReminders(
      now: now,
      reminders: {
        '': [at('', prayer: Prayer.isha)],
      },
      goals: goals,
      progress: none,
      names: names,
      location: null,
      l: l,
    );
    expect(plan, isEmpty);
  });

  test('a goal done today is not reminded today, only from tomorrow', () {
    final plan = planReminders(
      now: now,
      reminders: {
        '': [at('', minute: 17 * 60)],
      },
      goals: goals,
      progress: const {
        'quran': (done: 5, target: 5),
        'hadith': (done: 0, target: 1),
      },
      names: names,
      location: null,
      l: l,
      days: 2,
    );
    expect(plan.first.tasks, ['Hadith']);
    expect(plan.last.tasks, ['Read the Quran', 'Hadith']);
  });

  test('a goal with its own times leaves the general ones', () {
    final plan = planReminders(
      now: now,
      reminders: {
        '': [at('', minute: 17 * 60)],
        'quran': [at('quran', minute: 6 * 60)],
      },
      goals: goals,
      progress: none,
      names: names,
      location: null,
      l: l,
      days: 2,
    );
    expect(plan.map((p) => (p.at.hour, p.title)), [
      (17, "Today's routine is ready"),
      (6, 'Read the Quran'),
      (17, "Today's routine is ready"),
    ]);
  });

  test('a card routine is reminded on its own days only', () {
    final plan = planReminders(
      now: now,
      reminders: {
        'card:1': [at('card:1', minute: 18 * 60)],
      },
      goals: {
        'card:1': goal('card:1', weekdays: weekdayBit(DateTime.saturday)),
      },
      progress: none,
      names: names,
      location: null,
      l: l,
    );
    // Saturdays only: the 12th, then the 19th is past the week.
    expect(plan.single.at, DateTime(2026, 12, 12, 18));
  });

  test('never more than iOS keeps', () {
    final plan = planReminders(
      now: now,
      reminders: {
        '': [for (var h = 10; h < 23; h++) at('', minute: h * 60)],
      },
      goals: goals,
      progress: none,
      names: names,
      location: null,
      l: l,
    );
    expect(plan, hasLength(maxPlanned));
  });

  test('prayer times: one each, with a routine due then in the same one', () {
    const verse = (arabic: 'ع', english: 'A verse', reference: 'Al-Baqarah 2');
    const onPrayer = (arabic: 'ص', english: 'On prayer', reference: 'Ta-Ha');
    final plan = planReminders(
      now: now,
      reminders: {
        '': [
          at('', prayer: Prayer.maghrib),
          at('', prayer: Prayer.isha, offset: 10),
        ],
      },
      goals: goals,
      progress: none,
      names: names,
      location: london,
      l: l,
      texts: const ReminderTexts(
        routine: [verse],
        prayer: {
          Prayer.maghrib: [onPrayer],
        },
      ),
      prayerTimes: true,
      days: 1,
    );
    expect(plan.map((p) => (p.title, p.tasks.length, p.prayer)), [
      ('Time for Dhuhr', 0, true),
      ('Time for Asr', 0, true),
      ('Time for Maghrib', 2, false),
      ('Time for Isha', 0, true),
      ("Today's routine is ready", 2, false),
    ]);
    expect(plan[2].text, onPrayer);
    expect(plan.last.text, verse);

    final json =
        jsonDecode(remindersJson(plan, fullScreen: true))
            as Map<String, dynamic>;
    expect(json['fullScreen'], true);
    final item = (json['items'] as List)[2] as Map<String, dynamic>;
    expect(item['at'], plan[2].at.millisecondsSinceEpoch);
    expect(item['kind'], 'routine');
    expect(item['tasks'], ['Read the Quran', 'Hadith']);
    expect(item['reference'], 'Ta-Ha');
  });

  test('only the Quran due: Begin opens its reader', () {
    final plan = planReminders(
      now: now,
      reminders: {
        'quran': [at('quran', minute: 20 * 60)],
      },
      goals: {'quran': goal('quran')},
      progress: none,
      names: names,
      location: null,
      l: l,
      days: 1,
    );
    expect(plan.single.route, '/goal/quran');
    expect(plan.single.title, 'Read the Quran');
  });
}
