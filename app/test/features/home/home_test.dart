import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show ListView, Scrollable, Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show AppLifecycleState, BackButton, Offset, ValueKey;
import 'package:tadabr/app/theme_providers.dart';
import 'package:tadabr/components/tadabr_button.dart';
import 'package:tadabr/data/hadith/dua_text.dart';
import 'package:tadabr/data/hadith/hadith_pack_db.dart';
import 'package:tadabr/data/hadith/hadith_providers.dart';
import 'package:tadabr/data/packs/pack_providers.dart';
import 'package:tadabr/data/user/user_db.dart' show ReadingLogCompanion;
import 'package:tadabr/data/user/user_providers.dart';
import 'package:tadabr/features/account/account_sheet.dart'
    show syncNudgesProvider;
import 'package:tadabr/features/badges/badges.dart' show BadgesNotifier;
import 'package:tadabr/features/cards/cards.dart';
import 'package:tadabr/features/goals/goals.dart'
    show GoalPer, quranGoalKey, saveGoal;
import 'package:tadabr/features/goals/notifications.dart'
    show reminderNotificationsProvider;
import 'package:tadabr/features/goals/reminders.dart';
import 'package:tadabr/features/hadith/dua_of_the_day.dart'
    show duaOfDayOpensProvider;
import 'package:tadabr/features/home/home_state.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';

import '../../helpers/app_harness.dart';

/// Wednesday 18 November 2026, 10:00.
final _now = DateTime(2026, 11, 18, 10);

const _done = OnboardingAnswers(
  step: OnboardingStep.allSet,
  name: 'Aisha',
  goals: {Goal.readQuran, Goal.adhkar, Goal.memorise},
  completed: true,
);

DateTime _d(int day) => DateTime(2026, 11, day);

final _cardBadge = {
  BadgesNotifier.storageKey: jsonEncode({
    'earned': {'card': '2026-11-01'},
    'fresh': <String>[],
  }),
};

