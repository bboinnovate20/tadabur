import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tadabr/data/hadith/hadith_providers.dart';
import 'package:tadabr/data/quran/quran_providers.dart';
import 'package:tadabr/data/user/user_providers.dart';
import 'package:tadabr/design_system/theme.dart';
import 'package:tadabr/features/goals/goal_session.dart';
import 'package:tadabr/features/goals/goals.dart';
import 'package:tadabr/l10n/generated/app_localizations.dart';

void main() {
  const goal = UserGoal(
    kind: 'quran',
    measure: 'pages',
    amount: 2,
    per: 'day',
    position: 10,
    startDay: '2026-12-01',
    weekdays: 127,
  );

  Future<void> pump(
    WidgetTester tester, {
    required int done,
    required int missed,
    ({int missed, int pages})? catchUp,
    VoidCallback? onReadMissed,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/reader',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('home')),
          routes: [
            GoRoute(
              path: 'reader',
              builder: (_, _) => Scaffold(
                bottomNavigationBar: GoalSessionBar(
                  catchUp: catchUp,
                  onReadMissed: onReadMissed,
                ),
              ),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          goalsProvider.overrideWith((ref) => Stream.value({'quran': goal})),
          goalProgressProvider.overrideWithValue({
            'quran': (done: done, target: 2),
          }),
          quranMissedProvider.overrideWith((ref) => Stream.value(missed)),
          quranDbProvider.overrideWithValue(null),
          hadithDbProvider.overrideWithValue(null),
        ],
        child: MaterialApp.router(
          theme: TadabrTheme.build(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  FilledButton doneButton(WidgetTester tester) =>
      tester.widget(find.widgetWithText(FilledButton, 'Done'));

  testWidgets('Done on the day offers the missed pages: read now', (
    tester,
  ) async {
    var now = 0;
    await pump(tester, done: 2, missed: 4, onReadMissed: () => now++);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Barakallahu fihi'));
    await tester.pumpAndSettle();
    expect(find.text('4 pages from earlier days'), findsOneWidget);
    await tester.tap(find.text('Read now'));
    await tester.pumpAndSettle();
    expect(now, 1);
    expect(find.text('home'), findsNothing);
  });

  testWidgets('or later: back to Home', (tester) async {
    await pump(tester, done: 2, missed: 4, onReadMissed: () {});
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Barakallahu fihi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('nothing missed: no question', (tester) async {
    await pump(tester, done: 2, missed: 0, onReadMissed: () {});
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Barakallahu fihi'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('missed pages: their own bar; Done waits for all', (
    tester,
  ) async {
    await pump(tester, done: 3, missed: 3, catchUp: (missed: 4, pages: 4));
    expect(find.text('Missed: 1 of 4 pages'), findsOneWidget);
    expect(doneButton(tester).onPressed, isNull);
    await tester.tap(find.text('Continue later'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('all missed pages read: Done', (tester) async {
    await pump(tester, done: 6, missed: 0, catchUp: (missed: 4, pages: 4));
    expect(find.text('Missed: 4 of 4 pages'), findsOneWidget);
    expect(find.text('Continue later'), findsNothing);
    expect(doneButton(tester).onPressed, isNotNull);
  });
}
