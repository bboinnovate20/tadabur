import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadabr/data/hadith/hadith_providers.dart';
import 'package:tadabr/data/quran/quran_providers.dart';
import 'package:tadabr/data/user/user_db.dart';
import 'package:tadabr/design_system/theme.dart';
import 'package:tadabr/features/home/home_state.dart';
import 'package:tadabr/features/lookback/lookback.dart';
import 'package:tadabr/features/lookback/lookback_screens.dart';
import 'package:tadabr/features/lookback/lookback_story.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';
import 'package:tadabr/l10n/generated/app_localizations.dart';

ReadingLogData _read(String day, int page, int seconds, {int hour = 6}) =>
    ReadingLogData(
      day: day,
      hour: hour,
      page: page,
      goal: '',
      seconds: seconds,
    );

GoalTick _hadith(String day, String book, int id) =>
    GoalTick(day: day, goal: 'read:$book:$id', count: 1);

/// (year, month, day) in the Hijri calendar.
abstract final class HijriDay {
  static (int, int, int) of(DateTime d) {
    final h = HijriCalendar.fromDate(d);
    return (h.hYear, h.hMonth, h.hDay);
  }
}

void main() {
  // 13 December 2026 is 4 Rajab 1448: the last month is Jumada al-Akhirah.
  final now = DateTime(2026, 12, 13, 9);

  test('periods: the month, Hijri year and year that ended last', () {
    final month = lastPeriod(LookbackKind.month, now);
    expect((month.year, month.month), (1448, 6));
    // The day after it ends is the first of this month; next is the first
    // of the one after.
    expect(
      HijriDay.of(DateTime(month.to.year, month.to.month, month.to.day + 1)),
      (1448, 7, 1),
    );
    expect(HijriDay.of(month.from), (1448, 6, 1));
    expect(HijriDay.of(month.next), (1448, 8, 1));

    final hijri = lastPeriod(LookbackKind.hijriYear, now);
    expect(HijriDay.of(hijri.from), (1447, 1, 1));
    expect(HijriDay.of(hijri.next), (1449, 1, 1));

    final year = lastPeriod(LookbackKind.year, now);
    expect(year.from, DateTime(2025));
    expect(year.next, DateTime(2027));
  });

  test('the first Hijri month looks back on the last of the year before', () {
    final muharram = DateTime(2026, 6, 20);
    expect(HijriDay.of(muharram).$2, 1);
    final p = lastPeriod(LookbackKind.month, muharram);
    expect((p.year, p.month), (1447, 12));
    expect(HijriDay.of(p.next), (1448, 2, 1));
  });

  final month = lastPeriod(LookbackKind.month, now);
  String day(int n) =>
      dayKey(DateTime(month.from.year, month.from.month, month.from.day + n));

  LookbackData data() => LookbackData(
    log: [
      for (var i = 0; i < 12; i++) _read(day(i), i + 1, 200),
      // After the month: not in it.
      _read(dayKey(now), 300, 9000),
    ],
    ticks: [
      for (var i = 0; i < 6; i++) _hadith(day(i), 'bukhari', 100 + i),
      for (var i = 0; i < 3; i++) _hadith(day(i), 'muslim', 900),
    ],
    activeDays: {for (var i = 0; i < 9; i++) day(i)},
    surahOfPage: [1, 2, 2, 2, 2, 3, 3, 3, 4, 4, 4, 4],
    savedSurahs: [(day(1), 18), (day(2), 18), (day(3), 2)],
    badges: {'khatm': day(4), 'niyyah': '2020-01-01'},
    prayerAt: (_, hour) => hour == 6 ? Prayer.fajr : Prayer.isha,
  );

  test('stories count only their own period', () {
    final s = {
      for (final x in buildLookback(month, data())) x.kind: x,
    };
    expect(s[LookbackStoryKind.minutes]!.value, 36);
    expect(s[LookbackStoryKind.pages]!.value, 12);
    expect(s[LookbackStoryKind.surahs]!.top.first, ('2', 13));
    expect(s[LookbackStoryKind.books]!.top, [('bukhari', 6), ('muslim', 3)]);
    expect(s[LookbackStoryKind.hadith]!.top.single, ('900', 3));
    expect(s[LookbackStoryKind.active]!.value, 9);
    expect(s[LookbackStoryKind.streak]!.value, 9);
    expect(buildLookback(month, data()).first.kind, LookbackStoryKind.title);
    expect(buildLookback(month, data()).last.kind, LookbackStoryKind.summary);
  });

  test('nothing recorded: no look-back', () {
    expect(buildLookback(month, const LookbackData()), isEmpty);
  });

  Future<void> pump(WidgetTester tester, LookbackData d, String at) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final router = GoRouter(
      initialLocation: at,
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: LookbackCard()),
          routes: [
            GoRoute(
              path: 'lookbacks',
              builder: (_, _) => const LookbacksScreen(),
              routes: [
                GoRoute(
                  path: ':kind',
                  builder: (_, s) => const LookbackPlayer(
                    kind: LookbackKind.month,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => now),
          lookbackDataProvider.overrideWithValue(d),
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
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('not ready: the card says when to check back', (tester) async {
    await pump(tester, const LookbackData(), '/');
    expect(find.textContaining('Check back on January'), findsOneWidget);
  });

  testWidgets('ready: tap through the stories, which play on their own', (
    tester,
  ) async {
    await pump(tester, data(), '/');
    expect(find.text('Jumada al-Akhirah 1448'), findsOneWidget);
    await tester.tap(find.byType(LookbackCard));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('LOOK-BACK'), findsOneWidget);
    await tester.tapAt(const Offset(300, 400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('minutes with the Quran'), findsOneWidget);
    await tester.tapAt(const Offset(40, 400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('LOOK-BACK'), findsOneWidget);
    // Seven seconds later the next one is on.
    await tester.pump(const Duration(seconds: 7));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('minutes with the Quran'), findsOneWidget);
  });

  // LOOKBACK_OUT=<dir> renders each story's share card.
  final out = Platform.environment['LOOKBACK_OUT'];
  testWidgets('renders the story cards', skip: out == null, (tester) async {
    await tester.runAsync(() async {
      for (final (family, file) in [
        ('Figtree', 'assets/fonts/Figtree-SemiBold.ttf'),
        ('DM Serif Display', 'assets/fonts/DMSerifDisplay-Regular.ttf'),
      ]) {
        if (!File(file).existsSync()) continue;
        final loader = FontLoader(family)
          ..addFont(
            Future.value(ByteData.sublistView(File(file).readAsBytesSync())),
          );
        await loader.load();
      }
    });
    final year = lastPeriod(LookbackKind.year, now);
    final stories = [
      for (final s in buildLookback(month, data())) (month, s),
      (
        year,
        LookbackStory(
          LookbackStoryKind.months,
          top: [for (var i = 1; i <= 12; i++) ('$i', i * 13 % 40)],
        ),
      ),
      (month, const LookbackStory(LookbackStoryKind.prayer, top: [('fajr', 1)])),
      (
        month,
        const LookbackStory(
          LookbackStoryKind.badges,
          top: [('khatm', 1), ('niyyah', 1)],
        ),
      ),
    ];
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (i, (p, s)) in stories.indexed) {
      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            quranDbProvider.overrideWithValue(null),
            hadithDbProvider.overrideWithValue(null),
            hadithBooksProvider.overrideWith((ref) async => const []),
          ],
          child: MaterialApp(
            theme: TadabrTheme.build(Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: RepaintBoundary(
              key: key,
              child: LookbackShareCard(period: p, story: s, name: 'Maryam'),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      await tester.runAsync(() async {
        final box =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await box.toImage(pixelRatio: 0.35);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$out/$i-${s.kind.name}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
    }
  });
}
