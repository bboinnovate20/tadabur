import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../packs/pack_providers.dart';
import '../quran/quran_providers.dart';
import 'extra_pack_db.dart';

/// What can be chosen to read and hear with the Quran. Saheeh International
/// and al-Husary come in the Quran pack; the others (Quranic Universal
/// Library, Tarteel) are packs of their own, downloaded when first chosen.
/// Mirrors catalog/catalog/build.py (QUL_TRANSLATIONS, QUL_RECITERS, TAFSIRS).
typedef Choice = ({String id, String name, String language, String credit});

const _qul = 'Quranic Universal Library (Tarteel)';

const translationChoices = <Choice>[
  (
    id: 'saheeh',
    name: 'Saheeh International',
    language: 'English',
    credit: 'Quran Foundation',
  ),
  (
    id: 'haleem',
    name: 'M.A.S. Abdel Haleem',
    language: 'English',
    credit: _qul,
  ),
  (
    id: 'wahiduddin',
    name: 'Maulana Wahiduddin Khan',
    language: 'English',
    credit: _qul,
  ),
  (
    id: 'yoruba',
    name: 'Abu Rahimah Mikael Aykyuni',
    language: 'Yorùbá',
    credit: _qul,
  ),
];

const reciterChoices = <Choice>[
  (
    id: 'husary',
    name: 'Mahmoud Khalil al-Husary',
    language: '',
    credit: 'Quran Foundation',
  ),
  (id: 'afasy', name: 'Mishari Rashid al-Afasy', language: '', credit: _qul),
  (
    id: 'abdulbasit',
    name: 'Abdul Basit Abdul Samad',
    language: '',
    credit: _qul,
  ),
  (id: 'sudais', name: 'Abdul Rahman al-Sudais', language: '', credit: _qul),
  (id: 'shatri', name: 'Abu Bakr al-Shatri', language: '', credit: _qul),
  (
    id: 'husary-muallim',
    name: 'Mahmoud Khalil al-Husary (Muallim)',
    language: '',
    credit: _qul,
  ),
  (id: 'ghamdi', name: 'Saad al-Ghamdi', language: '', credit: _qul),
  (id: 'shuraim', name: 'Saud al-Shuraim', language: '', credit: _qul),
];

const tafsirChoices = <Choice>[
  (
    id: 'ibn-kathir-en',
    name: 'Ibn Kathir (Abridged)',
    language: 'English',
    credit: 'Quran Foundation',
  ),
  (id: 'mukhtasar-en', name: 'Al-Mukhtasar', language: 'English', credit: _qul),
  (id: 'saadi-ar', name: "Tafsir as-Sa'di", language: 'العربية', credit: _qul),
  (
    id: 'ibn-kathir-ar',
    name: 'Tafsir Ibn Kathir',
    language: 'العربية',
    credit: _qul,
  ),
  (
    id: 'tabari-ar',
    name: 'Tafsir al-Tabari',
    language: 'العربية',
    credit: _qul,
  ),
  (
    id: 'qurtubi-ar',
    name: 'Tafsir al-Qurtubi',
    language: 'العربية',
    credit: _qul,
  ),
];

Choice choiceOf(List<Choice> list, String id) =>
    list.firstWhere((c) => c.id == id, orElse: () => list.first);

/// The pack a choice lives in (null: the Quran pack).
String? translationPack(String id) =>
    id == defaultTranslation ? null : 'translation-$id';
String? reciterPack(String id) => id == defaultReciter ? null : 'reciter-$id';

/// An extra pack, open once downloaded (watching it starts the download).
final extraPackProvider = Provider.family<ExtraPackDb?, String>((ref, id) {
  final s = ref.watch(packProvider(id));
  if (s is! PackReady) return null;
  final db = ExtraPackDb.open(s.file);
  ref.onDispose(db.close);
  return db;
});

/// A surah in translation [id]: ayah id → plain text. Loading until the
/// translation's pack is in.
final translationOfSurahProvider =
    FutureProvider.family<Map<int, String>, (String, int)>((ref, k) async {
      final (id, surah) = k;
      final ayat = await ref.watch(surahAyatProvider(surah).future);
      final pack = translationPack(id);
      if (pack == null) {
        return {
          for (final r in ayat)
            if (r.translation != null) r.a.ayahId: r.translation!,
        };
      }
      final db = ref.watch(extraPackProvider(pack));
      if (db == null) throw StateError('translation pack not ready');
      return db.translation(id, ayat.first.a.ayahId, ayat.last.a.ayahId);
    });

/// A surah's transliteration: ayah id → text. Empty with an older pack.
final transliterationOfSurahProvider =
    FutureProvider.family<Map<int, String>, int>((ref, surah) async {
      final db = ref.watch(quranDbProvider);
      if (db == null) return const {};
      try {
        final rows = await db.transliterationOfSurah(surah).get();
        return {for (final r in rows) r.ayahId: r.text};
      } on Object {
        return const {};
      }
    });
