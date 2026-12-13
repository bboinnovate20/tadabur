import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadabr/data/user/user_providers.dart';
import 'package:tadabr/features/cards/cards.dart';
import 'package:tadabr/features/goals/goals.dart';
import 'package:tadabr/features/goals/reminders.dart';
import 'package:tadabr/features/home/home_state.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';
import 'package:tadabr/l10n/generated/app_localizations_en.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 12, 3, 9);

  Future<(ProviderContainer, UserDb)> make(OnboardingAnswers a) async {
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
    c
      ..listen(goalsProvider, (_, _) {})
      ..listen(remindersProvider, (_, _) {})
      ..listen(cardDaysProvider, (_, _) {})
      ..listen(goalProgressProvider, (_, _) {});
    await c.read(goalsProvider.future);
    await c.read(remindersProvider.future);
    return (c, db);
  }

  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  CardItemDraft own(String body, {int repeat = 1}) => (
    kind: 'own',
    ref: '',
    ayahFrom: null,
    ayahTo: null,
    title: '',
    body: body,
    repeat: repeat,
  );

  test('a card keeps its items in order; adding appends', () async {
    final (_, db) = await make(const OnboardingAnswers(completed: true));
    final id = await saveCard(
      db,
      name: 'Morning dua',
      items: [own('first'), own('second', repeat: 3)],
    );
    await addToCards(
      db,
      [id],
      (
        kind: 'quran',
        ref: '',
        ayahFrom: 262,
        ayahTo: 262,
        title: '',
        body: '',
        repeat: 1,
      ),
    );
    final items = await (db.select(
      db.duaCardItems,
    )..where((i) => i.card.equals(id))).get();
    items.sort((a, b) => a.position - b.position);
    expect([for (final i in items) i.body], ['first', 'second', '']);
    expect(items[1].repeat, 3);
    expect(items[2].ayahFrom, 262);
  });

  test('a card goal is done when the card is finished, and counts for '
      'the streak', () async {
    final (c, db) = await make(const OnboardingAnswers(completed: true));
    final id = await saveCard(db, name: 'Morning dua', items: [own('a')]);
    await addCardGoal(db, id, now);
    await settle();
    final key = cardGoalKey(id);
    expect(c.read(goalProgressProvider)[key], (done: 0, target: 1));

    await setCardDone(db, id, now, true);
    await settle();
    expect(c.read(goalProgressProvider)[key], (done: 1, target: 1));
    expect(c.read(cardDaysProvider).value, {'2026-12-03'});

    await setCardDone(db, id, now, false);
    await settle();
    expect(c.read(goalProgressProvider)[key], (done: 0, target: 1));
  });

  test('deleting a card removes its goal and its reminders', () async {
    final (c, db) = await make(const OnboardingAnswers(completed: true));
    final id = await saveCard(db, name: 'Evening', items: [own('a')]);
    await addCardGoal(db, id, now);
    await addReminder(db, cardGoalKey(id), (
      prayer: Prayer.maghrib,
      offset: 0,
      minuteOfDay: null,
    ));
    await deleteCard(db, id);
    await settle();
    expect(c.read(goalsProvider).value, isNot(contains(cardGoalKey(id))));
    expect(c.read(remindersProvider).value?[cardGoalKey(id)], isNull);
  });

  test('onboarding reminders become the general times', () async {
    final (c, _) = await make(
      const OnboardingAnswers(
        completed: true,
        remindersWanted: true,
        reminderPrayers: {Prayer.maghrib, Prayer.fajr},
      ),
    );
    await settle();
    final general = c.read(remindersProvider).value?[''] ?? const [];
    expect([for (final r in general) r.prayer], ['fajr', 'maghrib']);
  });

  test('reminders in words', () {
    final l = AppLocalizationsEn();
    expect(
      reminderLabel(l, (prayer: Prayer.fajr, offset: 0, minuteOfDay: null), ''),
      'After Fajr',
    );
    expect(
      reminderLabel(l, (
        prayer: Prayer.maghrib,
        offset: 20,
        minuteOfDay: null,
      ), ''),
      '20 min after Maghrib',
    );
    expect(
      reminderLabel(l, (
        prayer: Prayer.isha,
        offset: -15,
        minuteOfDay: null,
      ), ''),
      '15 min before Isha',
    );
    expect(
      reminderLabel(l, (
        prayer: null,
        offset: 0,
        minuteOfDay: 17 * 60,
      ), '5:00 PM'),
      '5:00 PM',
    );
  });
}
