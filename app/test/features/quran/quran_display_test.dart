import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadabr/data/quran/quran_pack_db.dart';
import 'package:tadabr/data/quran/quran_providers.dart';
import 'package:tadabr/features/quran/quran_display.dart';
import 'package:tadabr/features/quran/quran_text.dart';
import 'package:tadabr/features/quran/reading_settings.dart';

/// U+06DF, the round sukun Uthmanic Hafs draws as a stray symbol.
const _roundedZero = '۟';

void main() {
  late QuranPackDb db;
  setUp(
    () => db = QuranPackDb(
      NativeDatabase(File('test/fixtures/packs/quran-v1.sqlite')),
    ),
  );
  tearDown(() => db.close());

  Future<Map<int, String>> qpc() async => {
    for (final r in await db.scriptTexts('qpc-hafs').get()) r.ayahId: r.text,
  };

  test('each font gets its own end-of-ayah sign', () {
    expect(QuranFont.scheherazade.ayahEnd(6), ' ۝٦');
    expect(QuranFont.scheherazade.ayahEnd(110), ' ۝١١٠');
    expect(QuranFont.uthmanicHafs.ayahEnd(286), ' ٢٨٦');
  });

  test('Uthmanic Hafs draws QPC Hafs text, never Uthmani', () async {
    final a = await db.ayahAt(18, 6).getSingle();
    expect(a.textUthmani, contains(_roundedZero));

    final hafs = QuranDisplay(QuranFont.uthmanicHafs, await qpc());
    final shown = hafs.text(a.ayahId, a.textUthmani);
    expect(shown, contains('يُؤۡمِنُواْ'));
    expect(shown, isNot(contains(_roundedZero)));

    const plain = QuranDisplay(QuranFont.scheherazade);
    expect(plain.text(a.ayahId, a.textUthmani), quranForDisplay(a.textUthmani));
  });

  test('every QPC Hafs ayah in the pack has no Uthmani-only marks', () async {
    final texts = await qpc();
    expect(
      texts,
      hasLength(await db.select(db.ayah).get().then((r) => r.length)),
    );
    for (final t in texts.values) {
      expect(t, isNot(contains(_roundedZero)));
      expect(
        RegExp('[٠-٩]').hasMatch(t),
        isFalse,
        reason: 'number is stripped',
      );
    }
  });

  ProviderContainer container(QuranFont font, Map<int, String> qpcTexts) {
    final c = ProviderContainer(
      overrides: [
        readingSettingsProvider.overrideWithBuild(
          (_, _) => ReadingSettings(font: font),
        ),
        qpcHafsTextsProvider.overrideWith((_) async => qpcTexts),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('the chosen font is used once its text is in the pack', () async {
    final c = container(QuranFont.uthmanicHafs, await qpc());
    await c.read(qpcHafsTextsProvider.future);
    expect(c.read(quranDisplayProvider).font, QuranFont.uthmanicHafs);
  });

  test(
    'an older pack without QPC Hafs falls back to Scheherazade New',
    () async {
      final c = container(QuranFont.uthmanicHafs, const {});
      await c.read(qpcHafsTextsProvider.future);
      expect(c.read(quranDisplayProvider).font, QuranFont.scheherazade);
    },
  );
}
