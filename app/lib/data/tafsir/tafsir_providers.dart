import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/quran/reading_settings.dart'
    show readingSettingsProvider;
import '../packs/pack_providers.dart';
import 'tafsir_pack_db.dart';

export 'tafsir_pack_db.dart' show TafsirData;

/// Tafsir Ibn Kathir (Abridged), English, Quran Foundation id 169.
const ibnKathirId = 'ibn-kathir-en';

/// The tafsir chosen in the reading settings (one of data/choices tafsirs).
final tafsirIdProvider = Provider<String>(
  (ref) => ref.watch(readingSettingsProvider.select((s) => s.tafsir)),
);

/// The open pack of the chosen tafsir, or null until it is downloaded.
final tafsirDbProvider = Provider<TafsirPackDb?>((ref) {
  final s = ref.watch(packProvider(ref.watch(tafsirIdProvider)));
  if (s is! PackReady) return null;
  final db = TafsirPackDb.open(s.file);
  ref.onDispose(db.close);
  return db;
});

/// The chosen tafsir's passage that explains [ayahId] (passages cover
/// several ayat).
final tafsirPassageProvider = FutureProvider.family<TafsirData?, int>((
  ref,
  ayahId,
) {
  final db = ref.watch(tafsirDbProvider);
  if (db == null) throw StateError('tafsir pack not ready');
  return db.passageFor(ref.watch(tafsirIdProvider), ayahId).getSingleOrNull();
});