void main() {
  group('streak', () {
    test('one missed day keeps it; two in a row break it', () {
      expect(streakOf([_d(15), _d(17), _d(18)], _d(18)), (days: 3, total: 3));
      expect(streakOf([_d(14), _d(17), _d(18)], _d(18)), (days: 2, total: 3));
    });

    test('today does not count as missed until it is over', () {
      expect(streakOf([_d(16), _d(17)], _d(18)), (days: 2, total: 2));
      expect(streakOf([_d(16)], _d(18)), (days: 1, total: 1));
      expect(streakOf([_d(15)], _d(18)), (days: 0, total: 1));
    });

    test('no activity, no streak', () {
      expect(streakOf(const [], _d(18)), (days: 0, total: 0));
    });
  });

  testWidgets('home greets by name and lists routines from the goals', (
    tester,
  ) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: [clockProvider.overrideWithValue(() => _now)],
    );
    expect(find.text('Assalamu alaikum, Aisha'), findsOneWidget);
    expect(find.textContaining('Wednesday 18 November · '), findsOneWidget);
    expect(find.text('Read Quran'), findsOneWidget);
    // Morning adhkar are the person's own dua cards, not an onboarding row.
    expect(find.text('Morning adhkar'), findsNothing);
    expect(find.text('Memorise'), findsWidgets);
    expect(find.text('0 of 2 done'), findsOneWidget);
    expect(find.text('Streak'), findsOneWidget);
  });

  testWidgets(
    'reminders after prayers, notifications off: Home asks to turn them on',
    (tester) async {
      final phone = FakeNotifications(on: false);
      await pumpApp(
        tester,
        answers: _done.copyWith(
          remindersWanted: true,
          reminderMode: ReminderMode.afterPrayers,
          reminderPrayers: {Prayer.fajr, Prayer.maghrib},
        ),
        overrides: [
          clockProvider.overrideWithValue(() => _now),
          reminderNotificationsProvider.overrideWithValue(phone),
        ],
      );
      expect(find.text('Turn on notifications'), findsOneWidget);
      expect(find.text('Reminders after Fajr · Maghrib'), findsOneWidget);
      await tester.tap(find.text('Turn on'));
      await tester.pumpAndSettle();
      expect(phone.requests, 1);
      expect(find.text('Turn on notifications'), findsNothing);
      // Allowed: the reminders are scheduled (prayer times wait for a
      // location, so none yet).
      await tester.pump(const Duration(seconds: 1));
      expect(phone.scheduled, isEmpty);
    },
  );

  testWidgets('no reminders chosen: no notifications card', (tester) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: [
        clockProvider.overrideWithValue(() => _now),
        reminderNotificationsProvider.overrideWithValue(
          FakeNotifications(on: false),
        ),
      ],
    );
    expect(find.text('Turn on notifications'), findsNothing);
  });

  testWidgets('ticking a routine counts it and starts the streak', (
    tester,
  ) async {
    final prefs = await pumpApp(
      tester,
      answers: _done,
      overrides: [clockProvider.overrideWithValue(() => _now)],
    );
    // The circle on a tile ticks it without opening it.
    await tester.tap(find.byKey(const ValueKey('mark Memorise')));
    await tester.pumpAndSettle();
    // The first habit completed: the Wafāʾ badge, celebrated, then claimed.
    expect(find.text('Habit completed!'), findsOneWidget);
    expect(find.text('Wafāʾ'), findsOneWidget);
    await tester.tap(find.text('Back').last);
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 done'), findsOneWidget);
    expect(find.text('1-day streak'), findsOneWidget);
    expect(find.text('1 day in total'), findsOneWidget);
    expect(jsonDecode(prefs.getString(ActivityNotifier.storageKey)!), {
      '2026-11-18': ['memorise'],
    });
    // Later habits: just "Habit completed".
    await tester.tap(find.byKey(const ValueKey('mark Read Quran')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Habit completed'), findsOneWidget);
    expect(find.text('Habit completed!'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });

  testWidgets('the first task from onboarding counts on the first day', (
    tester,
  ) async {
    await pumpApp(
      tester,
      answers: const OnboardingAnswers(
        step: OnboardingStep.allSet,
        goals: {Goal.readQuran, Goal.adhkar},
        firstTaskDone: true,
        completed: true,
      ),
      overrides: [clockProvider.overrideWithValue(() => _now)],
    );
    expect(find.text('Assalamu alaikum'), findsOneWidget);
    expect(find.text('1 of 1 done'), findsOneWidget);
  });

  testWidgets('prayer card: set location, then the next prayer', (
    tester,
  ) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: [
        clockProvider.overrideWithValue(() => _now),
        locationReaderProvider.overrideWithValue(const _FakeReader()),
      ],
    );
    expect(find.text('Set location'), findsOneWidget);
    await tester.tap(find.text('Set location'));
    await tester.pumpAndSettle();
    expect(find.text('NEXT PRAYER'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^in \d')), findsOneWidget);
    for (final p in ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha']) {
      expect(find.textContaining(p), findsWidgets);
    }
    expect(find.text('Muslim World League'), findsOneWidget);
  });

  testWidgets('prayer card: the city beside Next prayer, looked up once', (
    tester,
  ) async {
    final lookup = _FakeCity();
    final saved = await pumpApp(
      tester,
      answers: _done,
      overrides: [
        clockProvider.overrideWithValue(() => _now),
        cityLookupProvider.overrideWithValue(lookup),
      ],
      prefs: {PrayerLocationNotifier.storageKey: '{"lat":51.5,"lng":-0.13}'},
    );
    await tester.pumpAndSettle();
    expect(find.text('NEXT PRAYER · LONDON'), findsOneWidget);
    expect(lookup.calls, 1);
    expect(saved.getString(PrayerCityNotifier.storageKey), contains('London'));
  });

  test('after Isha the next prayer is tomorrow\'s Fajr', () {
    const london = (lat: 51.5074, lng: -0.1278);
    final late = DateTime(2026, 11, 18, 23, 59);
    final day = PrayerDay.at(london, late);
    expect(day.next, Prayer.fajr);
    expect(day.nextAt.isAfter(late), isTrue);
    expect(day.nextAt.day, 19);
  });

  testWidgets('tabs switch, and home lays out at 2x text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final hadith = HadithPackDb(
      NativeDatabase(File('test/fixtures/packs/hadith-sunnah-v1.sqlite')),
    );
    addTearDown(hadith.close);
    await pumpApp(
      tester,
      answers: _done,
      overrides: [
        clockProvider.overrideWithValue(() => _now),
        packProvider.overrideWith2(_ReadyPack.new),
        hadithDbProvider.overrideWithValue(hadith),
      ],
      prefs: {PrayerLocationNotifier.storageKey: '{"lat":51.5,"lng":-0.13}'},
    );
    expect(find.text('NEXT PRAYER'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.bySemanticsLabel('Hadith'));
    await tester.pumpAndSettle();
    expect(find.text('Hadith'), findsWidgets);
    // The books from the hadith pack.
    // The books scroll under the fixed top: at 2x text this one is below it.
    expect(
      find.text('The Forty Hadith of al-Nawawi', skipOffstage: false),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'duas: an occasion chip lists its duas; a dua shows its translation',
    (tester) async {
      final hadith = HadithPackDb(
        NativeDatabase(File('test/fixtures/packs/hadith-sunnah-v1.sqlite')),
      );
      addTearDown(hadith.close);
      await pumpApp(
        tester,
        answers: _done,
        overrides: [
          clockProvider.overrideWithValue(() => _now),
          packProvider.overrideWith2(_ReadyPack.new),
          hadithDbProvider.overrideWithValue(hadith),
        ],
      );
      await tester.tap(find.bySemanticsLabel('Hadith'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Duas'));
      await tester.pumpAndSettle();
      // The occasions are chips in a row under the switch.
      await tester.tap(find.textContaining('When waking up'));
      await tester.pumpAndSettle();
      final first = (await hadith.dailyOfOccasion(1).get()).first;
      expect(
        find.textContaining('Praise is to Allah Who gives us life'),
        findsOneWidget,
      );
      await tester.tap(
        find.textContaining('Praise is to Allah Who gives us life'),
      );
      await tester.pumpAndSettle();
      expect(find.text(flowDua(first.translation)), findsOneWidget);
      expect(find.text(first.reference), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a routine opens its section; Done there ticks it on Home', (
    tester,
  ) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: [clockProvider.overrideWithValue(() => _now)],
    );
    expect(find.text('Done'), findsNothing);
    // Routine mode has its own bar (Done once the target is read): no floating one.
    await tester.tap(find.text('Read Quran'));
    await _settle(tester);
    expect(find.text('Done'), findsNothing);
    await tester.binding.handlePopRoute();
    await _settle(tester);
    await tester.tap(find.text('Memorise').last);
    await _settle(tester);
    await tester.tap(find.text('Done'));
    await _settle(tester);
    expect(find.text('Done'), findsNothing);
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.text('1 of 2 done'), findsOneWidget);
  });

  testWidgets('going back to Home without Done hides it and ticks nothing', (
    tester,
  ) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: [clockProvider.overrideWithValue(() => _now)],
    );
    await tester.tap(find.text('Memorise').last);
    await _settle(tester);
    expect(find.text('Done'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.text('Done'), findsNothing);
    expect(find.text('0 of 2 done'), findsOneWidget);
  });

  testWidgets('goals: the Quran goal can be set per week', (tester) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: [clockProvider.overrideWithValue(() => _now)],
    );
    expect(find.text('0 of 1 page'), findsOneWidget);
    // Goals live on Routine under Manage goals: the same ones Home shows.
    await tester.tap(find.bySemanticsLabel('Routine'));
    await _settle(tester);
    expect(find.text('Read Quran · Memorise'), findsOneWidget);
    await tester.tap(find.text('Manage goals'));
    await _settle(tester);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('1 page a day'), findsOneWidget);
    // Edit: removing asks first, and Cancel keeps it.
    await tester.tap(find.text('Edit'));
    await _settle(tester);
    await tester.tap(find.byTooltip('Remove').last);
    await _settle(tester);
    expect(find.text('Delete “Memorise” permanently?'), findsOneWidget);
    await tester.tap(find.text('Cancel').last);
    await _settle(tester);
    expect(find.byTooltip('Remove'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Remove').last);
    await _settle(tester);
    await tester.tap(find.text('Yes, delete permanently'));
    await _settle(tester);
    expect(find.byTooltip('Remove'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await _settle(tester);
    // Add a goal: a sheet of the goals that are off.
    await tester.tap(find.text('Add a goal'));
    await _settle(tester);
    expect(find.text('A hadith'), findsOneWidget);
    expect(find.text('Memorise'), findsOneWidget);
    await tester.tap(find.text('Sunnah routines'));
    await _settle(tester);
    expect(find.text('Sunnah routines'), findsOneWidget);
    await tester.tap(find.text('Read Quran'));
    await _settle(tester);
    expect(find.text('History'), findsOneWidget);
    await tester.tap(find.text('Edit'));
    await _settle(tester);
    // Day or week is a wheel beside the number: tap the week item.
    await tester.tap(find.text('page a week'));
    await _settle(tester);
    await tester.tap(find.text('Save'));
    await _settle(tester);
    expect(find.text('This week'), findsOneWidget);
    await tester.pageBack();
    await _settle(tester);
    expect(find.text('1 page a week'), findsOneWidget);
    await tester.pageBack();
    await _settle(tester);
    await tester.tap(find.bySemanticsLabel('Home'));
    await _settle(tester);
    expect(find.text('0 of 1 page this week'), findsOneWidget);
  });

  testWidgets('Profile opens Badges: Niyyah earned, the rest locked', (
    tester,
  ) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: [clockProvider.overrideWithValue(() => _now)],
    );
    await tester.tap(find.bySemanticsLabel('Profile'));
    await _settle(tester);
    await tester.tap(find.text('Badges'));
    await _settle(tester);
    expect(find.text('Achievements'), findsOneWidget);
    expect(find.text('1 of 5'), findsOneWidget);
    expect(find.text('0 of 4'), findsOneWidget);
    // Niyyah, earned, opens on the stage and can be shared.
    await tester.tap(find.text('Share'));
    await _settle(tester);
    expect(find.text('Show my name'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await _settle(tester);
    // Tapping a locked badge brings it to the stage with how it is earned.
    await tester.scrollUntilVisible(
      find.text('Khatm'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Khatm'));
    await _settle(tester);
    expect(
      find.text('Finish the whole Quran for the first time'),
      findsWidgets,
    );
    // Locked: nothing to share.
    expect(find.text('Share'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a goal moved to Athar keeps its record and shows there', (
    tester,
  ) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: [clockProvider.overrideWithValue(() => _now)],
    );
    await tester.tap(find.bySemanticsLabel('Routine'));
    await _settle(tester);
    await tester.tap(find.text('Manage goals'));
    await _settle(tester);
    await tester.tap(find.text('Edit'));
    await _settle(tester);
    await tester.tap(find.byTooltip('Add to Athar').last);
    await _settle(tester);
    expect(find.text('Add “Memorise” to Athar?'), findsOneWidget);
    await tester.tap(find.text('Add to Athar').last);
    await _settle(tester);
    // Kudos: its record, then Athar itself.
    expect(find.text('Added to Athar'), findsOneWidget);
    expect(find.text('Times done'), findsOneWidget);
    await tester.tap(find.text('Visit Athar'));
    await _settle(tester);
    expect(find.text('1 habit'), findsOneWidget);
    expect(find.text('Memorise'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('signed out: a weekly reminder on Home and a card on Profile', (
    tester,
  ) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: [
        clockProvider.overrideWithValue(() => _now),
        syncNudgesProvider.overrideWithValue(true),
      ],
    );
    expect(find.text('Saved on this phone only'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await _settle(tester);
    expect(find.text('Saved on this phone only'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Profile'));
    await _settle(tester);
    expect(find.text('Guest'), findsOneWidget);
    await tester.tap(find.text('Continue with an account'));
    await _settle(tester);
    // Sign-in itself comes later.
    await tester.tap(find.text('Continue with Google'));
    await _settle(tester);
    expect(find.text('Sign-in comes in an update.'), findsOneWidget);
  });

  testWidgets('one thing opens by itself each time: sign-in, then the dua', (
    tester,
  ) async {
    final db = HadithPackDb(
      NativeDatabase(File('test/fixtures/packs/hadith-sunnah-v1.sqlite')),
    );
    addTearDown(db.close);
    await pumpApp(
      tester,
      answers: _done,
      overrides: [
        clockProvider.overrideWithValue(() => _now),
        syncNudgesProvider.overrideWithValue(true),
        duaOfDayOpensProvider.overrideWithValue(true),
        hadithDbProvider.overrideWithValue(db),
        dailyDuaProvider.overrideWith(
          (ref, n) async => DailyDuaData(
            n: n,
            ord: 1,
            occasionId: 27,
            introEn: '',
            translit: '',
            translation: 'translation',
            reference: '',
            sourceId: '',
          ),
        ),
      ],
    );
    // The first time: only this one, with nothing under or over it.
    expect(find.text('Saved on this phone only'), findsOneWidget);
    expect(find.text('Keep your goals and bookmarks'), findsNothing);
    expect(find.text('Dua of the day'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await _settle(tester);
    await tester.pump(const Duration(seconds: 45));
    await _settle(tester);
    expect(find.text('Dua of the day'), findsNothing);
    // The app left and opened again: the dua, and only it.
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await _settle(tester);
    expect(find.text('Dua of the day'), findsOneWidget);
    expect(find.text('Saved on this phone only'), findsNothing);
  });

  testWidgets('the Quran goal read to the end: Khatm, then start again', (
    tester,
  ) async {
    final db = UserDb(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await tester.runAsync(() async {
      await saveGoal(
        db,
        kind: quranGoalKey,
        measure: 'pages',
        amount: 5,
        per: GoalPer.day,
        today: '2026-01-01',
      );
      await db.batch(
        (b) => b.insertAll(db.readingLog, [
          for (var page = 1; page <= 604; page++)
            ReadingLogCompanion.insert(
              day: '2026-11-1${page % 8 + 1}',
              hour: 9,
              page: page,
              seconds: 60,
              goal: const Value(quranGoalKey),
            ),
        ]),
      );
    });
    await pumpApp(
      tester,
      answers: _done,
      overrides: [
        clockProvider.overrideWithValue(() => _now),
        userDbProvider.overrideWithValue(db),
      ],
    );
    expect(find.text('Khatm'), findsWidgets);
    await tester.tap(find.text('Back').last);
    await _settle(tester);
    expect(find.text('Quran finished'), findsOneWidget);
    await tester.tap(find.text('Start again'));
    await _settle(tester);
    expect(find.text('Quran finished'), findsNothing);
    final goal = await tester.runAsync(
      () => (db.select(db.userGoals)).getSingle(),
    );
    expect(goal!.startDay, '2026-11-18');
    expect(goal.position, 1);
  });

  testWidgets('Profile opens Progress and Community', (tester) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: [clockProvider.overrideWithValue(() => _now)],
    );
    await tester.tap(find.bySemanticsLabel('Profile'));
    await _settle(tester);
    await tester.tap(find.text('Progress'));
    await _settle(tester);
    for (final title in ['Streak', 'Reading', 'Mushaf covered']) {
      await tester.scrollUntilVisible(find.text(title), 200);
      expect(find.text(title), findsOneWidget);
    }
    // The totals card's title and its switch.
    expect(find.text('All time'), findsNWidgets(2));
    // Totals: this Hijri month or all time.
    await tester.tap(find.text('This month'));
    await _settle(tester);
    expect(find.text('This month'), findsNWidgets(2));
    await tester.tap(find.text('Month'));
    await _settle(tester);
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await _settle(tester);
    await tester.scrollUntilVisible(find.text('Community'), 200);
    await tester.drag(find.text('Community'), const Offset(0, -200));
    await _settle(tester);
    await tester.tap(find.text('Community'));
    await _settle(tester);
    expect(find.byType(BackButton), findsOneWidget);
  });

  testWidgets('a long name keeps the greeting on one line', (tester) async {
    await pumpApp(
      tester,
      answers: const OnboardingAnswers(
        step: OnboardingStep.allSet,
        name: 'Abdurrahman Abdulmuttalib',
        goals: {Goal.readQuran},
        completed: true,
      ),
      overrides: [clockProvider.overrideWithValue(() => _now)],
    );
    final greeting = find.text('Assalamu alaikum, Abdurrahman Abdulmuttalib');
    expect(greeting, findsOneWidget);
    expect(tester.widget<Text>(greeting).maxLines, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home shows four routines; View all shows every one', (
    tester,
  ) async {
    final db = UserDb(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await tester.runAsync(() async {
      for (final name in ['Card A', 'Card B', 'Card C']) {
        final id = await saveCard(db, name: name, items: const [], now: _now);
        await addCardGoal(db, id, _now);
      }
    });
    await pumpApp(
      tester,
      answers: _done,
      overrides: [
        clockProvider.overrideWithValue(() => _now),
        userDbProvider.overrideWithValue(db),
      ],
      // Cards made before: their badge was earned then.
      prefs: _cardBadge,
    );
    // Read Quran, Memorise and three cards: five, four of them on Home.
    expect(find.text('0 of 5 done'), findsOneWidget);
    expect(find.text('Card B'), findsOneWidget);
    expect(find.text('Card C'), findsNothing);
    await tester.ensureVisible(find.text('View all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();
    expect(find.text('Card C'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the theme button picks Light, Tahajjud or Fajr Clay', (
    tester,
  ) async {
    final prefs = await pumpApp(
      tester,
      answers: _done,
      overrides: [clockProvider.overrideWithValue(() => _now)],
    );
    await tester.tap(find.byTooltip('Theme'));
    await tester.pumpAndSettle();
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Tahajjud'), findsOneWidget);
    await tester.tap(find.text('Fajr Clay'));
    await tester.pumpAndSettle();
    expect(prefs.getString(AppThemeNotifier.storageKey), 'fajrClay');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a card routine pins Open card beside the bin', (tester) async {
    final db = UserDb(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await tester.runAsync(() async {
      final id = await saveCard(
        db,
        name: 'My morning adhkar',
        items: const [],
        now: _now,
      );
      await addCardGoal(db, id, _now);
      await addReminder(db, '', (
        prayer: Prayer.fajr,
        offset: 0,
        minuteOfDay: null,
      ));
    });
    await pumpApp(
      tester,
      answers: _done,
      overrides: [
        clockProvider.overrideWithValue(() => _now),
        userDbProvider.overrideWithValue(db),
      ],
      // Cards made before: their badge was earned then.
      prefs: _cardBadge,
    );
    await tester.tap(find.bySemanticsLabel('Routine'));
    await _settle(tester);
    await tester.tap(find.text('My morning adhkar').hitTestable());
    await _settle(tester);
    expect(find.text('Routine reminder time'), findsOneWidget);
    expect(
      find.text('When you\'ll be notified about your routine'),
      findsOneWidget,
    );
    expect(find.text('Routine time'), findsOneWidget);
    expect(find.text('Custom time'), findsOneWidget);
    final time = find.text('After Fajr').hitTestable();
    expect(time, findsOneWidget);
    final routine = tester.getRect(find.text('Routine time'));
    expect(tester.getRect(time).top, greaterThan(routine.bottom));
    expect(
      tester
          .widget<TadabrButton>(find.widgetWithText(TadabrButton, 'Open card'))
          .kind,
      TadabrButtonKind.primary,
    );
    expect(find.text('Open card'), findsOneWidget);
    expect(find.text('Remove'), findsNothing);
    final open = tester.getRect(find.text('Open card'));
    final bin = tester.getRect(find.byTooltip('Remove'));
    expect(open.center.dy, closeTo(bin.center.dy, 8));
    expect(bin.left, greaterThan(open.right));
    expect(open.bottom, greaterThan(700));
    expect(tester.takeException(), isNull);
  });
}

/// Pumps for a second in steps (the Quran tab's loader never settles).
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

class _FakeReader extends LocationReader {
  const _FakeReader();
  @override
  Future<PrayerLocation?> read({bool ask = true}) async =>
      (lat: 51.5074, lng: -0.1278);
}

class _FakeCity extends CityLookup {
  var calls = 0;
  @override
  Future<String?> city(PrayerLocation p) async {
    calls++;
    return 'London';
  }
}

class _ReadyPack extends PackNotifier {
  _ReadyPack(super.id);
  @override
  PackState build() => PackReady(File('unused'));
}
