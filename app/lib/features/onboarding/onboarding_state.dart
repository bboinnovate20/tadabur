import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'name_meaning/name_meanings.dart';

/// App-wide preferences. Overridden in `main` with the loaded instance, and in tests.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) =>
      throw UnimplementedError('sharedPreferencesProvider must be overridden'),
);

/// Screen 03: where the person is with the Quran.
enum QuranLevel {
  justStarting,
  learningToRead,
  readSometimes,
  readEveryDay,
  memorising,
  revisingHifz,
}

/// Screen 04: what they want to grow in. Each becomes a small daily goal.
/// Reflection (tadabbur) is not a goal: it is a feature inside the Quran reader.
enum Goal { readQuran, adhkar, hadith, memorise, sunnah }

/// The five daily prayers (screen 07 reminders).
enum Prayer { fajr, dhuhr, asr, maghrib, isha }

/// Screen 07: remind after prayers, or at times the person chooses.
enum ReminderMode { afterPrayers, customTimes }

/// Screen 08: what they want to do about circles. No backend yet, so it is only recorded.
enum CircleIntent { undecided, start, join, later }

/// The steps of onboarding, in order.
enum OnboardingStep {
  welcome,
  name,
  nameMeaning,
  level,
  goals,
  dailyTime,
  firstTask,
  reminders,
  together,
  intention,
  allSet,
}

/// Screen 05: how the daily Quran goal is measured.
/// [pages] a set number of pages a day; [khatm] the whole mushaf in a set
/// number of days; [minutes] a set reading time a day.
enum QuranGoalKind { pages, khatm, minutes }

/// Pages-a-day choices on screen 05.
const dailyPageOptions = [1, 2, 3, 4, 5, 10, 20];

/// Days to finish the whole mushaf, on screen 05.
const khatmDayOptions = [30, 60, 90, 120, 180, 365];

/// Minutes-per-day choices on screen 05 (up to two hours).
const dailyMinuteOptions = [5, 10, 15, 20, 30, 45, 60, 90, 120];

/// Pages in the mushaf (Madinah print).
const mushafPages = 604;

/// Pages a day that finish the mushaf in [days] days.
int khatmPagesPerDay(int days) => (mushafPages / days).ceil();

class OnboardingAnswers {
  const OnboardingAnswers({
    this.step = OnboardingStep.welcome,
    this.name = '',
    this.level = QuranLevel.readSometimes,
    this.goals = const {Goal.readQuran, Goal.adhkar, Goal.memorise},
    this.quranGoal = QuranGoalKind.pages,
    this.pagesPerDay = 1,
    this.pagesWeekly = false,
    this.khatmDays = 30,
    this.minutes = 15,
    this.firstTaskDone = false,
    this.reminderMode = ReminderMode.afterPrayers,
    this.reminderPrayers = const {},
    this.customTimes = const [20 * 60],
    this.nudgeLater = true,
    this.remindersWanted = false,
    this.circleIntent = CircleIntent.undecided,
    this.joinCode = '',
    this.intentionSet = false,
    this.completed = false,
  });

  final OnboardingStep step;
  final String name;
  final QuranLevel level;
  final Set<Goal> goals;

  /// The daily Quran goal: its kind, and the amount for each kind (kept, so
  /// switching kinds on screen 05 doesn't lose a choice).
  final QuranGoalKind quranGoal;
  final int pagesPerDay, khatmDays, minutes;

  /// The pages goal counts [pagesPerDay] a week instead of a day.
  final bool pagesWeekly;

  /// Today's target in the goal's own unit: pages, or minutes.
  int get quranTarget => switch (quranGoal) {
    QuranGoalKind.pages => pagesPerDay,
    QuranGoalKind.khatm => khatmPagesPerDay(khatmDays),
    QuranGoalKind.minutes => minutes,
  };
  final bool firstTaskDone;
  final ReminderMode reminderMode;

  /// Which prayers to remind after (in [ReminderMode.afterPrayers]).
  final Set<Prayer> reminderPrayers;

  /// Times of day, in minutes after midnight (in [ReminderMode.customTimes]).
  final List<int> customTimes;
  final bool nudgeLater;

