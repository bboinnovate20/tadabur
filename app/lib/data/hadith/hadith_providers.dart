import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/search/quran_search.dart'
    show isStopWord, normaliseArabic;

import '../packs/pack_providers.dart';
import 'dua_text.dart';
import 'hadith_pack_db.dart';

export 'hadith_pack_db.dart'
    show
        BookData,
        ChapterData,
        DuaBooksResult,
        DuaData,
        DuaSourcesResult,
        HadithData,
        LabelsResult,
        DuaLabelData,
        DailyOccasionData,
        DailyDuaData,
        DailyPartData,
        DailyLinksResult,
        DuaPickListResult,
        DailyPickListResult;

/// The hadith books and their duas, from sunnah.com (catalog: hadith_pack).
const sunnahPackId = 'sunnah';

/// The open hadith pack, or null until it is downloaded.
final hadithDbProvider = Provider<HadithPackDb?>((ref) {
  final s = ref.watch(packProvider(sunnahPackId));
  if (s is! PackReady) return null;
  final db = HadithPackDb.open(s.file);
  ref.onDispose(db.close);
  return db;
});

HadithPackDb _db(Ref ref) {
  final db = ref.watch(hadithDbProvider);
  if (db == null) throw StateError('hadith pack not ready');
  return db;
}

final hadithBooksProvider = FutureProvider<List<BookData>>(
  (ref) => _db(ref).books().get(),
);

final hadithBookProvider = FutureProvider.family<BookData?, String>(
  (ref, book) => _db(ref).bookById(book).getSingleOrNull(),
);

final chaptersProvider = FutureProvider.family<List<ChapterData>, String>(
  (ref, book) => _db(ref).chaptersOf(book).get(),
);

final chapterHadithProvider =
    FutureProvider.family<List<HadithData>, (String, int)>(
      (ref, c) => _db(ref).hadithOfChapter(c.$1, c.$2).get(),
    );

final hadithInBookProvider = FutureProvider.family<HadithData?, (String, int)>(
  (ref, c) => _db(ref).hadithInBook(c.$1, c.$2).getSingleOrNull(),
);

/// Categories, tags or usage (`category`, `tag`, `usage`), with dua counts.
final duaLabelsProvider = FutureProvider.family<List<LabelsResult>, String>(
  (ref, kind) => _db(ref).labels(kind).get(),
);

final duaBooksProvider = FutureProvider<List<DuaBooksResult>>(
  (ref) => _db(ref).duaBooks().get(),
);

/// Duas found in a book (`book:<id>`) or carrying a label (`tag:grief`).
final duaListProvider = FutureProvider.family<List<DuaData>, String>((
  ref,
  key,
) {
  final db = _db(ref);
  return key.startsWith('book:')
      ? db.duasOfBook(key.substring(5)).get()
      : db.duasWithLabel(key).get();
});

final duaProvider = FutureProvider.family<DuaData?, String>(
  (ref, id) => _db(ref).duaById(id).getSingleOrNull(),
);

final duaSourcesProvider =
    FutureProvider.family<List<DuaSourcesResult>, String>(
      (ref, id) => _db(ref).duaSources(id).get(),
    );

final duaLabelsOfProvider = FutureProvider.family<List<DuaLabelData>, String>(
  (ref, id) => _db(ref).duaLabels(id).get(),
);

/// Daily duas (Hisn al-Muslim). A pack from before 7 Dec 2026 has none: then
/// these are empty until the newer pack is downloaded.
Future<List<T>> _orEmpty<T>(Future<List<T>> f) =>
    f.catchError((Object _) => <T>[]);

final dailyOccasionsProvider = FutureProvider<List<DailyOccasionData>>(
  (ref) => _orEmpty(_db(ref).dailyOccasions().get()),
);

DailyDuaData _flow(DailyDuaData d) => d.copyWith(
  translit: flowDua(d.translit),
  translation: flowDua(d.translation),
);

final dailyOfOccasionProvider = FutureProvider.family<List<DailyDuaData>, int>(
  (ref, occasion) async => [
    for (final d in await _orEmpty(_db(ref).dailyOfOccasion(occasion).get()))
      _flow(d),
  ],
);

final dailyDuaProvider = FutureProvider.family<DailyDuaData?, String>((
  ref,
  n,
) async {
  final d = (await _orEmpty(_db(ref).dailyDuaById(n).get())).firstOrNull;
  return d == null ? null : _flow(d);
});

final dailyPartsProvider = FutureProvider.family<List<DailyPartData>, String>(
  (ref, n) async => [
    for (final p in await _orEmpty(_db(ref).dailyParts(n).get()))
      if (p.text$ case final text?)
        p.copyWith(text$: Value(flowDuaArabic(text)))
      else
        p,
  ],
);

