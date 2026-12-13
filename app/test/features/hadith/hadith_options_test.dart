import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadabr/data/hadith/hadith_providers.dart';
import 'package:tadabr/data/user/user_providers.dart';
import 'package:tadabr/design_system/theme.dart';
import 'package:tadabr/features/hadith/hadith_screen.dart';
import 'package:tadabr/features/onboarding/onboarding_state.dart';
import 'package:tadabr/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('a tap on a hadith opens its options; Save keeps it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = UserDb(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    const h = HadithData(
      hadithId: 42,
      bookId: 'nawawi40',
      chapterId: 1,
      n: 1,
      inChapter: 1,
      arabic: 'إنما الأعمال بالنيات',
      narratorEn: 'Umar',
      textEn: 'Actions are by intentions.',
      number: '1',
      gradeEn: '',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          userDbProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          theme: TadabrTheme.build(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(
            body: HadithCard(hadith: h, bookName: 'The Forty Hadith'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Actions are by intentions.'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Share'), findsOneWidget);
    expect(find.bySemanticsLabel('Copy'), findsOneWidget);
    // Hadith don't go on dua cards; there is nothing to play.
    expect(find.text('Add to dua card'), findsNothing);
    expect(find.bySemanticsLabel('Play'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Save'));
    await tester.pumpAndSettle();
    if (find.text('OK').evaluate().isNotEmpty) {
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }
    final saved = await db.select(db.bookmarks).get();
    expect(saved.single.kind, 'hadith');
    expect(saved.single.ref, '42');
    expect(find.bySemanticsLabel('Saved'), findsOneWidget);
  });

  testWidgets('the English book title stays in the bar while scrolling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const book = BookData(
      bookId: 'bukhari',
      ord: 1,
      nameEn: 'Sahih al-Bukhari',
      nameAr: 'صحيح البخاري',
      authorEn: 'Imam al-Bukhari',
      authorAr: '',
      hadithCount: 100,
      sourceId: 'sunnah',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hadithBookProvider('bukhari').overrideWith((ref) async => book),
          chaptersProvider('bukhari').overrideWith(
            (ref) async => [
              for (var i = 1; i <= 30; i++)
                ChapterData(
                  bookId: 'bukhari',
                  chapterId: i,
                  nameEn: 'Chapter $i',
                  nameAr: '',
                  firstN: i,
                  lastN: i,
                  hadithCount: 1,
                ),
            ],
          ),
        ],
        child: MaterialApp(
          theme: TadabrTheme.build(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HadithBookScreen(book: 'bukhari'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bar = find.byKey(const ValueKey('book-title-bar'));
    expect(tester.widget<AnimatedOpacity>(bar).opacity, 0);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('صحيح البخاري'),
      ),
      findsNothing,
    );
    await tester.scrollUntilVisible(
      find.text('Chapter 20'),
      200,
      scrollable: find.byType(Scrollable),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedOpacity>(bar).opacity, 1);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Sahih al-Bukhari'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('صحيح البخاري'),
      ),
      findsNothing,
    );
  });
}
