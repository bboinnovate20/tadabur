import 'dart:convert';
import 'dart:io';

import 'package:dk_mushaf/dk_mushaf.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/data/quran/quran_pack_db.dart';
import 'package:tadabr/data/quran/quran_providers.dart';

void main() {
  test('page 293: Al-Isra ends, Al-Kahf begins', () async {
    final db = QuranPackDb(
      NativeDatabase(File('test/fixtures/packs/quran-v1.sqlite')),
    );
    addTearDown(db.close);
    final lines = await db.mushafLines(293).get();
    final last = await db.mushafLastSurah(293).getSingle();
    expect(last, 18);
    final spans = ayahSpansOfPage(lines, lastSurah: last, topAyah: 105);
    final first = spans.first.first;
    expect((first.surah, first.ayah), (17, 105));
    expect(first.start, 0);
    expect(first.end, utf8.encode(lines.first).length);
    final all = [for (final l in spans) ...l];
    expect(all.map((a) => (a.surah, a.ayah)), contains((18, 1)));
    expect(all.last.surah, 18);
    // Titles and the basmala belong to no ayah.
    final title = lines.indexWhere((l) => kindOf(l) == LineKind.surahTitle);
    expect(spans[title], isEmpty);
  });

  test('play starts at the first ayah on the page, as shown', () async {
    final db = QuranPackDb(
      NativeDatabase(File('test/fixtures/packs/quran-v1.sqlite')),
    );
    final c = ProviderContainer(
      overrides: [quranDbProvider.overrideWithValue(db)],
    );
    addTearDown(() async {
      c.dispose();
      await db.close();
    });
    // Page 1 opens with the surah title; its first ayah is 1:1.
    expect(await c.read(mushafFirstAyahProvider(1).future), (1, 1));
    // Page 293 opens with Al-Isra 105, before Al-Kahf starts on it.
    expect(await c.read(mushafFirstAyahProvider(293).future), (17, 105));
    expect(await c.read(mushafFirstAyahProvider(294).future), (18, 5));
  });
}
