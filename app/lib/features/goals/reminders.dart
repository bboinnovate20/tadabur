import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/user/user_db.dart';
import '../../data/user/user_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../home/widgets/prayer_card.dart' show prayerName;
import '../onboarding/onboarding_state.dart';

/// Reminders for today's goals. The general times remind of every goal not
/// done yet; a goal with times of its own is reminded at those instead.
/// Notifications are scheduled once the reminders feature adds them; until
/// then the times are saved and shown.

/// A time to remind: around a prayer, or a time of day.
typedef ReminderTime = ({Prayer? prayer, int offset, int? minuteOfDay});

ReminderTime timeOf(GoalReminder r) => (
  prayer: Prayer.values.asNameMap()[r.prayer],
  offset: r.offset,
  minuteOfDay: r.minuteOfDay,
);

/// Every reminder, general ones first, by goal key ('' = general).
final remindersProvider = StreamProvider<Map<String, List<GoalReminder>>>((
  ref,
) async* {
  final db = ref.watch(userDbProvider);
  final prefs = ref.read(sharedPreferencesProvider);
  const seeded = 'reminders.seeded';
  // Watched: the reminder planner reads this during onboarding already, and
  // the answers are only final when onboarding ends.
  final completed = ref.watch(onboardingProvider.select((a) => a.completed));
  if (prefs.getBool(seeded) != true) {
    final a = ref.read(onboardingProvider);
    if (completed) {
      // The reminders chosen in onboarding become the general times.
      final times = <ReminderTime>[
        if (a.remindersWanted && a.reminderMode == ReminderMode.afterPrayers)
          for (final p in Prayer.values)
            if (a.reminderPrayers.contains(p))
              (prayer: p, offset: 0, minuteOfDay: null),
        if (a.remindersWanted && a.reminderMode == ReminderMode.customTimes)
          for (final m in a.customTimes)
            (prayer: null, offset: 0, minuteOfDay: m),
      ];
      for (final t in times) {
        await addReminder(db, '', t);
      }
      await prefs.setBool(seeded, true);
    }
  }
  yield* db.select(db.goalReminders).watch().map((rs) {
    final out = <String, List<GoalReminder>>{};
    for (final r in rs) {
      (out[r.goal] ??= []).add(r);
    }
    for (final list in out.values) {
      list.sort((a, b) => _order(a).compareTo(_order(b)));
    }
    return out;
  });
});

/// Prayers in their order, then times of day.
int _order(GoalReminder r) {
  final p = Prayer.values.asNameMap()[r.prayer];
  return p != null ? p.index * 1000 + r.offset : 10000 + (r.minuteOfDay ?? 0);
}

Future<void> addReminder(UserDb db, String goal, ReminderTime t) => db
    .into(db.goalReminders)
    .insert(
      GoalRemindersCompanion.insert(
        goal: Value(goal),
        mode: t.prayer != null ? 'prayer' : 'time',
        prayer: Value(t.prayer?.name),
        offset: Value(t.offset),
        minuteOfDay: Value(t.minuteOfDay),
      ),
    );

Future<void> removeReminder(UserDb db, int id) =>
    (db.delete(db.goalReminders)..where((r) => r.id.equals(id))).go();

/// Removes a goal's own times: it follows the general times again.
Future<void> clearGoalReminders(UserDb db, String goal) =>
    (db.delete(db.goalReminders)..where((r) => r.goal.equals(goal))).go();

/// "After Fajr", "20 min after Maghrib", "15 min before Isha", "17:00".
String reminderLabel(AppLocalizations l, ReminderTime t, String clock) {
  final p = t.prayer;
  if (p == null) return clock;
  final name = prayerName(l, p);
  if (t.offset == 0) return l.reminderAfter(name);
  return t.offset > 0
      ? l.reminderMinAfter(t.offset, name)
      : l.reminderMinBefore(-t.offset, name);
}
