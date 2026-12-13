import 'package:dk_mushaf/dk_mushaf.dart' show AyahSpan, ayahSpansOfPage;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../packs/pack_manifest.dart';
import '../packs/pack_providers.dart';
import 'quran_pack_db.dart';

export 'quran_pack_db.dart'
    show AyahData, AyatOfSurahResult, SearchCorpusResult, SurahData;

/// The only translation in the pack for now.
const defaultTranslation = 'saheeh';

/// The only reciter in the pack for now.
const defaultReciter = 'husary';

/// The open Quran pack, or null until it is downloaded.
final quranDbProvider = Provider<QuranPackDb?>((ref) {
  final s = ref.watch(packProvider(PackManifest.quranId));
  if (s is! PackReady) return null;
  final db = QuranPackDb.open(s.file);
  ref.onDispose(db.close);
  return db;
});

QuranPackDb _db(Ref ref) {
  final db = ref.watch(quranDbProvider);
  if (db == null) throw StateError('Quran pack not ready');
  return db;
}

/// A Quran passage as the pack's own words: from (ayah, position) to (ayah,
/// position), with the ayah-end sign after every ayah it finishes.
final quranPassageProvider =
    FutureProvider.family<String, (int, int, int, int)>((ref, r) async {
      final (fromAyah, fromPos, toAyah, toPos) = r;
      final rows = await _db(ref).wordsOfAyat(fromAyah, toAyah).get();
      final lastWord = <int, int>{};
      for (final w in rows) {
        if (w.charType == 'word') lastWord[w.ayahId] = w.position;
      }
      final out = <String>[];
      for (final w in rows) {
        if (w.ayahId == fromAyah && w.position < fromPos) continue;
        if (w.charType == 'end') {
          final upTo = w.ayahId == toAyah ? toPos : lastWord[w.ayahId]!;
          if (upTo >= lastWord[w.ayahId]!) {
            out.add('\u06DD${w.text}');
          }
          continue;
        }
        if (w.ayahId == toAyah && w.position > toPos) continue;
        out.add(w.text);
      }
      return out.join(' ');
    });

final surahsProvider = FutureProvider<List<SurahData>>(
  (ref) => _db(ref).surahs().get(),
);

/// One surah's ayat with the default translation.
final surahAyatProvider = FutureProvider.family<List<AyatOfSurahResult>, int>(
  (ref, surah) => _db(ref).ayatOfSurah(defaultTranslation, surah).get(),
);

/// The first ayah of each juz (30) and each page (604).
final juzStartsProvider = FutureProvider<List<AyahData>>(
  (ref) => _db(ref).juzStarts().get(),
);
final pageStartsProvider = FutureProvider<List<AyahData>>(
  (ref) => _db(ref).pageStarts().get(),
);

/// One script's text by ayah id (qpc-hafs, indopak, dk-1441). Empty when the
/// installed pack predates it (the pack then updates in the background).
final scriptTextsProvider = FutureProvider.family<Map<int, String>, String>((
  ref,
  script,
) async {
  final rows = await _db(ref).scriptTexts(script).get();
  return {for (final r in rows) r.ayahId: r.text};
});

/// QPC Hafs text: the text the Uthmanic Hafs font draws.
final qpcHafsTextsProvider = scriptTextsProvider('qpc-hafs');

/// DigitalKhatt 1441 text by ayah id (the page view's text, split into ayat),
/// for tajweed colours in the ayah view. Empty when the pack predates it.
final dkAyahTextsProvider = scriptTextsProvider('dk-1441');

final ayahByIdProvider = FutureProvider.family<AyahData?, int>(
  (ref, id) => _db(ref).ayahRef(id).getSingleOrNull(),
);

final ayahAtProvider = FutureProvider.family<AyahData?, (int, int)>(
  (ref, ref2) => _db(ref).ayahAt(ref2.$1, ref2.$2).getSingleOrNull(),
);

/// Number of pages in the mushaf page view (Madinah 1441).
const mushafPageCount = 604;

/// One page of the mushaf page view: its lines, exactly as in the pack.
final mushafLinesProvider = FutureProvider.family<List<String>, int>(
  (ref, page) => _db(ref).mushafLines(page).get(),
);

/// The 1441 page an ayah starts on.
final mushafPageOfProvider = FutureProvider.family<int?, int>(
  (ref, ayahId) => _db(ref).mushafPageOf(ayahId).getSingleOrNull(),
);

/// Where pages end in a surah, approximately: ayah → the page that ends after
/// it. An ayah ends a page when it is the last one completed on it (an ayah
/// running on to the next page belongs to that next page).
final surahPageEndsProvider = FutureProvider.family<Map<int, int>, int>((
  ref,
  surah,
) async {
  final rows = await _db(ref).ayahPagesOfSurah(surah).get();
  return pageEnds([for (final r in rows) (r.surah, r.ayah, r.page, r.line)]);
});

/// [rows]: (surah, ayah, start page, start line) in order, the next surah's
/// first ayah last if there is one. Returns ayah → page ending after it.
Map<int, int> pageEnds(List<(int, int, int, int)> rows) {
  if (rows.isEmpty) return const {};
  final surah = rows.first.$1;
  // The page each ayah is completed on.
  final done = <int, int>{};
  for (var i = 0; i < rows.length; i++) {
    final (s, ayah, page, _) = rows[i];
    if (s != surah) break;
    final next = i + 1 < rows.length ? rows[i + 1] : null;
    // A next ayah further down a later page means this one runs on to it.
    done[ayah] =
        next != null && next.$1 == surah && next.$3 > page && next.$4 > 1
        ? next.$3
        : page;
  }
  final out = <int, int>{};
  final ayat = done.keys.toList()..sort();
  for (var i = 0; i < ayat.length; i++) {
    final page = done[ayat[i]]!;
    final later = i + 1 < ayat.length ? done[ayat[i + 1]]! : null;
    if (later == null || later > page) out[ayat[i]] = page;
  }
  return out;
}

/// The ayah at the top of a page (for its header and "Play page").
final mushafTopAyahProvider = FutureProvider.family<AyahData?, int>(
  (ref, page) => _db(ref).mushafTopAyah(page).getSingleOrNull(),
);

/// Which ayah each part of a page's lines belongs to (for the audio
/// highlight and tajweed examples).
final mushafAyahSpansProvider =
    FutureProvider.family<List<List<AyahSpan>>, int>((ref, page) async {
      final lines = await ref.watch(mushafLinesProvider(page).future);
      final last = await _db(ref).mushafLastSurah(page).getSingleOrNull() ?? 1;
      final top = await ref.watch(mushafTopAyahProvider(page).future);
      return ayahSpansOfPage(lines, lastSurah: last, topAyah: top?.ayah ?? 1);
    });

/// The first ayah on a page as read from its lines: the one its first line of
/// text belongs to (an ayah running on from the page before counts). This is
/// where "play this page" starts.
final mushafFirstAyahProvider = FutureProvider.family<(int, int)?, int>((
  ref,
  page,
) async {
  final spans = await ref.watch(mushafAyahSpansProvider(page).future);
  for (final line in spans) {
    if (line.isNotEmpty) return (line.first.surah, line.first.ayah);
  }
  return null;
});
