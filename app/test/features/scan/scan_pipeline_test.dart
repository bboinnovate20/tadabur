import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/data/quran/quran_pack_db.dart';
import 'package:tadabr/features/scan/scan_pipeline.dart';

Segment _s(double start, String text) =>
    (start: start, end: start + 5, text: text);

void main() {
  test('Arabic quoted in an English transcript is picked out', () {
    expect(
      arabicScore('qala haddathana Yahya ibn Sulayman qala akhbarani Amr'),
      greaterThan(0.25),
    );
    expect(
      arabicScore(
        'Allahumma inni zalamtu nafsi zulman kathiran wa la yaghfiru',
      ),
      greaterThan(0.25),
    );
    expect(
      arabicScore(
        'So when you make dua for your brother, an angel says the same',
      ),
      0,
    );
    final ranges = arabicRanges([
      _s(0, 'We have discussed a lot of hadith about making dua for others'),
      _s(5, 'qala haddathana Yahya ibn Sulayman qala akhbarani Amr'),
      _s(10, 'an abil khayr anhu sami Abdullah ibn Amr qala Abu Bakr'),
      _s(15, 'So Abu Bakr asked the Prophet to teach him a dua for his prayer'),
    ]);
    expect(ranges, hasLength(1)); // the two quote segments, merged
    expect(ranges.single.start, closeTo(4.4, 0.01));
    expect(ranges.single.end, closeTo(15.6, 0.01));
  });

  test('a misheard ayah is still found; unrelated Arabic is not', () async {
    final db = QuranPackDb(
      NativeDatabase(File('test/fixtures/packs/quran-v1.sqlite')),
    );
    addTearDown(db.close);
    final finder = QuranQuoteFinder(await db.searchCorpus().get());
    // 18:10 as speech-to-text writes it: hamzas lost, one word misheard (هيي).
    final found = finder.find([
      _s(
        12,
        'اذ اوى الفتيه الى الكهف فقالوا ربنا اتنا من لدنك رحمه وهيي لنا من امرنا رشدا',
      ),
      _s(40, 'وكان من أفضل أهل زمانه وكان يحفظ الحديث'),
    ]);
    expect(found.map((m) => '${m.ayah.surah}:${m.ayah.ayah}'), ['18:10']);
    expect(found.single.at, 12);
  });

  test('spoken references are read from the English', () {
    final refs = spokenReferences([
      _s(3, 'The last one in this chapter, that is hadith 706.'),
      _s(9, 'Recall Surah al-Kahf ayah 10, and again hadith 706'),
    ]);
    expect(refs.map((r) => r.label), ['Hadith 706', 'Surah al-Kahf 10']);
  });
}
