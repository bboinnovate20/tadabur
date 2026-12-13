import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadabr/app/app.dart';
import 'package:tadabr/data/user/user_providers.dart';
import 'package:tadabr/features/account/account_sheet.dart';
import 'package:tadabr/features/goals/notifications.dart';
import 'package:tadabr/features/hadith/dua_of_the_day.dart';
import 'package:tadabr/features/onboarding/onboarding_data.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';

/// Pumps the whole app on a 390 × 844 phone with in-memory preferences.
/// [answers] seeds saved onboarding answers (to start mid-flow or finished).
/// [prefs] seeds other saved values.
/// Set [settle] to false for screens with endless animations.
Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  OnboardingAnswers? answers,
  List<Override> overrides = const [],
  Map<String, Object> prefs = const {},
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    if (answers != null)
      OnboardingNotifier.storageKey: jsonEncode(answers.toJson()),
    ...prefs,
  });
  final saved = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(saved),
      // The phone's notifications: a stand-in unless the test brings one.
      if (!overrides.any((o) => o.origin == reminderNotificationsProvider))
        reminderNotificationsProvider.overrideWithValue(FakeNotifications()),
      // Sign-in reminders only where a test asks for them.
      if (!overrides.any((o) => o.origin == syncNudgesProvider))
        syncNudgesProvider.overrideWithValue(false),
      // The day's dua opens only where a test asks for it.
      if (!overrides.any((o) => o.origin == duaOfDayOpensProvider))
        duaOfDayOpensProvider.overrideWithValue(false),
      // An empty in-memory database, unless the test brings its own.
      if (!overrides.any((o) => o.origin == userDbProvider))
        userDbProvider.overrideWith((ref) {
          final db = UserDb(
            DatabaseConnection(
              NativeDatabase.memory(),
              closeStreamsSynchronously: true,
            ),
          );
          ref.onDispose(db.close);
          return db;
        }),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  // Asset loading is real I/O, which fake test time does not drive.
  await tester.runAsync(() => container.read(onboardingQuranProvider.future));
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const TadabrApp()),
  );
  if (settle) {
    await tester.pumpAndSettle();
    // Staggered entrances start after delays (timers), so let them run out.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return saved;
}

/// Notifications without a phone: [on] is whether they are allowed (null:
/// unknown); [request] allows them when [allow] is set.
class FakeNotifications extends ReminderNotifications {
  FakeNotifications({this.on, this.allow = true});
  bool? on;
  final bool allow;
  var requests = 0;
  List<PlannedReminder>? scheduled;

  @override
  Future<bool?> enabled() async => on;

  @override
  Future<bool> request() async {
    requests++;
    if (allow) on = true;
    return allow;
  }

  @override
  Future<void> openSettings() async {}

  @override
  Future<void> schedule(
    List<PlannedReminder> plan, {
    bool fullScreen = false,
  }) async => scheduled = plan;
}
