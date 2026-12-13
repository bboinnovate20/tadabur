import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/data/quran/quran_pack_db.dart';
import 'package:tadabr/features/search/quran_search.dart';

void main() {
  late QuranPackDb db;
  late List<SurahData> surahs;
  late QuranSearchIndex index;

  setUpAll(() async {
    db = QuranPackDb(
      NativeDatabase(File('test/fixtures/packs/quran-v1.sqlite')),
    );
    surahs = await db.surahs().get();
    index = QuranSearchIndex(await db.searchCorpus().get());
  });
  tearDownAll(() => db.close());

  test('references are read by code', () {
    expect(parseReference('18:10', surahs), (surah: 18, ayah: 10));
    expect(parseReference('18 10', surahs), (surah: 18, ayah: 10));
    expect(parseReference('Kahf 10', surahs), (surah: 18, ayah: 10));
    expect(parseReference('surah al-kahf ayah 10', surahs), (
      surah: 18,
      ayah: 10,
    ));
    expect(parseReference('al-Fatihah', surahs), (surah: 1, ayah: null));
    expect(parseReference('2:300', surahs), isNull); // Al-Baqarah has 286
    expect(parseReference('patience', surahs), isNull);
  });

  test('English words find ayat, with the matches marked', () {
    final hits = index.search('verses about mercy');
    expect(
      hits.map((h) => '${h.ayah.surah}:${h.ayah.ayah}'),
      contains('18:10'),
    );
    final h = hits.firstWhere((h) => h.ayah.ayah == 10 && h.ayah.surah == 18);
    final t = h.ayah.translation!;
    expect(
      h.highlights.map((r) => t.substring(r.$1, r.$2).toLowerCase()),
      contains('mercy'),
    );
  });

  test('Arabic words match without diacritics', () {
    final hits = index.search('الكهف');
    expect(hits.map((h) => '${h.ayah.surah}:${h.ayah.ayah}'), contains('18:9'));
    expect(hits.every((h) => h.arabic), isTrue);
  });

  test('stop words alone find nothing', () {
    expect(index.search('what about the'), isEmpty);
  });

  group('a quote in a book finds its ayat', () {
    String refs(List<SearchCorpusResult> r) =>
        r.map((a) => '${a.surah}:${a.ayah}').join(' ');

    test('in another spelling, with marks', () {
      expect(
        refs(
          index.quoteOf(
            'الْحَمْدُ لِلَّهِ الَّذِي أَنْزَلَ عَلَى عَبْدِهِ الْكِتَٰبَ',
          ),
        ),
        '18:1',
      );
    });
    test('running over two ayat', () {
      expect(
        refs(index.quoteOf('وَلَمْ يَجْعَلْ لَهُ عِوَجًا قَيِّمًا لِيُنْذِرَ')),
        '18:1 18:2',
      );
    });
    test('a phrase in several places is not linked, unless quoted nearby', () {
      expect(index.quoteOf('الحمد لله'), isEmpty);
      expect(index.quoteOf('الرَّحْمَنِ الرَّحِيمِ'), isEmpty);
      expect(refs(index.quoteOf('الرَّحْمَنِ الرَّحِيمِ', near: {3})), '1:3');
    });
    test('hamza written on another seat', () {
      // Ayat al-Kursi in a book: «يؤوده»; in the pack: «يئوده».
      expect(quoteKey('يَؤُودُهُ'), quoteKey('يَئُودُهُ'));
    });
    test('too short to be sure', () {
      expect(index.quoteOf('الله'), isEmpty);
    });
  });
}
