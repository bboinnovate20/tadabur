import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/data/hadith/hadith_pack_db.dart';
import 'package:tadabr/data/hadith/hadith_providers.dart';
import 'package:tadabr/data/quran/quran_pack_db.dart';
import 'package:tadabr/data/quran/quran_providers.dart';
import 'package:tadabr/features/hadith/hadith_screen.dart' show sunnahLink;

void main() {
  late HadithPackDb db;

  setUp(() {
    db = HadithPackDb(
      NativeDatabase(File('test/fixtures/packs/hadith-sunnah-v1.sqlite')),
    );
  });
  tearDown(() => db.close());

  test('books are listed in order, with chapters and their hadith', () async {
    final books = await db.books().get();
    expect(books.first.bookId, 'adab');
    expect(books.map((b) => b.bookId), contains('nawawi40'));

    final chapters = await db.chaptersOf('nawawi40').get();
    expect(chapters, isNotEmpty);
    final first = await db
        .hadithOfChapter('nawawi40', chapters.first.chapterId)
        .get();
    expect(first.first.n, chapters.first.firstN);
    expect(first.first.arabic, isNotEmpty);
    expect(first.first.textEn, isNotEmpty);

    final one = await db.hadithInBook('nawawi40', 1).getSingle();
    expect(one.textEn, contains('niyyah'));
  });

  test('a dua is the exact Arabic of its hadith, with its labels', () async {
    final books = await db.duaBooks().get();
    expect(books, isNotEmpty);
    final duas = await db.duasOfBook(books.first.bookId).get();
    expect(duas, isNotEmpty);
    final d = duas.first;
    final sources = await db.duaSources(d.duaId).get();
    final hadith = await db.hadithById(sources.first.hadithId).getSingle();
    expect(hadith.arabic, contains(d.arabic));

    final labels = await db.labels('category').get();
    expect(labels.map((x) => x.labelId), everyElement(startsWith('category:')));
    for (final x in await db.duaLabels(d.duaId).get()) {
      final same = await db.duasWithLabel(x.labelId).get();
      expect(same.map((y) => y.duaId), contains(d.duaId));
    }
  });

  test('daily duas: occasions in order, each dua with its parts', () async {
    final occasions = await db.dailyOccasions().get();
    expect(occasions.first.nameEn, 'When waking up');
    final duas = await db.dailyOfOccasion(occasions.first.occasionId).get();
    expect(duas, hasLength(occasions.first.duaCount));
    expect(duas.every((d) => d.translation.isNotEmpty), isTrue);
    final parts = await db.dailyParts(duas.first.n).get();
    expect(parts.single.text$, startsWith('الحَمْـدُ لِلّهِ'));
    // On waking, Al Imran 190-200 is a Quran pack passage, not Hisn's copy.
    final quran = await db.dailyParts('4').get();
    expect(quran.single.text$, isNull);
    expect((quran.single.ayahFrom, quran.single.posFrom), (483, 1));
  });

  test(
    'a Quran passage is the Quran pack words, with the ayah-end sign',
    () async {
      final quran = QuranPackDb(
        NativeDatabase(File('test/fixtures/packs/quran-v1.sqlite')),
      );
      addTearDown(quran.close);
      final c = ProviderContainer(
        overrides: [quranDbProvider.overrideWithValue(quran)],
      );
      addTearDown(c.dispose);
      final ten = (await quran.ayatOfSurah(defaultTranslation, 18).get())[9].a;
      final words = await quran.wordsOfAyat(ten.ayahId, ten.ayahId).get();
      final last = words.where((w) => w.charType == 'word').last.position;
      final whole = await c.read(
        quranPassageProvider((ten.ayahId, 1, ten.ayahId, last)).future,
      );
      expect(whole, endsWith('\u06DD١٠'));
      expect(whole.split(' ').first, words.first.text);
      // Part of an ayah: its words only, no end sign.
      final part = await c.read(
        quranPassageProvider((ten.ayahId, 2, ten.ayahId, 3)).future,
      );
      expect(part, '${words[1].text} ${words[2].text}');
    },
  );

  test('links go to sunnah.com by its own number', () async {
    expect(
      sunnahLink('muslim', '8 a').toString(),
      'https://sunnah.com/muslim:8a',
    );
    expect(
      sunnahLink('bukhari', '272, 273').toString(),
      'https://sunnah.com/bukhari:272',
    );
    final one = await db.hadithInBook('nawawi40', 1).getSingle();
    expect(one.number, '1');
  });

  test('search words: Arabic without harakat, English without filler', () {
    expect(hadithMatch('what about the niyyah'), 'en:"niyyah"');
    expect(hadithMatch('إِنَّمَا الأَعْمَالُ'), 'ar:"انما" OR ar:"الاعمال"');
    expect(hadithMatch('the of'), isNull);
  });

  test('hadith search finds by Arabic and by English', () async {
    final c = ProviderContainer(
      overrides: [hadithDbProvider.overrideWithValue(db)],
    );
    addTearDown(c.dispose);
    final ar = await c.read(hadithSearchProvider('بِالنِّيَّاتِ').future);
    expect(ar.map((h) => (h.bookId, h.n)), contains(('nawawi40', 1)));
    final en = await c.read(hadithSearchProvider('motives niyyah').future);
    expect(en.first.n, 1);
  });
}
