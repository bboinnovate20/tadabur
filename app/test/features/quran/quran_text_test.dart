import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/data/quran/quran_pack_db.dart';
import 'package:tadabr/features/quran/quran_text.dart';

final _tanweenThenMeem = RegExp('[ً-ٍ][ؐ-ًؚ-ٰٟۖ-ۭ]*?[ۭۢ]');

void main() {
  test('tanween with a small meem shows one haraka and the meem', () {
    // رَسُولٌۢ as encoded by Quran.com (dammatan + small high meem).
    expect(quranForDisplay('رَسُولٌۢ'), 'رَسُولُۢ');
    expect(quranForDisplay('ًۭ'), 'َۭ');
    expect(quranForDisplay('ٍۢ'), 'ِۢ');
    // Tanween without a meem is left alone.
    expect(quranForDisplay('هُدًى'), 'هُدًى');
  });

  test('on pack text only the marked tanween changes', () async {
    final db = QuranPackDb(
      NativeDatabase(File('test/fixtures/packs/quran-v1.sqlite')),
    );
    addTearDown(db.close);
    var changed = 0;
    for (final a in await db.select(db.ayah).get()) {
      final shown = quranForDisplay(a.textUthmani);
      expect(
        _tanweenThenMeem.hasMatch(shown),
        isFalse,
        reason: '${a.surah}:${a.ayah}',
      );
      expect(shown.length, a.textUthmani.length);
      if (shown != a.textUthmani) changed++;
    }
    expect(changed, greaterThan(0));
  });

  test('pause marks stay on the line of the word before them', () async {
    final db = QuranPackDb(
      NativeDatabase(File('test/fixtures/packs/quran-v1.sqlite')),
    );
    addTearDown(db.close);
    // 18:14 has صلے after إِلَٰهًا, which used to wrap on its own.
    final a = await db.ayahAt(18, 14).getSingle();
    expect(a.textUthmani, contains(' ۖ'));
    final shown = quranForDisplay(a.textUthmani);
    expect(RegExp(' [ۖ-ۜ]').hasMatch(shown), isFalse);
    expect(shown, contains('\u00A0ۖ'));
    // Nothing else moves: same length, other spaces untouched.
    expect(shown.length, a.textUthmani.length);
    expect(' '.allMatches(shown).length, greaterThan(5));
  });
}
