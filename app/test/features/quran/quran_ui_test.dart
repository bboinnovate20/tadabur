import 'dart:async';
import 'dart:io';

import 'package:dk_mushaf/dk_mushaf.dart';
import 'package:drift/drift.dart'
    show BooleanExpressionOperators, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tadabr/app/app.dart';
import 'package:tadabr/app/router.dart';
import 'package:tadabr/data/hadith/hadith_pack_db.dart';
import 'package:tadabr/data/hadith/hadith_providers.dart';
import 'package:tadabr/data/packs/pack_providers.dart';
import 'package:tadabr/data/quran/quran_pack_db.dart';
import 'package:tadabr/data/quran/quran_providers.dart';
import 'package:tadabr/data/tafsir/tafsir_pack_db.dart';
import 'package:tadabr/data/tafsir/tafsir_providers.dart';
import 'package:tadabr/data/user/user_db.dart';
import 'package:tadabr/data/user/user_providers.dart';
import 'package:tadabr/features/audio/player_screen.dart';
import 'package:tadabr/features/audio/quran_player.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';
import 'package:tadabr/features/quran/dk_ayah_text.dart';
import 'package:tadabr/features/quran/mushaf_screen.dart';
import 'package:tadabr/features/quran/quran_text.dart';
import 'package:tadabr/features/quran/reading_settings.dart';
import 'package:tadabr/features/quran/tajweed.dart';
import 'package:tadabr/features/quran/tajweed_sheets.dart';
import 'package:tadabr/features/quran/tajweed_text.dart';
import 'package:tadabr/features/search/books_search.dart';

import '../../helpers/app_harness.dart';
import 'quran_player_test.dart' show FakeAyahAudio;

class _ReadyPack extends PackNotifier {
  _ReadyPack(super.id);
  @override
  PackState build() => PackReady(File('unused'));
}

class _Downloading extends PackNotifier {
  _Downloading(super.id);
  @override
  PackState build() => const PackDownloading(5200000, 17560000);
}