/// Hadith duas that are in Hisn al-Muslim: dua id → Hisn's translation.
final dailyLinksProvider = FutureProvider<Map<String, DailyLinksResult>>((
  ref,
) async {
  final rows = await _orEmpty(_db(ref).dailyLinks().get());
  return {
    for (final r in rows)
      r.duaId: DailyLinksResult(
        duaId: r.duaId,
        n: r.n,
        translit: flowDua(r.translit),
        translation: flowDua(r.translation),
        reference: r.reference,
      ),
  };
});

/// Everything the dua picker searches, loaded once.
/// Duas found in the hadith (catalog/duas: topics, books) are not reviewed:
/// suspended, so only Hisn al-Muslim's daily duas are offered (user, 8 Dec
/// 2026). Turn on once they are reviewed.
const hadithDuasReviewed = false;

final duaPickListProvider = FutureProvider<List<DuaPickListResult>>(
  (ref) => _orEmpty(_db(ref).duaPickList().get()),
);

final dailyPickListProvider = FutureProvider<List<DailyPickListResult>>(
  (ref) async => [
    for (final r in await _orEmpty(_db(ref).dailyPickList().get()))
      DailyPickListResult(
        n: r.n,
        translation: flowDua(r.translation),
        occasion: r.occasion,
        own: r.own,
      ),
  ],
);

final dailyOccasionOfProvider =
    FutureProvider.family<DailyOccasionData?, String>(
      (ref, n) async =>
          (await _orEmpty(_db(ref).dailyOccasionOf(n).get())).firstOrNull,
    );

/// An FTS5 query for [text]: any word may match, and hadith with more of
/// them rank first (as Quran search does). Arabic words are folded
/// as the pack folds them (no harakat; alif, ya and ta marbuta forms joined)
/// and searched in the Arabic; English words, filler words dropped, in the
/// English (stemmed). Null when nothing is left to search.
String? hadithMatch(String text) {
  final terms = <String>[];
  for (final w in normaliseArabic(text).split(RegExp(r'\s+'))) {
    final arabic = w.replaceAll(RegExp('[^\u0621-\u064A]'), '');
    if (arabic.length > 1) {
      terms.add('ar:"$arabic"');
      continue;
    }
    final english = w.replaceAll(RegExp("[^A-Za-z']"), '').toLowerCase();
    if (english.length > 1 && !isStopWord(english)) terms.add('en:"$english"');
  }
  return terms.isEmpty ? null : terms.join(' OR ');
}

/// Hadith matching a search, best first (at most 60).
/// One hadith by its id (a saved hadith).
final hadithByIdProvider = FutureProvider.family<HadithData?, int>(
  (ref, id) async =>
      ref.watch(hadithDbProvider)?.hadithById(id).getSingleOrNull(),
);

final hadithSearchProvider = FutureProvider.autoDispose
    .family<List<HadithData>, String>((ref, text) async {
      final match = hadithMatch(text);
      if (match == null) return const [];
      final db = _db(ref);
      final rows = await db
          .customSelect(
            'SELECT h.* FROM hadith_fts JOIN hadith h '
            'ON h.hadith_id = hadith_fts.rowid '
            'WHERE hadith_fts MATCH ? ORDER BY rank LIMIT 60',
            variables: [Variable.withString(match)],
            readsFrom: {db.hadith},
          )
          .get();
      return [for (final r in rows) db.hadith.map(r.data)];
    });

/// The hadith in the pack that a book's passage (from Qaf) quotes, found by
/// its Arabic: runs of seven words from the passage are looked up, and at
/// least two must lead to the same hadith. Null otherwise: the passage is
/// then shown as Qaf gave it.
final hadithOfPassageProvider = FutureProvider.autoDispose
    .family<HadithData?, String>((ref, text) async {
      final db = ref.watch(hadithDbProvider);
      if (db == null) return null;
      final words = [
        for (final w in normaliseArabic(text).split(RegExp(r'\s+')))
          if (w.replaceAll(RegExp('[^ء-ي]'), '') case final a when a.length > 1)
            a,
      ];
      const run = 7;
      if (words.length < run * 2) return null;
      final votes = <int, int>{};
      for (final at in [0.3, 0.45, 0.6, 0.75]) {
        final start = (words.length * at).floor().clamp(0, words.length - run);
        final phrase = words.sublist(start, start + run).join(' ');
        final rows = await db
            .customSelect(
              'SELECT rowid AS id FROM hadith_fts WHERE hadith_fts MATCH ? '
              'LIMIT 4',
              variables: [Variable.withString('ar:"$phrase"')],
            )
            .get();
        // A run found in many hadith (a common chain) says nothing.
        if (rows.isEmpty || rows.length > 3) continue;
        for (final r in rows) {
          votes.update(r.read<int>('id'), (v) => v + 1, ifAbsent: () => 1);
        }
      }
      final best = votes.entries.where((e) => e.value >= 2).toList()
        ..sort((a, b) => b.value - a.value);
      if (best.isEmpty) return null;
      return db.hadithById(best.first.key).getSingleOrNull();
    });