  /// They tapped "Allow notifications" (the phone was asked then).
  final bool remindersWanted;

  /// At least one prayer or time is chosen for the current mode.
  bool get hasReminders => switch (reminderMode) {
    ReminderMode.afterPrayers => reminderPrayers.isNotEmpty,
    ReminderMode.customTimes => customTimes.isNotEmpty,
  };
  final CircleIntent circleIntent;
  final String joinCode;
  final bool intentionSet;
  final bool completed;

  OnboardingAnswers copyWith({
    OnboardingStep? step,
    String? name,
    QuranLevel? level,
    Set<Goal>? goals,
    QuranGoalKind? quranGoal,
    int? pagesPerDay,
    bool? pagesWeekly,
    int? khatmDays,
    int? minutes,

    bool? firstTaskDone,
    ReminderMode? reminderMode,
    Set<Prayer>? reminderPrayers,
    List<int>? customTimes,
    bool? nudgeLater,
    bool? remindersWanted,
    CircleIntent? circleIntent,
    String? joinCode,
    bool? intentionSet,
    bool? completed,
  }) => OnboardingAnswers(
    step: step ?? this.step,
    name: name ?? this.name,
    level: level ?? this.level,
    goals: goals ?? this.goals,
    quranGoal: quranGoal ?? this.quranGoal,
    pagesPerDay: pagesPerDay ?? this.pagesPerDay,
    pagesWeekly: pagesWeekly ?? this.pagesWeekly,
    khatmDays: khatmDays ?? this.khatmDays,
    minutes: minutes ?? this.minutes,

    firstTaskDone: firstTaskDone ?? this.firstTaskDone,
    reminderMode: reminderMode ?? this.reminderMode,
    reminderPrayers: reminderPrayers ?? this.reminderPrayers,
    customTimes: customTimes ?? this.customTimes,
    nudgeLater: nudgeLater ?? this.nudgeLater,
    remindersWanted: remindersWanted ?? this.remindersWanted,
    circleIntent: circleIntent ?? this.circleIntent,
    joinCode: joinCode ?? this.joinCode,
    intentionSet: intentionSet ?? this.intentionSet,
    completed: completed ?? this.completed,
  );

  Map<String, Object> toJson() => {
    'step': step.name,
    'name': name,
    'level': level.name,
    'goals': [
      for (final g in Goal.values)
        if (goals.contains(g)) g.name,
    ],
    'quranGoal': quranGoal.name,
    'pagesPerDay': pagesPerDay,
    'pagesWeekly': pagesWeekly,
    'khatmDays': khatmDays,
    'minutes': minutes,
    'firstTaskDone': firstTaskDone,
    'reminderMode': reminderMode.name,
    'reminderPrayers': [
      for (final p in Prayer.values)
        if (reminderPrayers.contains(p)) p.name,
    ],
    'customTimes': customTimes,
    'nudgeLater': nudgeLater,
    'remindersWanted': remindersWanted,
    'circleIntent': circleIntent.name,
    'joinCode': joinCode,
    'intentionSet': intentionSet,
    'completed': completed,
  };

