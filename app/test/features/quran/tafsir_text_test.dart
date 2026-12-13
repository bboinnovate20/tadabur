import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/data/quran/quran_pack_db.dart';
import 'package:tadabr/data/tafsir/tafsir_pack_db.dart';
import 'package:tadabr/features/quran/tafsir_text.dart';

void main() {
  final quran = QuranPackDb(
    NativeDatabase(File('test/fixtures/packs/quran-v1.sqlite')),
  );
  final tafsir = TafsirPackDb(
    NativeDatabase(File('test/fixtures/packs/tafsir-ibn-kathir-en.sqlite')),
  );
  tearDownAll(() async {
    await quran.close();
    await tafsir.close();
  });

  test(
    '18:10 is explained in the 18:9-12 passage, opening at its quotation',
    () async {
      final ayah = (await quran.ayahAt(18, 10).getSingle());
      final p = await tafsir
          .passageFor('ibn-kathir-en', ayah.ayahId)
          .getSingle();
      expect((p.startAyahId, p.endAyahId), (2149, 2152));
      final blocks = parseTafsir(p.textHtml);
      expect(blocks.first.kind, TafsirBlockKind.heading);
      final i = anchorFor(blocks, ayah.textUthmani)!;
      expect(blocks[i].kind, TafsirBlockKind.arabic);
      // The quotation is the start of 18:10 in the tafsir's own spelling.
      expect(
        arabicSkeleton(ayah.textUthmani)
                .startsWith(arabicSkeleton(blocks[i].text)) ||
            arabicSkeleton(blocks[i].text)
                .startsWith(arabicSkeleton(ayah.textUthmani).substring(0, 14)),
        isTrue,
      );
      // Text is kept as delivered: only tags are removed.
      expect(blocks.every((b) => !b.text.contains('<')), isTrue);
    },
  );

  test('skeleton ignores marks and alef forms', () {
    expect(arabicSkeleton('أَصْحَبَ'), arabicSkeleton('أَصْحَابَ'));
  });
}
