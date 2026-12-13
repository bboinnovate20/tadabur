import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadabr/features/onboarding/name_meaning/name_meanings.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';
import 'package:tadabr/features/onboarding/screens/preferences.dart'
    show dailyDuration;
import 'package:tadabr/l10n/generated/app_localizations.dart';

import '../../helpers/app_harness.dart';

OnboardingAnswers at(
  OnboardingStep step, {
  Set<Goal>? goals,
  bool firstTaskDone = false,
}) => OnboardingAnswers(
  step: step,
  name: 'Aisha',
  goals: goals ?? const {Goal.readQuran, Goal.adhkar, Goal.memorise},
  firstTaskDone: firstTaskDone,
);

/// A reviewed list holding only Aisha (test data, not a real entry).
final _aishaList = NameDirectory(
  ReviewedName.parse({
    'names': [
      {
        'spellings': ['Aisha'],
        'arabic': 'test-arabic',
        'meaning': 'test meaning',
        'bearers': [
          {'name': 'Test bearer', 'note': 'test note'},
        ],
        'sources': ['ref 1', 'ref 2'],
        'checked_by': 'test',
      },
    ],
  }),
);

void main() {
  final fixture = jsonDecode(
    File('assets/fixtures/onboarding_quran.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  testWidgets('welcome shows the 4:82 excerpt from the catalog fixture', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text(fixture['welcome']['excerpt'] as String), findsOneWidget);
    expect(find.text('An-Nisa 4:82'), findsOneWidget);
  });

  testWidgets('name: continue needs a name, then saves it', (tester) async {
    final prefs = await pumpApp(
      tester,
      answers: const OnboardingAnswers(step: OnboardingStep.name),
    );
    final button = find.widgetWithText(InkWell, 'Continue');
    expect(tester.widget<InkWell>(button).onTap, isNull);
    await tester.enterText(find.byType(TextField), '  Aisha ');
    await tester.pump();
    await tester.tap(button);
    await tester.pumpAndSettle();
    final saved = jsonDecode(
      prefs.getString(OnboardingNotifier.storageKey)!,
    ) as Map<String, dynamic>;
    expect(saved['name'], 'Aisha');
    // Not on the (empty) reviewed list, so the meaning screen is skipped.
    expect(saved['step'], 'level');
  });

  testWidgets('a name on the reviewed list goes to its meaning', (
    tester,
  ) async {
    final prefs = await pumpApp(
      tester,
      answers: const OnboardingAnswers(step: OnboardingStep.name),
      overrides: [nameDirectoryProvider.overrideWithValue(_aishaList)],
    );
    await tester.enterText(find.byType(TextField), 'Aishat');
    await tester.pump();
    await tester.tap(find.widgetWithText(InkWell, 'Continue'));
    await tester.pumpAndSettle();
    // The guide walks in, then the meaning is told (delayed effects).
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('test meaning'), findsOneWidget);
    final saved = jsonDecode(
      prefs.getString(OnboardingNotifier.storageKey)!,
    ) as Map<String, dynamic>;
    expect(saved['step'], 'nameMeaning');
  });

  testWidgets('name meaning shows the reviewed entry', (tester) async {
    await pumpApp(
      tester,
      answers: at(OnboardingStep.nameMeaning),
      overrides: [nameDirectoryProvider.overrideWithValue(_aishaList)],
    );
    expect(find.text('test-arabic'), findsOneWidget);
    expect(find.text('test meaning'), findsOneWidget);
    expect(find.text('Test bearer'), findsOneWidget);
    expect(find.text('Checked against 2 sources'), findsOneWidget);
  });

  testWidgets('resuming on the meaning screen for an unknown name moves on', (
    tester,
  ) async {
    await pumpApp(tester, answers: at(OnboardingStep.nameMeaning));
    expect(
      find.text('Where are you with the Quran right now?'),
      findsOneWidget,
    );
  });

  testWidgets('goals: count follows the selection; none disables continue', (
    tester,
  ) async {
    await pumpApp(
      tester,
      answers: at(OnboardingStep.goals, goals: {Goal.readQuran}),
    );
    expect(find.text('1 goal chosen'), findsOneWidget);
    await tester.tap(find.text('A hadith a day'));
    await tester.pump();
    expect(find.text('2 goals chosen'), findsOneWidget);
    expect(find.text('Continue with 2 goals'), findsOneWidget);
    await tester.tap(find.text('A hadith a day'));
    await tester.tap(find.text('Read Quran every day'));
    await tester.pump();
    expect(find.text('Pick at least one'), findsOneWidget);
  });

  testWidgets('daily Quran: pages, khatm or time; the button follows', (
    tester,
  ) async {
    final prefs = await pumpApp(tester, answers: at(OnboardingStep.dailyTime));
    expect(find.text("I'll do 1 page a day"), findsOneWidget);
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(find.text("I'll do 2 pages a day"), findsOneWidget);

    await tester.tap(find.text('Khatm'));
    await tester.pumpAndSettle();
    expect(find.text("I'll do a khatm in 30 days"), findsOneWidget);
    expect(find.text('21 pages a day'), findsOneWidget);
    await tester.tap(find.text('60'));
    await tester.pumpAndSettle();
    expect(find.text('11 pages a day'), findsOneWidget);

    await tester.tap(find.text('Time'));
    await tester.pumpAndSettle();
    expect(find.text("I'll do 15 minutes a day"), findsOneWidget);

    // Back on Pages, the earlier choice is kept.
    await tester.tap(find.text('Pages'));
    await tester.pumpAndSettle();
    expect(find.text("I'll do 2 pages a day"), findsOneWidget);

    await tester.tap(find.text('Khatm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text("I'll do a khatm in 60 days"));
    await tester.pumpAndSettle();
    final saved = OnboardingAnswers.fromJson(
      jsonDecode(prefs.getString(OnboardingNotifier.storageKey)!)
          as Map<String, Object?>,
    );
    expect(saved.quranGoal, QuranGoalKind.khatm);
    expect(saved.khatmDays, 60);
  });

  test('the first task is no longer a step: it resumes at reminders', () async {
    SharedPreferences.setMockInitialValues({
      OnboardingNotifier.storageKey: jsonEncode(
        at(OnboardingStep.firstTask).toJson(),
      ),
    });
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c.dispose);
    expect(c.read(onboardingProvider).step, OnboardingStep.reminders);
  });

  test('join the community is hidden: reminders leads to intention', () async {
    SharedPreferences.setMockInitialValues({
      OnboardingNotifier.storageKey: jsonEncode(
        at(OnboardingStep.together).toJson(),
      ),
    });
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c.dispose);
    expect(c.read(onboardingProvider).step, OnboardingStep.intention);
    final n = c.read(onboardingProvider.notifier);
    n.back();
    expect(c.read(onboardingProvider).step, OnboardingStep.reminders);
    n.next();
    expect(c.read(onboardingProvider).step, OnboardingStep.intention);
  });

  testWidgets('back steps back; system back too', (tester) async {
    await pumpApp(tester, answers: at(OnboardingStep.goals));
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(
      find.text('Where are you with the Quran right now?'),
      findsOneWidget,
    );
    // The name isn't on the reviewed list, so back skips its meaning screen.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text("What's your name?"), findsOneWidget);
  });

  testWidgets('holding the button sets the intention and shows All set', (
    tester,
  ) async {
    await pumpApp(tester, answers: at(OnboardingStep.intention));
    final hold = find.text("I'm committed, insha'Allah");
    expect(hold, findsOneWidget);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('holdToCommit'))),
    );
    // Letting go early drains the water.
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Your intention is set'), findsNothing);
    final again = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('holdToCommit'))),
    );
    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Your intention is set'), findsOneWidget);
    await again.up();
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    expect(find.text("You're all set, Aisha"), findsOneWidget);
    expect(find.text('Niyyah badge earned'), findsOneWidget);
  });

  testWidgets('all set lists one plan row per goal and finishes onboarding', (
    tester,
  ) async {
    await pumpApp(tester, answers: at(OnboardingStep.allSet));
    expect(find.text('Read Quran'), findsOneWidget);
    expect(find.text('Morning adhkar'), findsOneWidget);
    expect(find.text('Memorise'), findsOneWidget);
    expect(find.text('A hadith'), findsNothing);
    await tester.tap(find.text('Start my day'));
    await tester.pumpAndSettle();
    expect(find.text('Assalamu alaikum, Aisha'), findsOneWidget);
  });

  for (final step in OnboardingStep.values) {
    testWidgets('${step.name} lays out without overflow at 2x text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, answers: at(step));
      expect(tester.takeException(), isNull);
    });
  }

  test('answers survive a JSON round trip', () {
    const a = OnboardingAnswers(
      step: OnboardingStep.reminders,
      name: 'Yusuf',
      level: QuranLevel.memorising,
      goals: {Goal.hadith, Goal.sunnah},
      quranGoal: QuranGoalKind.khatm,
      pagesPerDay: 3,
      khatmDays: 90,
      minutes: 30,
      reminderMode: ReminderMode.customTimes,
      reminderPrayers: {Prayer.fajr, Prayer.isha},
      customTimes: [6 * 60 + 30, 21 * 60],
      circleIntent: CircleIntent.join,
      joinCode: 'TDB123',
    );
    final b = OnboardingAnswers.fromJson(
      jsonDecode(jsonEncode(a.toJson())) as Map<String, Object?>,
    );
    expect(b.toJson(), a.toJson());
  });

  test('unknown saved values fall back to defaults', () {
    final b = OnboardingAnswers.fromJson({
      'step': 'gone',
      'goals': ['nope', 'adhkar'],
      'minutes': 15,
    });
    expect(b.step, OnboardingStep.welcome);
    expect(b.goals, {Goal.adhkar});
    // Saved before goal kinds existed: it was a minutes goal.
    expect(b.quranGoal, QuranGoalKind.minutes);
  });

  test('khatm pace is the whole mushaf over the days', () {
    expect(
      [for (final d in khatmDayOptions) khatmPagesPerDay(d)],
      [21, 11, 7, 6, 4, 2],
    );
  });

  test('daily time reads naturally up to two hours', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(
      [for (final m in dailyMinuteOptions) dailyDuration(l, m)],
      [
        '5 minutes',
        '10 minutes',
        '15 minutes',
        '20 minutes',
        '30 minutes',
        '45 minutes',
        '1 hour',
        '1½ hours',
        '2 hours',
      ],
    );
  });

  testWidgets('reminders: after each prayer, or custom times', (tester) async {
    final prefs = await pumpApp(tester, answers: at(OnboardingStep.reminders));
    // No prayer is selected at first, so "Allow notifications" waits.
    expect(find.text("Select when you'd like a reminder."), findsOneWidget);
    for (final p in ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha']) {
      expect(find.text(p), findsOneWidget);
    }
    final allow = find.widgetWithText(InkWell, 'Allow notifications');
    expect(tester.widget<InkWell>(allow).onTap, isNull);
    await tester.tap(find.text('Fajr'));
    await tester.pumpAndSettle();
    expect(tester.widget<InkWell>(allow).onTap, isNotNull);
    await tester.tap(find.text('Fajr'));
    await tester.pumpAndSettle();
    // Custom times: starts with 8:00 PM and an "Add a time" button.
    await tester.tap(find.text('At times I choose'));
    await tester.pumpAndSettle();
    expect(find.text('8:00 PM'), findsOneWidget);
    expect(find.text('Add a time'), findsOneWidget);
    expect(tester.widget<InkWell>(allow).onTap, isNotNull);
    final saved = jsonDecode(
      prefs.getString(OnboardingNotifier.storageKey)!,
    ) as Map<String, dynamic>;
    expect(saved['reminderMode'], 'customTimes');
    expect(saved['reminderPrayers'], isEmpty);
  });
}