  factory OnboardingAnswers.fromJson(Map<String, Object?> j) {
    const d = OnboardingAnswers();
    T pick<T extends Enum>(List<T> values, Object? name, T fallback) =>
        values.where((v) => v.name == name).firstOrNull ?? fallback;
    final goals = j['goals'];
    return OnboardingAnswers(
      step: pick(OnboardingStep.values, j['step'], d.step),
      name: j['name'] as String? ?? d.name,
      level: pick(QuranLevel.values, j['level'], d.level),
      goals: goals is List
          ? {for (final g in goals) ...Goal.values.where((v) => v.name == g)}
          : d.goals,
      // Saved before goal kinds existed: the goal was minutes a day.
      quranGoal: j.containsKey('quranGoal')
          ? pick(QuranGoalKind.values, j['quranGoal'], d.quranGoal)
          : j.containsKey('minutes')
          ? QuranGoalKind.minutes
          : d.quranGoal,
      pagesPerDay: j['pagesPerDay'] as int? ?? d.pagesPerDay,
      pagesWeekly: j['pagesWeekly'] as bool? ?? d.pagesWeekly,
      khatmDays: j['khatmDays'] as int? ?? d.khatmDays,
      minutes: j['minutes'] as int? ?? d.minutes,
      firstTaskDone: j['firstTaskDone'] as bool? ?? d.firstTaskDone,
      reminderMode: pick(
        ReminderMode.values,
        j['reminderMode'],
        d.reminderMode,
      ),
      reminderPrayers: switch (j['reminderPrayers']) {
        final List<Object?> list => {
          for (final p in list) ...Prayer.values.where((v) => v.name == p),
        },
        _ => d.reminderPrayers,
      },
      customTimes: switch (j['customTimes']) {
        final List<Object?> list => [
          for (final t in list)
            if (t is int && t >= 0 && t < 24 * 60) t,
        ],
        _ => d.customTimes,
      },
      nudgeLater: j['nudgeLater'] as bool? ?? d.nudgeLater,
      remindersWanted: j['remindersWanted'] as bool? ?? d.remindersWanted,
      circleIntent: pick(
        CircleIntent.values,
        j['circleIntent'],
        d.circleIntent,
      ),
      joinCode: j['joinCode'] as String? ?? d.joinCode,
      intentionSet: j['intentionSet'] as bool? ?? d.intentionSet,
      completed: j['completed'] as bool? ?? d.completed,
    );
  }
}

/// Onboarding answers, saved after every change so a restart resumes where the person left off.
final onboardingProvider =
    NotifierProvider<OnboardingNotifier, OnboardingAnswers>(
      OnboardingNotifier.new,
    );

class OnboardingNotifier extends Notifier<OnboardingAnswers> {
  static const storageKey = 'onboarding.answers.v1';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  OnboardingAnswers build() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return const OnboardingAnswers();
    try {
      final a = OnboardingAnswers.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
      // Resumed on a step that is no longer shown: the meaning screen for a
      // name that isn't on the reviewed list, or the first task (removed
      // 7 Dec 2026; the first reading now starts from Home), or "join the
      // community" (hidden 7 Dec 2026 for now).
      if (a.step == OnboardingStep.firstTask) {
        return a.copyWith(step: OnboardingStep.reminders);
      }
      if (a.step == OnboardingStep.together) {
        return a.copyWith(step: OnboardingStep.intention);
      }
      return _shown(a.step, a.name)
          ? a
          : a.copyWith(step: OnboardingStep.level);
    } on FormatException {
      return const OnboardingAnswers();
    }
  }

  /// The name-meaning screen only appears for names on the reviewed list;
  /// it is a complement to the app, not core. The first task is no longer
  /// part of onboarding: the first reading starts from Home, in goal mode.
  /// "Join the community" is hidden for now (7 Dec 2026).
  bool _shown(OnboardingStep step, String name) =>
      step != OnboardingStep.firstTask &&
      step != OnboardingStep.together &&
      (step != OnboardingStep.nameMeaning ||
          ref.read(nameDirectoryProvider).lookUp(name) != null);

  void update(OnboardingAnswers Function(OnboardingAnswers a) change) {
    state = change(state);
    _prefs.setString(storageKey, jsonEncode(state.toJson()));
  }

  void goTo(OnboardingStep step) => update((a) => a.copyWith(step: step));

  void next() {
    var i = state.step.index + 1;
    while (i < OnboardingStep.values.length &&
        !_shown(OnboardingStep.values[i], state.name)) {
      i++;
    }
    if (i < OnboardingStep.values.length) goTo(OnboardingStep.values[i]);
  }

  /// Back from a step. Returns false on the first step (let the system handle it).
  bool back() {
    var i = state.step.index - 1;
    while (i > 0 && !_shown(OnboardingStep.values[i], state.name)) {
      i--;
    }
    if (i < 0) return false;
    goTo(OnboardingStep.values[i]);
    return true;
  }

  void toggleGoal(Goal g) => update((a) {
    final goals = {...a.goals};
    goals.contains(g) ? goals.remove(g) : goals.add(g);
    return a.copyWith(goals: goals);
  });

  void finish() => update((a) => a.copyWith(completed: true));
}