const _done = OnboardingAnswers(
  step: OnboardingStep.allSet,
  name: 'Aisha',
  completed: true,
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late QuranPackDb quran;
  late TafsirPackDb tafsir;
  late UserDb user;

  setUp(() {
    quran = QuranPackDb(
      NativeDatabase(File('test/fixtures/packs/quran-v1.sqlite')),
    );
    tafsir = TafsirPackDb(
      NativeDatabase(File('test/fixtures/packs/tafsir-ibn-kathir-en.sqlite')),
    );
    user = UserDb(NativeDatabase.memory());
  });
  tearDown(() async {
    await quran.close();
    await tafsir.close();
    await user.close();
  });

  List<Override> packs({bool downloading = false}) => [
    packProvider.overrideWith2(downloading ? _Downloading.new : _ReadyPack.new),
    quranDbProvider.overrideWithValue(downloading ? null : quran),
    tafsirDbProvider.overrideWithValue(tafsir),
    userDbProvider.overrideWithValue(user),
    ayahAudioProvider.overrideWithValue(FakeAyahAudio()),
    dkShaperProvider.overrideWith(
      (ref) =>
          DkShaper.fromFile('packages/dk_mushaf/assets/fonts/digitalkhatt.otf'),
    ),
  ];

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(TadabrApp)));

  Future<void> go(WidgetTester tester, String path) async {
    container(tester).read(routerProvider).go(path);
    await tester.pumpAndSettle();
  }

  test('deep link tadabr://quran/18/10 opens the reader path', () {
    expect(deepLinkPath(Uri.parse('tadabr://quran/18/10')), '/quran/18/10');
    expect(deepLinkPath(Uri.parse('/home')), isNull);
  });

  testWidgets('Quran tab shows download progress until the pack is ready', (
    tester,
  ) async {
    await pumpApp(tester, answers: _done, overrides: packs(downloading: true));
    await go(tester, '/quran');
    expect(find.text('5.2 of 17.6 MB'), findsOneWidget);
  });

  testWidgets('Quran tab lists surahs and juz from the pack', (tester) async {
    await pumpApp(tester, answers: _done, overrides: packs());
    await go(tester, '/quran');
    expect(find.text('Al-Fatihah'), findsOneWidget);
    expect(find.text('All surahs (114)'), findsOneWidget);
    await tester.tap(find.text('Juz'));
    await tester.pumpAndSettle();
    expect(find.text('Juz 1'), findsOneWidget);
    expect(find.text('Starts Al-Fatihah 1:1 · page 1'), findsOneWidget);
  });

  testWidgets('scrolling the ayah reader moves the place and the page', (
    tester,
  ) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: packs(),
      prefs: _plainFont,
    );
    await go(tester, '/quran/18/1');
    final ayat = await quran.ayatOfSurah(defaultTranslation, 18).get();
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      await tester.drag(find.text('Al-Kahf').first, const Offset(0, -0.1));
      await tester.dragFrom(const Offset(195, 600), const Offset(0, -500));
      await tester.pumpAndSettle();
    }
    final at = (await user.select(user.readingPositions).getSingle()).ayahId;
    expect(at, greaterThan(ayat[2].a.ayahId), reason: 'place moved on');
  });

  testWidgets(
    'routine ayah reader: scrolling past a page counts it and moves the place',
    (tester) async {
      await pumpApp(
        tester,
        answers: _done,
        overrides: packs(),
        prefs: _plainFont,
      );
      // The Quran goal, 3 pages a day, at Al-Kahf's first page (293).
      await tester.runAsync(() async {
        await (user.update(
          user.userGoals,
        )..where((g) => g.kind.equals('quran'))).write(
          const UserGoalsCompanion(position: Value(293), amount: Value(3)),
        );
      });
      await go(tester, '/goal/quran');
      if (find.text('Got it').evaluate().isNotEmpty) {
        await tester.tap(find.text('Got it'));
        await tester.pumpAndSettle();
      }
      for (var i = 0; i < 8; i++) {
        await tester.dragFrom(const Offset(195, 650), const Offset(0, -500));
        await tester.pumpAndSettle();
      }
      final goal = await (user.select(
        user.userGoals,
      )..where((g) => g.kind.equals('quran'))).getSingle();
      expect(goal.position, greaterThan(293));
      // Page 293 ended above the top: it counts as read, at once.
      final log = await (user.select(
        user.readingLog,
      )..where((r) => r.page.equals(293) & r.goal.equals('quran'))).get();
      expect(log.fold(0, (n, r) => n + r.seconds), greaterThanOrEqualTo(20));
    },
  );

  testWidgets('routine reader shows only the day\'s portion', (tester) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: packs(),
      prefs: _plainFont,
    );
    // One page a day, at Al-Kahf's first page (293).
    await tester.runAsync(() async {
      await (user.update(user.userGoals)..where((g) => g.kind.equals('quran')))
          .write(const UserGoalsCompanion(position: Value(293)));
    });
    await go(tester, '/goal/quran');
    if (find.text('Got it').evaluate().isNotEmpty) {
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
    }
    for (var i = 0; i < 8; i++) {
      await tester.dragFrom(const Offset(195, 650), const Offset(0, -500));
      await tester.pumpAndSettle();
    }
    // The reader stops at the page's end: the place never moves past it.
    final goal = await (user.select(
      user.userGoals,
    )..where((g) => g.kind.equals('quran'))).getSingle();
    expect(goal.position, 293);
  });

  testWidgets('reader opens at the ayah; Save bookmarks it', (tester) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: packs(),
      prefs: _plainFont,
    );
    await go(tester, '/quran/18/10');
    final ten = await quran.ayatOfSurah(defaultTranslation, 18).get();
    expect(find.text(_shown(ten[9].a)), findsOneWidget);
    expect(find.text(ten[9].translation!), findsOneWidget);
    expect(find.text('Al-Kahf'), findsOneWidget);
    // The position is saved.
    expect(
      (await user.select(user.readingPositions).getSingle()).ayahId,
      ten[9].a.ayahId,
    );

    // First time: the walkthrough shows how to open options.
    expect(find.text('Tap an ayah for options'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text('Tap an ayah for options'), findsNothing);
    // A tap opens the ayah's options.
    await tester.tap(find.text(_shown(ten[9].a)));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Share'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Save'));
    await tester.pumpAndSettle();
    final saved = await user.select(user.bookmarks).get();
    expect(saved.single.ayahId, ten[9].a.ayahId);
    // The first bookmark says where it is kept, once.
    expect(find.text('Your bookmarks are kept on this phone.'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Saved'), findsOneWidget);
    // The close button (Figma icon/close-icon) closes the options.
    await tester.tap(find.bySemanticsLabel('Close').last);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Share'), findsNothing);
    // Tapping outside still closes them too.
    await tester.tap(find.text(_shown(ten[9].a)));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Share'), findsOneWidget);
    await tester.tapAt(const Offset(4, 300));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Share'), findsNothing);
  });

  testWidgets('system back closes the full player like the chevron', (
    tester,
  ) async {
    await pumpApp(tester, answers: _done, overrides: packs());
    await go(tester, '/quran/18/10');
    unawaited(container(tester).read(routerProvider).push('/player'));
    await tester.pumpAndSettle();
    expect(find.byType(PlayerScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(PlayerScreen), findsNothing);
    expect(find.text('Al-Kahf'), findsOneWidget);
  });

  testWidgets('bookmarks list saved ayat', (tester) async {
    final ayah = await quran.ayahAt(18, 10).getSingle();
    await toggleAyahBookmark(user, ayah.ayahId);
    await pumpApp(tester, answers: _done, overrides: packs());
    await go(tester, '/quran/bookmarks');
    expect(find.text('Al-Kahf 18:10'), findsOneWidget);
    expect(find.text('All · 1'), findsOneWidget);
    expect(find.text('Saved today'), findsOneWidget);
  });

  testWidgets(
    'reading settings: hiding the translation applies and is remembered',
    (tester) async {
      final prefs = await pumpApp(
        tester,
        answers: _done,
        overrides: packs(),
        prefs: {ReaderHintNotifier.storageKey: true},
      );
      await go(tester, '/quran/1/1');
      final first =
          (await quran.ayatOfSurah(defaultTranslation, 1).get()).first;
      expect(find.text(first.translation!), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Reading settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show translation'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text(first.translation!), findsNothing);
      expect(
        prefs.getString(ReadingSettingsNotifier.storageKey),
        contains('"showTranslation":false'),
      );
    },
  );

  testWidgets(
    'tafsir opens at the passage and shows key points and reflection',
    (tester) async {
      final ayah = await quran.ayahAt(18, 10).getSingle();
      await addKeyPoint(
        user,
        tafsirId: ibnKathirId,
        startAyahId: 2149,
        endAyahId: 2152,
        quote: 'a saved sentence',
      );
      await pumpApp(tester, answers: _done, overrides: packs());
      await go(tester, '/quran/18/10/tafsir');
      await tester.scrollUntilVisible(
        find.text('Read in Shamela'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('IBN KATHIR (ABRIDGED) · 18:9–12'), findsOneWidget);
      expect(find.text('Quran Foundation'), findsOneWidget);
      expect(find.text('“a saved sentence”'), findsOneWidget);
      expect(find.text('Read in Shamela'), findsOneWidget);
      // The reflection opens from the floating note button.
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.byTooltip('My reflection'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'My note');
      await tester.pump(const Duration(seconds: 1));
      expect((await user.select(user.reflections).getSingle()).body, 'My note');
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('My note'), findsOneWidget);
      expect(
        (await user.select(user.reflections).getSingle()).ayahId,
        ayah.ayahId,
      );
    },
  );

  testWidgets(
    'mushaf view: opens at the ayah\'s 1441 page, with controls and page bookmark',
    (tester) async {
      final prefs = await pumpApp(
        tester,
        answers: _done,
        overrides: packs(),
        prefs: {
          ReadingSettingsNotifier.storageKey: '{"view":"page"}',
          ReaderHintNotifier.storageKey: true,
          MushafHintNotifier.mushafKey: true,
        },
      );
      await go(tester, '/quran/18/1');
      expect(find.text('سورة الكهف'), findsOneWidget);
      expect(find.text('الجزء ١٥'), findsOneWidget);
      expect(find.bySemanticsLabel('Page 293'), findsOneWidget);
      // Tap the page for controls.
      await tester.tapAt(tester.getCenter(find.bySemanticsLabel('Page 293')));
      await tester.pumpAndSettle();
      expect(find.text('Page 293 · Juz 15'), findsOneWidget);
      expect(find.text('Page 293 of 604'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Save page'));
      await tester.pumpAndSettle();
      final saved = await user.select(user.bookmarks).get();
      expect((saved.single.kind, saved.single.page), ('page', 293));
      await tester.tap(find.text('OK')); // the once-only "on this phone" note
      await tester.pumpAndSettle();
      // Back to ayah by ayah, remembered.
      await tester.tap(find.text('Ayah'));
      await tester.pumpAndSettle();
      expect(find.text('Al-Kahf'), findsOneWidget);
      expect(
        prefs.getString(ReadingSettingsNotifier.storageKey),
        contains('"view":"ayah"'),
      );
    },
  );

  testWidgets('search: the pill opens search; a reference jumps to the ayah', (
    tester,
  ) async {
    await pumpApp(tester, answers: _done, overrides: packs());
    await go(tester, '/quran');
    await tester.tap(find.text('Search words in the Quran'));
    await tester.pumpAndSettle();
    expect(find.text('Try'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Kahf 10');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Go to Al-Kahf 18:10'), findsOneWidget);
  });

  testWidgets('Quran search finds words on the phone; never asks the books', (
    tester,
  ) async {
    final books = _FakeBooks();
    await pumpApp(
      tester,
      answers: _done,
      overrides: [...packs(), booksSearchProvider.overrideWithValue(books)],
    );
    await go(tester, '/quran');
    await tester.tap(find.text('Search words in the Quran'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'what is patience');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Search the books'), findsNothing);
    expect(books.asked, isEmpty);
  });

  testWidgets('ask: Qaf alone gives the ayat, the hadith and the books', (
    tester,
  ) async {
    final hadith = HadithPackDb(
      NativeDatabase(File('test/fixtures/packs/hadith-sunnah-v1.sqlite')),
    );
    addTearDown(hadith.close);
    final first = await tester.runAsync(
      () => hadith.hadithInBook('nawawi40', 1).getSingle(),
    );
    final books = _FakeBooks(hadithText: first!.arabic);
    await pumpApp(
      tester,
      answers: _done,
      overrides: [
        ...packs(),
        booksSearchProvider.overrideWithValue(books),
        hadithDbProvider.overrideWithValue(hadith),
      ],
    );
    await go(tester, '/ask?q=mercy%20niyyah');
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
    }
    expect(books.asked, ['mercy niyyah']);
    expect(
      find.text('Quran, hadith and books on “mercy niyyah”'),
      findsOneWidget,
    );
    // The ayah the book quotes, not a keyword match.
    expect(find.text('QURAN'), findsOneWidget);
    expect(find.text('Al-Kahf 18:1'), findsWidgets);
    // The hadith passage, matched to the hadith in the app.
    expect(find.text('HADITH'), findsOneWidget);
    expect(find.text('The Forty Hadith of al-Nawawi 1'), findsOneWidget);
  });

  testWidgets('ask: 100 questions a week, then no more searches', (
    tester,
  ) async {
    final books = _FakeBooks();
    final now = DateTime.now().toIso8601String();
    await pumpApp(
      tester,
      answers: _done,
      prefs: {AskAllowance.storageKey: List.filled(100, now)},
      overrides: [...packs(), booksSearchProvider.overrideWithValue(books)],
    );
    await go(tester, '/ask?q=patience');
    expect(books.asked, isEmpty);
    expect(find.textContaining("You've asked 100 questions"), findsOneWidget);
  });

  testWidgets('mushaf: first visit shows the swipe walkthrough once', (
    tester,
  ) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: packs(),
      prefs: {ReaderHintNotifier.storageKey: true},
    );
    await go(tester, '/quran/page/293');
    expect(find.text('Swipe to turn the page'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text('Swipe to turn the page'), findsNothing);
  });

  testWidgets(
    'mushaf: Play starts at the page\'s first ayah and opens the player',
    (tester) async {
      await pumpApp(
        tester,
        answers: _done,
        overrides: packs(),
        prefs: {
          ReadingSettingsNotifier.storageKey: '{"view":"page"}',
          ReaderHintNotifier.storageKey: true,
          MushafHintNotifier.mushafKey: true,
        },
      );
      await go(tester, '/quran/page/294');
      await tester.tapAt(tester.getCenter(find.bySemanticsLabel('Page 294')));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Play page'));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      // Page 294 opens with Al-Kahf 5.
      final s = container(tester).read(quranPlayerProvider)!;
      expect((s.surah, s.ayah), (18, 5));
      expect(find.text('NOW PLAYING'), findsOneWidget);
      expect(find.text('Al-Kahf'), findsOneWidget);
      expect(find.bySemanticsLabel('Pause'), findsOneWidget);
      // Every ayah is in the scrolling list; tapping one plays from it.
      final ayat = await container(tester).read(surahAyatProvider(18).future);
      // DigitalKhatt (the default) draws the player's Arabic, with its own text.
      final sixth = find.byWidgetPredicate(
        (w) => w is DkAyahText && w.ayahId == ayat[5].a.ayahId,
      );
      expect(sixth, findsOneWidget);
      await tester.ensureVisible(sixth);
      await tester.pumpAndSettle();
      await tester.tap(sixth);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      // Tapping an ayah makes it the current one, paused (Play continues).
      final after = container(tester).read(quranPlayerProvider)!;
      expect((after.ayah, after.playing), (6, false));
      // Close the player; the recitation keeps going.
      await tester.tap(find.bySemanticsLabel('Close').first);
      await tester.pumpAndSettle();
      expect(find.text('NOW PLAYING'), findsNothing);
      expect(container(tester).read(quranPlayerProvider), isNotNull);
    },
  );

  testWidgets('reader: Repeat plays only the chosen range, with waqf', (
    tester,
  ) async {
    // A small phone.
    tester.view
      ..physicalSize = const Size(360, 780)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(
      tester,
      answers: _done,
      overrides: packs(),
      prefs: {..._plainFont, ReaderHintNotifier.storageKey: true},
    );
    await go(tester, '/quran/18/10');
    await tester.tap(find.bySemanticsLabel('Repeat'));
    await tester.pumpAndSettle();
    // Opens on the ayah alone; widen it to 10–12 and play it twice.
    expect(find.text('Ayah 10'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('To +'));
      await tester.pump();
    }
    expect(find.text('Ayah 10–12'), findsOneWidget);
    await tester.tap(find.text('2×').at(1)); // Whole range
    await tester.tap(find.text('Stop at waqf'));
    await tester.pump();
    expect(find.text('Each waqf'), findsOneWidget);
    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();
    final s = container(tester).read(quranPlayerProvider)!;
    expect((s.from, s.to, s.ayah, s.rangeTimes), (10, 12, 10, 2));
    expect((s.waqf, s.waqfAllowed), (true, true));
    expect(tester.takeException(), isNull);
  });

  testWidgets('go to: one steady height across tabs, above the tab bar', (
    tester,
  ) async {
    await pumpApp(tester, answers: _done, overrides: packs());
    await go(tester, '/quran');
    await tester.tap(find.bySemanticsLabel('Go to'));
    await tester.pumpAndSettle();
    final title = find.text('Go to').last;
    final top = tester.getTopLeft(title).dy;
    // The where-it-is line is there at once: no lookup to wait for.
    expect(
      find.textContaining('Al-Fatihah 1:1 · page 1 · Juz 1'),
      findsOneWidget,
    );
    for (final tab in ['Pages', 'Juz', 'Surah & ayah']) {
      await tester.tap(find.text(tab).last);
      await tester.pump();
      expect(tester.getTopLeft(title).dy, top, reason: 'jumped on $tab');
    }
    // The Go button is hittable (not under the floating tab bar).
    await tester.tap(find.text('Go to Al-Fatihah 1:1'));
    await tester.pumpAndSettle();
    expect(find.text('Al-Fatihah'), findsWidgets);
  });

  testWidgets('sheets: the title stays pinned while the body scrolls', (
    tester,
  ) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: packs(),
      prefs: {ReaderHintNotifier.storageKey: true},
    );
    await go(tester, '/quran/18/1');
    await tester.tap(find.bySemanticsLabel('Reading settings'));
    await tester.pumpAndSettle();
    final title = find.text('Reading settings').last;
    final done = find.text('Done');
    final y = tester.getTopLeft(title).dy;
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(title).dy, y);
    expect(done, findsOneWidget);
    await tester.tap(done);
    await tester.pumpAndSettle();
    expect(find.text('Reading settings'), findsNothing);
  });

  testWidgets('font: DigitalKhatt by default; Scheherazade can be picked', (
    tester,
  ) async {
    final prefs = await pumpApp(
      tester,
      answers: _done,
      overrides: packs(),
      prefs: {ReaderHintNotifier.storageKey: true},
    );
    await go(tester, '/quran/18/1');
    await container(tester).read(dkShaperProvider.future);
    await container(tester).read(dkAyahTextsProvider.future);
    await tester.pumpAndSettle();
    final ayat = await container(tester).read(surahAyatProvider(18).future);
    Text ayahText([QuranFont font = QuranFont.scheherazade]) =>
        tester.widget<Text>(find.text(_shown(ayat[0].a, font)));
    expect(find.byType(DkAyahText), findsWidgets);
    await tester.tap(find.bySemanticsLabel('Reading settings'));
    await tester.pumpAndSettle();
    final option = find.bySemanticsLabel('Scheherazade New');
    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    await tester.tap(option);
    await tester.pumpAndSettle();
    expect(
      prefs.getString(ReadingSettingsNotifier.storageKey),
      contains('"font":"scheherazade"'),
    );
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(
      ayahText(QuranFont.scheherazade).style!.fontFamily,
      'Scheherazade New',
    );
  });

  testWidgets('font: Uthmanic Hafs shows QPC Hafs text with its own end sign', (
    tester,
  ) async {
    final prefs = await pumpApp(
      tester,
      answers: _done,
      overrides: packs(),
      prefs: {ReaderHintNotifier.storageKey: true},
    );
    await go(tester, '/quran/18/6');
    final c = container(tester);
    final ayat = await c.read(surahAyatProvider(18).future);
    final qpc = await c.read(qpcHafsTextsProvider.future);
    await tester.tap(find.bySemanticsLabel('Reading settings'));
    await tester.pumpAndSettle();
    final option = find.bySemanticsLabel('Uthmanic Hafs');
    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    await tester.tap(option);
    await tester.pumpAndSettle();
    expect(
      prefs.getString(ReadingSettingsNotifier.storageKey),
      contains('"font":"uthmanicHafs"'),
    );
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    final a = ayat[5].a; // 18:6
    final shown = qpc[a.ayahId]! + QuranFont.uthmanicHafs.ayahEnd(6);
    expect(shown, isNot(contains('\u06DF')));
    final text = tester.widget<Text>(find.text(shown));
    expect(text.style!.fontFamily, 'Uthmanic Hafs');
  });

  testWidgets(
    'tajweed colours: off by default; on, any font colours its rules',
    (tester) async {
      final prefs = await pumpApp(
        tester,
        answers: _done,
        overrides: packs(),
        prefs: {ReaderHintNotifier.storageKey: true, ..._plainFont},
      );
      await go(tester, '/quran/18/6');
      await container(tester).read(dkShaperProvider.future);
      await tester.pumpAndSettle();
      bool coloured() => tester
          .widgetList<TajweedText>(find.byType(TajweedText))
          .any((w) => w.spans.isNotEmpty);
      expect(coloured(), isFalse);

      await tester.tap(find.bySemanticsLabel('Reading settings'));
      await tester.pumpAndSettle();
      final toggle = find.text('Tajweed colours');
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(
        prefs.getString(ReadingSettingsNotifier.storageKey),
        contains('"ayahTajweed":true'),
      );
      // The font picker stays, with DigitalKhatt as a fourth font.
      for (final f in ['Scheherazade New', 'Uthmanic Hafs', 'IndoPak']) {
        expect(find.bySemanticsLabel(f), findsOneWidget);
      }
      final dk = find.bySemanticsLabel('DigitalKhatt');
      expect(dk, findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(coloured(), isTrue);

      // DigitalKhatt: drawn by its engine with its own colours.
      await tester.tap(find.bySemanticsLabel('Reading settings'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(dk);
      await tester.pumpAndSettle();
      await tester.tap(dk);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      final shown = tester.widget<DkAyahText>(find.byType(DkAyahText).first);
      final texts = await container(tester).read(dkAyahTextsProvider.future);
      expect(shown.text, texts[shown.ayahId]);
      expect(shown.tajweed, isTrue);
    },
  );

  testWidgets('colour key: tapping a rule plays its bundled example', (
    tester,
  ) async {
    final clips = _FakeClips();
    await pumpApp(
      tester,
      answers: _done,
      overrides: [...packs(), clipPlayerProvider.overrideWithValue(clips)],
      prefs: {ReaderHintNotifier.storageKey: true},
    );
    await go(tester, '/quran/18/6');
    await tester.tap(find.bySemanticsLabel('Reading settings'));
    await tester.pumpAndSettle();
    final key = find.text('Colour key');
    await tester.ensureVisible(key);
    await tester.pumpAndSettle();
    await tester.tap(key);
    await tester.pumpAndSettle();
    // One key, Quran.com's eight rules, whatever the font.
    final row = find.text('Qalqalah');
    await tester.scrollUntilVisible(
      find.text('Tafkhīm'),
      80,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('Tafkhīm'), findsOneWidget);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(clips.played, ['assets/audio/tajweed/qalqalah.mp3']);
    expect(find.textContaining('112:1'), findsOneWidget);
  });

  testWidgets('font: IndoPak shows QuranWBW text as is, with its own end sign', (
    tester,
  ) async {
    await pumpApp(
      tester,
      answers: _done,
      overrides: packs(),
      prefs: {
        ReaderHintNotifier.storageKey: true,
        ReadingSettingsNotifier.storageKey:
            '{"font":"indoPak","ayahTajweed":true}',
      },
    );
    await go(tester, '/quran/18/6');
    final c = container(tester);
    final indopak = await c.read(scriptTextsProvider('indopak').future);
    await c.read(tajweedOfSurahProvider(('indopak', 18)).future);
    await tester.pumpAndSettle();
    final a = (await c.read(surahAyatProvider(18).future))[5].a; // 18:6
    final w = tester
        .widgetList<TajweedText>(find.byType(TajweedText))
        .firstWhere((w) => w.text == indopak[a.ayahId]);
    expect(w.style.fontFamily, 'IndoPak');
    // The text ends with the font's own sign for 6 (U+F505): nothing is added.
    expect(w.text.codeUnitAt(w.text.length - 1), 0xF505);
    expect(w.end, isEmpty);
    expect(w.spans, isNotEmpty); // tajweed placed on the IndoPak text
  });
}

/// Saved settings with Scheherazade New chosen (DigitalKhatt is the default).
const _plainFont = <String, Object>{
  ReadingSettingsNotifier.storageKey: '{"font":"scheherazade"}',
};

/// An ayah as the reader shows it in [font]: Uthmani text, then its end sign.
String _shown(AyahData a, [QuranFont font = QuranFont.scheherazade]) =>
    quranForDisplay(a.textUthmani) + font.ayahEnd(a.ayah);

class _FakeClips implements ClipPlayer {
  final played = <String>[];
  @override
  Future<void> play(String asset) async => played.add(asset);
  @override
  Future<void> stop() async {}
}

class _FakeBooks implements BooksSearch {
  _FakeBooks({this.hadithText = ''});

  /// A hadith collection's passage (the pack's Arabic, as Qaf quotes it).
  final String hadithText;
  final asked = <String>[];
  @override
  Future<BooksAnswer> ask(String question) async {
    asked.add(question);
    return BooksAnswer(
      passages: const [
        BookPassage(
          n: 1,
          text:
              'الصبر حبس النفس، قال تعالى: '
              '﴿الحمد لله الذي أنزل على عبده الكتاب ولم يجعل له عوجا﴾',
          title: 'Madarij al-Salikin — Ibn al-Qayyim, vol. 2, p. 155',
          url: 'https://qaf.ai/passages/x',
          turathUrl: '',
        ),
      ],
      hadith: [
        if (hadithText.isNotEmpty)
          BookPassage(
            n: 1,
            text: '١ - $hadithText',
            title: 'al-Arbaeen al-Nawawiya, p. 1',
            url: 'https://qaf.ai/passages/h',
            turathUrl: '',
          ),
      ],
    );
  }
}
